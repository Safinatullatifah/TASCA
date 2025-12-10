// Lokasi: lib/models/note_attachment.dart

import 'package:tasca_mobile1/api_config.dart'; // Import ipAddress dan port

class NoteAttachment {
  final int id;
  final int noteId;
  final String imageUrl;

  NoteAttachment({
    required this.id,
    required this.noteId,
    required this.imageUrl,
  });

  factory NoteAttachment.fromJson(Map<String, dynamic> json) {
    String imagePath = json['image_url'] ?? ''; // cth: "notes/1_123_img.jpg"
    String finalImageUrl = imagePath; // Default

    // TODO: Ganti 'S3_BASE_URL' dengan URL S3 Anda jika nanti Anda hosting
    const String S3_BASE_URL = ""; // Biarkan kosong untuk development lokal

    if (imagePath.isNotEmpty && !imagePath.startsWith('http')) {
      // Cek apakah S3 di-set
      if (S3_BASE_URL.isNotEmpty && imagePath.startsWith('notes/')) {
        // Gunakan S3
        finalImageUrl = '$S3_BASE_URL/$imagePath';
      } else {
        // --- INI PERBAIKANNYA ---
        // Gunakan FALLBACK LOKAL (pakai ipAddress dan port, BUKAN baseUrl)
        // Ini akan menjadi: http://192.168.0.120:8080/storage/upload/notes/FILENAME.jpg
        finalImageUrl = 'http://$ipAddress:$port/storage/upload/$imagePath';
        // --- AKHIR PERBAIKAN ---
      }
    }

    return NoteAttachment(
      id: json['id'],
      noteId: json['note_id'],
      imageUrl: finalImageUrl, // Ini sekarang adalah URL lengkap yang benar
    );
  }
}
