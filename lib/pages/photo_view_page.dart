import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PhotoViewPage extends StatelessWidget {
  final String? imageUrl; // Untuk gambar dari Jaringan (URL)
  final XFile? imageFile;  // Untuk gambar dari File (Lokal)

  const PhotoViewPage({
    super.key,
    this.imageUrl,
    this.imageFile,
  });

  @override
  Widget build(BuildContext context) {
    // Tentukan widget gambar mana yang akan ditampilkan
    ImageProvider imageProvider;
    if (imageUrl != null) {
      imageProvider = NetworkImage(imageUrl!);
    } else if (imageFile != null) {
      imageProvider = FileImage(File(imageFile!.path));
    } else {
      // Fallback jika tidak ada gambar
      imageProvider = const AssetImage('images/placeholder.png'); // Pastikan Anda punya placeholder
    }

    return Scaffold(
      backgroundColor: Colors.black, // Latar belakang hitam
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () {
            Navigator.pop(context); // Tombol kembali
          },
        ),
      ),
      body: Center(
        child: InteractiveViewer( // Widget ini untuk bisa zoom dan pan
          panEnabled: true,
          minScale: 0.5,
          maxScale: 4.0,
          child: Image(
            image: imageProvider,
            fit: BoxFit.contain, // Tampilkan gambar penuh
            // Tambahkan loading builder untuk NetworkImage
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  value: progress.expectedTotalBytes != null
                      ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                      : null,
                ),
              );
            },
            // Tambahkan error builder
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Icon(
                  Icons.broken_image,
                  color: Colors.grey,
                  size: 100,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}