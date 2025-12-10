import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:tasca_mobile1/api_config.dart'; // <-- Pastikan path ini benar (ke /lib/api_config.dart)

class AuthService {
  Future<String> loginWithGoogle(String idToken) async {
    // Ini sekarang akan memanggil API Go (Gin) Anda
    final response = await http.post(
      Uri.parse('$baseUrl/auth/google'), // <-- Endpoint baru
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'idToken': idToken}), // Kirim token sebagai JSON
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // Ambil token JWT dari backend Anda
      return data['token'];
    } else {
      // Tampilkan error dari backend jika ada
      final errorData = jsonDecode(response.body);
      throw Exception('Gagal login: ${errorData['error']}');
    }
  }

  // ... Anda mungkin punya fungsi login/register biasa di sini ...
}
