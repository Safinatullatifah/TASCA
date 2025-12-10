import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:provider/provider.dart';
import 'register_page.dart';
import 'pomodoro.dart';
import 'package:shared_preferences/shared_preferences.dart'; // <-- DIPERBAIKI
import 'forgot_pw.dart';
import 'package:tasca_mobile1/services/notification_service.dart';
import 'package:tasca_mobile1/api_config.dart';
import 'package:google_sign_in/google_sign_in.dart'; // <-- DIPERBAIKI
import 'package:tasca_mobile1/services/auth_service.dart'; // <-- DIPERBAIKI

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // --- VARIABEL BARU DITAMBAHKAN ---
  final AuthService _authService = AuthService();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'openid', // Scope ini PENTING untuk mendapatkan idToken
    ],
    serverClientId:
        '372375954219-ph1np46fq6q6f820g7pec6jqm2bdmkg5.apps.googleusercontent.com',
  );
  // ---

  final TextEditingController loginIdentifierController =
      TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  late NotificationService _notificationService;

  @override
  void initState() {
    super.initState();
    _checkToken();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Dapatkan notificationService dari provider
    _notificationService = Provider.of<NotificationService>(
      context,
      listen: false,
    );
  }

  Future<void> _checkToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token != null) {
      try {
        final response = await http.post(
          // Ganti ke ApiConfig.baseUrl
          Uri.parse('$baseUrl/login'),
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({'token': token}),
        );

        if (response.statusCode == 200) {
          // JANGAN DITUNGGU (Fire-and-forget)
          _notificationService.registerDevice();

          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => PomodoroTimerPage()),
          );
        } else {
          await prefs.remove('auth_token');
          if (!mounted) return;
          _showErrorMessage('Sesi telah berakhir, silakan login ulang.');
        }
      } catch (e) {
        if (!mounted) return;
        _showErrorMessage('Terjadi kesalahan jaringan: ${e.toString()}');
      }
    }
  }

  Future<void> _login(BuildContext context) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final String identifier = loginIdentifierController.text.trim();
      final String password = passwordController.text;

      if (identifier.isEmpty) {
        _showErrorMessage('Email atau username tidak boleh kosong');
        return;
      }

      if (password.isEmpty) {
        _showErrorMessage('Password tidak boleh kosong');
        return;
      }

      final bool isEmail = identifier.contains('@');
      final Map<String, String> requestBody = {'password': password};

      if (isEmail) {
        requestBody['email'] = identifier;
      } else {
        requestBody['username'] = identifier;
      }

      final response = await http.post(
        // Ganti ke ApiConfig.baseUrl
        Uri.parse('$baseUrl/login'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final String token = data['token'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);

        // Daftarkan device untuk notifikasi setelah login berhasil
        // JANGAN DITUNGGU (Fire-and-forget)
        _notificationService.registerDevice();

        if (!mounted) return;
        _showSuccessMessage('Login berhasil!');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => PomodoroTimerPage()),
        );
      } else {
        // Coba decode response untuk mendapatkan pesan error yang lebih spesifik
        String errorMessage =
            'Login gagal: Periksa kembali email/username dan password Anda.';
        try {
          final Map<String, dynamic> errorData = jsonDecode(response.body);
          if (errorData.containsKey('error')) {
            errorMessage = errorData['error'];
          }
        } catch (_) {
          // Gunakan pesan default jika tidak bisa decode
        }
        _showErrorMessage(errorMessage);
      }
    } on SocketException {
      _showErrorMessage('Kesalahan Koneksi: Periksa koneksi internet Anda.');
    } catch (e) {
      _showErrorMessage('Terjadi kesalahan: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --- FUNGSI BARU UNTUK GOOGLE SIGN IN ---
  Future<void> _handleGoogleSignIn() async {
    if (_isLoading) return; // Jangan jalankan jika sedang loading

    setState(() {
      _isLoading = true;
    });

    try {
      await _googleSignIn.signOut(); // <-- Paksa sign out dulu
      // 1. Memulai proses login Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // Pengguna membatalkan login
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // 2. Mendapatkan token dari Google
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception('Gagal mendapatkan ID Token dari Google.');
      }

      // 3. Kirim idToken ke backend Anda (via AuthService)
      // PENTING: Anda harus membuat fungsi 'loginWithGoogle' ini di AuthService Anda
      final String token = await _authService.loginWithGoogle(idToken);

      // 4. Simpan token (JWT dari backend Anda) dan navigasi
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);

      // 5. Daftarkan device untuk notifikasi
      // JANGAN DITUNGGU (Fire-and-forget)
      _notificationService.registerDevice();

      if (!mounted) return;
      _showSuccessMessage('Login Google berhasil!');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => PomodoroTimerPage()),
      );
    } catch (e) {
      _showErrorMessage(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  // --- AKHIR FUNGSI BARU ---

  void _showErrorMessage(String message) {
    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        // GANTI: Menggunakan warna error dari tema
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        // Biarkan hijau untuk sukses, karena ini warna semantik
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color cardColor = Theme.of(context).cardColor;
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color onPrimaryColor = Theme.of(context).colorScheme.onPrimary;
    final Color hintColor = Theme.of(context).hintColor;
    // Scaffold akan otomatis mengambil warna dari scaffoldBackgroundColor tema
    // ---

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Container(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    height: 300,
                    width: 300,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('images/login.png'),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: cardColor, // GANTI
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30.0),
                    topRight: Radius.circular(30.0),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 30.0,
                      bottom: 30.0,
                      left: 10.0,
                      right: 10.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Text(
                            'Sign In',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: primaryColor, // GANTI
                            ),
                          ),
                        ),
                        SizedBox(height: 5),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Text(
                            'Gabung bersama Tasca, produktif bersama',
                            textAlign: TextAlign.left,
                            style: TextStyle(color: hintColor), // GANTI
                          ),
                        ),
                        SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: TextField(
                            controller: loginIdentifierController,
                            decoration: InputDecoration(
                              labelText: 'Email atau Username',
                              hintText: 'Masukkan email atau username Anda',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(12.0),
                                ),
                              ),
                            ),
                            keyboardType: TextInputType.emailAddress,
                          ),
                        ),
                        SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: TextField(
                            controller: passwordController,
                            obscureText: !_isPasswordVisible,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              hintText: 'Masukkan password Anda',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(12.0),
                                ),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPasswordVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ForgotPasswordPage(),
                                ),
                              );
                            },
                            // GANTI: Menggunakan styleFrom untuk warna
                            style: TextButton.styleFrom(
                              foregroundColor: primaryColor,
                            ),
                            child: Text('Lupa Kata Sandi?'),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed:
                                  _isLoading ? null : () => _login(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor, // GANTI
                                padding: EdgeInsets.symmetric(vertical: 15),
                                textStyle: TextStyle(fontSize: 16),
                              ),
                              child:
                                  _isLoading
                                      ? SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          color: onPrimaryColor, // GANTI
                                          strokeWidth: 2.0,
                                        ),
                                      )
                                      : Text(
                                        'Lanjut',
                                        style: TextStyle(
                                          color: onPrimaryColor,
                                        ), // GANTI
                                      ),
                            ),
                          ),
                        ),

                        // --- 👇 KODE BARU DITAMBAHKAN DI SINI 👇 ---
                        SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Row(
                            children: [
                              Expanded(child: Divider()),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                ), // <-- DIPERBAIKI
                                child: Text(
                                  "atau",
                                  style: TextStyle(color: hintColor),
                                ),
                              ),
                              Expanded(child: Divider()),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed:
                                  _isLoading ? null : _handleGoogleSignIn,
                              icon: Image.asset(
                                'images/logo_google.png',
                                height: 24.0,
                                width: 24.0,
                              ),
                              label: Text(
                                'Lanjut dengan Google',
                                // GANTI: Warna teks agar kontras
                                style: TextStyle(color: Colors.black87),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    Colors.white, // Warna tombol Google
                                padding: EdgeInsets.symmetric(vertical: 15),
                                textStyle: TextStyle(fontSize: 16),
                                // GANTI: Border agar terlihat di mode gelap/terang
                                side: BorderSide(
                                  color: hintColor.withOpacity(0.5),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // --- 👆 AKHIR DARI KODE BARU 👆 ---
                        SizedBox(height: 10),
                        Center(
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => RegisterPage(),
                                ),
                              );
                            },
                            // GANTI: Menggunakan styleFrom untuk warna
                            style: TextButton.styleFrom(
                              foregroundColor: primaryColor,
                            ),
                            child: Text(
                              'Belum mempunyai akun? Sign Up',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}