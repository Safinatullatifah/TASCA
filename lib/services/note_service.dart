import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:tasca_mobile1/api_config.dart'; // Import baseUrl
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tasca_mobile1/models/note.dart';
import 'package:image_picker/image_picker.dart'; // Import image_picker

class NoteService {
  // Helper untuk mengambil token
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Mengambil semua notes (READ)
  Future<List<Note>> getNotes() async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/notes/'), // Panggil /api/notes/
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      if (response.body.isEmpty) {
        return [];
      }
      List<dynamic> body = json.decode(response.body);
      List<Note> notes =
          body.map((dynamic item) => Note.fromJson(item)).toList();
      return notes;
    } else {
      throw Exception('Gagal memuat notes (Error: ${response.statusCode})');
    }
  }

  // Membuat note baru (CREATE) - (DIUBAH)
  Future<Note> createNote(String title, String content, String? imageUrl) async {
    final token = await _getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/notes/'), // Panggil /api/notes/
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      // Kirim title, content (teks biasa), dan image_url
      body: jsonEncode({
        'title': title, 
        'content': content,
        'image_url': imageUrl,
      }),
    );

    if (response.statusCode == 201) {
      return Note.fromJson(json.decode(response.body));
    } else {
      throw Exception('Gagal membuat note (Error: ${response.statusCode})');
    }
  }

  // Memperbarui note (UPDATE) - (DIUBAH)
  Future<Note> updateNote(int id, String title, String content, String? imageUrl) async {
    final token = await _getToken();
    final response = await http.patch(
      Uri.parse('$baseUrl/notes/$id'), // Panggil /api/notes/:id
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'title': title, 
        'content': content,
        'image_url': imageUrl,
      }),
    );

    if (response.statusCode == 200) {
      return Note.fromJson(json.decode(response.body));
    } else {
      throw Exception('Gagal memperbarui note (Error: ${response.statusCode})');
    }
  }

  // Menghapus note (DELETE)
  Future<void> deleteNote(int id) async {
    final token = await _getToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/notes/$id'), // Panggil /api/notes/:id
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus note (Error: ${response.statusCode})');
    }
  }

  // --- FUNGSI UPLOAD GAMBAR (Tidak berubah, ini sudah benar) ---
  Future<String> uploadImage(XFile imageFile) async {
    final token = await _getToken();
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/notes/image'), // Endpoint BARU
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(
      await http.MultipartFile.fromPath(
        'image', // field "image" sesuai backend Go
        imageFile.path,
      ),
    );

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      String url = data['url'];

      // Cek jika URL yang dikembalikan adalah path lokal (bukan S3)
      if (!url.startsWith('http')) {
        // Gabungkan dengan root server (buang /api dari baseUrl)
        final serverRoot = baseUrl.replaceAll('/api', '');
        return '$serverRoot$url'; // cth: http://[IP]:8080/storage/upload/img.jpg
      }
      return url; // Kembalikan URL S3 lengkap
    } else {
      throw Exception(
        'Gagal mengupload gambar (Error: ${response.statusCode})',
      );
    }
  }
}