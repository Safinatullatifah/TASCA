import 'dart:convert'; // Untuk JSON
import 'dart:io'; // Untuk File
import 'package:flutter/material.dart';
// SEMUA IMPORT QUILL HILANG
import 'package:tasca_mobile1/models/note.dart';
import 'package:tasca_mobile1/services/note_service.dart';
import 'package:image_picker/image_picker.dart';

class NoteEditorPage extends StatefulWidget {
  final Note? note; // Note bisa null (jika membuat baru)

  const NoteEditorPage({super.key, this.note});

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  final NoteService _noteService = NoteService();
  final _titleController = TextEditingController();
  
  // --- GANTI QUILL CONTROLLER DENGAN TEXTEDITINGCONTROLLER ---
  final _contentController = TextEditingController();
  final FocusNode _editorFocusNode = FocusNode(); // Focus node untuk editor

  bool _isLoading = false;
  bool _isUploading = false; // <-- State untuk loading upload gambar
  bool _isNewNote = true;
  final ImagePicker _picker = ImagePicker();

  // --- STATE BARU UNTUK GAMBAR ---
  String? _imageUrl; // URL dari gambar yang sudah di-upload
  XFile? _pickedImage; // File gambar yang baru dipilih (untuk preview)
  // ------------------------------

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      // Ini mode Edit, isi data yang ada
      _isNewNote = false;
      _titleController.text = widget.note!.title;
      // Isi content dari teks biasa, bukan JSON
      _contentController.text = widget.note!.content ?? '';
      _imageUrl = widget.note!.imageUrl;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose(); // <-- GANTI
    _editorFocusNode.dispose(); // Dispose focus node
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (_isLoading) return; 
    setState(() { _isLoading = true; });

    final title = _titleController.text;
    final content = _contentController.text; // <-- Ambil teks biasa

    try {
      if (_isNewNote) {
        // Kirim title, content (teks biasa), dan _imageUrl
        await _noteService.createNote(title, content, _imageUrl);
      } else {
        // Kirim title, content (teks biasa), dan _imageUrl
        await _noteService.updateNote(widget.note!.id, title, content, _imageUrl);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  Future<void> _deleteNote() async {
    if (_isLoading || widget.note == null) return;
    setState(() { _isLoading = true; });
    try {
      await _noteService.deleteNote(widget.note!.id);
      if (!mounted) return;
      Navigator.pop(context); 
      Navigator.pop(context, true); 
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted && mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus Catatan?'),
          content: const Text('Apakah Anda yakin ingin menghapus catatan ini secara permanen?'),
          actions: [
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.pop(context),
            ),
            TextButton(
              child: Text('Hapus', style: TextStyle(color: Colors.red)),
              onPressed: _deleteNote,
            ),
          ],
        );
      },
    );
  }

  // --- FUNGSI BARU UNTUK PILIH & UPLOAD GAMBAR ---
  Future<void> _pickAndUploadImage() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;

    setState(() {
      _pickedImage = file; // Tampilkan preview gambar lokal
      _isUploading = true;
    });

    try {
      final imageUrl = await _noteService.uploadImage(file);
      setState(() {
        _imageUrl = imageUrl; // Simpan URL yang sudah di-upload
        _isUploading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gambar berhasil di-upload!'), backgroundColor: Colors.green),
      );
    } catch (e) {
      setState(() {
        _isUploading = false;
        _pickedImage = null; // Hapus preview jika gagal
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengupload gambar: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  // ---------------------------------------------

  // --- WIDGET BARU UNTUK MENAMPILKAN GAMBAR ---
  Widget _buildImagePreview() {
    Widget imageWidget;
    
    // Prioritas 1: Tampilkan gambar yang baru dipilih
    if (_pickedImage != null) {
      imageWidget = Image.file(File(_pickedImage!.path));
    } 
    // Prioritas 2: Tampilkan gambar dari URL (saat load note lama)
    else if (_imageUrl != null && _imageUrl!.isNotEmpty) {
      imageWidget = Image.network(
        _imageUrl!,
        loadingBuilder: (context, child, progress) {
          return progress == null ? child : const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.broken_image, color: Colors.grey, size: 50);
        },
      );
    } 
    // Prioritas 3: Tombol "Tambah Gambar"
    else {
      return TextButton.icon(
        onPressed: _pickAndUploadImage,
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('Tambah Gambar'),
      );
    }

    // Tampilkan gambar dengan tombol "Ganti/Hapus"
    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 300),
          child: imageWidget,
        ),
        if (_isUploading) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(),
          const Text('Mengupload...'),
        ] else ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: _pickAndUploadImage,
                child: const Text('Ganti Gambar'),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _pickedImage = null;
                    _imageUrl = null;
                  });
                },
                child: const Text('Hapus Gambar', style: TextStyle(color: Colors.red)),
              ),
            ],
          )
        ]
      ],
    );
  }
  // ------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNewNote ? 'Catatan Baru' : 'Edit Catatan'),
        actions: [
          if (!_isNewNote)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _isLoading ? null : _showDeleteDialog,
            ),
          _isLoading
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                      width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white)),
                )
              : IconButton(
                  icon: const Icon(Icons.save_outlined),
                  onPressed: _saveNote,
                ),
        ],
      ),
      // GANTI BODY DENGAN SingleChildScrollView
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // 1. Judul
              TextField(
                controller: _titleController,
                autofocus: _isNewNote,
                decoration: const InputDecoration(
                  hintText: 'Judul',
                  border: InputBorder.none,
                ),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textInputAction: TextInputAction.next,
              ),

              const Divider(height: 1, thickness: 1),
              
              // 2. Preview Gambar
              _buildImagePreview(),
              
              const Divider(height: 1, thickness: 1),
              
              // 3. Konten (TextField biasa)
              TextField(
                controller: _contentController,
                focusNode: _editorFocusNode,
                decoration: const InputDecoration(
                  hintText: 'Tulis catatan di sini...',
                  border: InputBorder.none,
                ),
                style: const TextStyle(fontSize: 16),
                maxLines: null, // <-- Biarkan mengembang
                keyboardType: TextInputType.multiline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}