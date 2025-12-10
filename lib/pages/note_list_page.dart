import 'package:flutter/material.dart';
import 'package:tasca_mobile1/models/note.dart';
import 'package:tasca_mobile1/services/note_service.dart';
import 'package:tasca_mobile1/widgets/navbar.dart';
import 'note_editor_page.dart';
import 'package:intl/intl.dart';
// SEMUA IMPORT QUILL HILANG

class NoteListPage extends StatefulWidget {
  const NoteListPage({super.key});

  @override
  State<NoteListPage> createState() => _NoteListPageState();
}

class _NoteListPageState extends State<NoteListPage> {
  final NoteService _noteService = NoteService();
  late Future<List<Note>> _notesFuture;

  @override
  void initState() {
    super.initState();
    _fetchNotes();
  }

  void _fetchNotes() {
    setState(() {
      _notesFuture = _noteService.getNotes();
    });
  }

  void _navigateToEditor(Note? note) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteEditorPage(note: note),
      ),
    );
    if (result == true) {
      _fetchNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Saya'),
        centerTitle: true,
        automaticallyImplyLeading: false, 
      ),
      body: FutureBuilder<List<Note>>(
        future: _notesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            // Ini akan menampilkan error 404 yang kamu lihat di screenshot
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Gagal memuat catatan: ${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    ElevatedButton(onPressed: _fetchNotes, child: const Text('Coba Lagi'))
                  ],
                ),
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Anda belum punya catatan.\nKlik + untuk membuat catatan baru.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final notes = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async {
              _fetchNotes();
            },
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 80.0), // Padding untuk FAB
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                final bool hasContent = note.content != null && note.content!.isNotEmpty;
                final bool hasImage = note.imageUrl != null && note.imageUrl!.isNotEmpty;

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  child: ListTile(
                    // Tampilkan gambar kecil jika ada
                    leading: hasImage
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(4.0),
                          child: Image.network(
                            note.imageUrl!,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, e, s) => const Icon(Icons.image_not_supported, color: Colors.grey),
                          ),
                        )
                      : null,
                    title: Text(
                      note.title.isEmpty ? '(Tanpa Judul)' : note.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tampilkan Teks Biasa
                        Text(
                          hasContent ? note.content! : '(Tidak ada konten)',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14, color: Theme.of(context).hintColor),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Diperbarui: ${DateFormat.yMd().add_jm().format(note.updatedAt.toLocal())}',
                          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    onTap: () {
                      _navigateToEditor(note); // Buka untuk mengedit
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _navigateToEditor(null); // Kirim null untuk membuat catatan baru
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: const Navbar(initialActiveIndex: 2), // Index ke-2
    );
  }
}