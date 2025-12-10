// Lokasi: lib/pages/settings_page.dart (TIMPA SEMUA)

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_settings_page.dart';
import 'focus_timer_page.dart';
import 'login_page.dart';
import 'rating_modal.dart';
import 'change_pw.dart';
import 'package:tasca_mobile1/widgets/navbar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'dart:async';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:tasca_mobile1/api_config.dart'; // Import baseUrl Anda
import 'package:tasca_mobile1/widgets/setting/no_internet_view.dart';
import 'package:tasca_mobile1/widgets/setting/error_view.dart';
import 'package:tasca_mobile1/widgets/setting/profile_tile.dart';
import 'package:tasca_mobile1/widgets/setting/settings_section.dart';
import 'package:tasca_mobile1/widgets/setting/settings_tile.dart';
import 'package:tasca_mobile1/widgets/setting/logout_tile.dart';
import 'package:tasca_mobile1/services/notification_service.dart';

// --- Impor untuk Tema ---
import 'package:tasca_mobile1/theme.dart';
// ------------------------

enum LoadingState { loading, loaded, error, noInternet }

class UserProfile {
  final String name;
  final String email;
  final String username;
  final String phone;
  final String picture;

  UserProfile({
    required this.name,
    required this.email,
    required this.username,
    required this.phone,
    required this.picture,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    String pictureUrl = json['picture'] ?? '';

    if (pictureUrl.isNotEmpty && !pictureUrl.startsWith('http')) {
      // PERBAIKAN: Gunakan baseUrl, jangan hardcode IP
      pictureUrl = '$baseUrl/storage/upload/$pictureUrl';
    }

    return UserProfile(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      phone: json['phone'] ?? '',
      picture: pictureUrl,
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final String? jwtToken;

  const SettingsScreen({super.key, required this.jwtToken});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  UserProfile? _userProfile;
  LoadingState _loadingState = LoadingState.loading;
  String? _token;
  String _errorMessage = '';

  // --- TAMBAHAN BARU UNTUK GOOGLE SIGN OUT ---
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  // -----------------------------------------

  @override
  void initState() {
    super.initState();
    _initializeScreen();
  }

  Future<void> _initializeScreen() async {
    try {
      await _getToken();
      await _fetchUserProfile();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingState = LoadingState.error;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _getToken() async {
    try {
      if (widget.jwtToken != null && widget.jwtToken!.isNotEmpty) {
        _token = widget.jwtToken;
      } else {
        final prefs = await SharedPreferences.getInstance();
        _token = prefs.getString('auth_token');
      }

      if (_token == null || _token!.isEmpty) {
        _redirectToLogin();
        return;
      }
    } catch (e) {
      throw Exception('Gagal mendapatkan token: $e');
    }
  }

  Future<void> _fetchUserProfile() async {
    if (!mounted) return;
    setState(() {
      _loadingState = LoadingState.loading;
    });

    try {
      // Cek koneksi internet
      try {
        final result = await InternetAddress.lookup('google.com');
        if (result.isEmpty || result[0].rawAddress.isEmpty) {
          if (!mounted) return;
          setState(() {
            _loadingState = LoadingState.noInternet;
          });
          return;
        }
      } on SocketException catch (_) {
        if (!mounted) return;
        setState(() {
          _loadingState = LoadingState.noInternet;
        });
        return;
      }

      final response = await http
          .get(
            Uri.parse(
              '$baseUrl/profile/',
            ), // <-- SUDAH DIGANTI MENGGUNAKAN baseUrl dan ada /
            headers: {
              'Authorization': 'Bearer $_token',
              'Content-Type': 'application/json',
            },
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw TimeoutException('Koneksi timeout');
            },
          );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          _userProfile = UserProfile.fromJson(data);
          _loadingState = LoadingState.loaded;
        });
      } else if (response.statusCode == 401) {
        _redirectToLogin();
      } else {
        setState(() {
          _loadingState = LoadingState.error;
          _errorMessage = 'Gagal memuat profil: ${response.statusCode}';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingState = LoadingState.noInternet;
        _errorMessage = e.toString();
      });
    }
  }

  void _redirectToLogin() {
    if (!mounted) return;
    SharedPreferences.getInstance().then((prefs) {
      prefs.remove('auth_token');
    });

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  // --- FUNGSI LOGOUT YANG DIPERBARUI ---
  Future<void> _logout(BuildContext context) async {
    if (!mounted) return;
    setState(() {
      _loadingState = LoadingState.loading;
    });

    try {
      final notificationService = Provider.of<NotificationService>(
        context,
        listen: false,
      );
      // --- PERUBAIKAN: Hapus 'await' ---
      // Biarkan ini berjalan di background
      notificationService.unregisterDevice();

      // --- PERUBAIKAN: Hapus 'await' dan tambahkan catchError ---
      // Biarkan ini juga berjalan di background
      http
          .post(
            Uri.parse(
              '$baseUrl/logout',
            ), // <-- SUDAH DIGANTI MENGGUNAKAN baseUrl
            headers: {
              'Authorization': 'Bearer $_token',
              'Content-Type': 'application/json',
            },
          )
          .catchError((e) {
            // Hanya log error, jangan blokir user
            print("Gagal menghubungi server logout (di background): $e");
          });
    } catch (e) {
      // Ini hanya akan menangkap error sinkron (misal Provider gagal)
      print("Error sinkron saat memulai logout: $e");
    } finally {
      // --- TAMBAHAN BARU UNTUK GOOGLE LOGOUT ---
      try {
        // --- PERUBAIKAN: Hapus 'await' dan tambahkan catchError ---
        _googleSignIn.signOut().catchError((e) {
          print("Error saat Google Sign Out (di background): $e");
        });
      } catch (e) {
        print("Error sinkron saat Google Sign Out: $e");
      }
      // --- AKHIR TAMBAHAN BARU ---

      // Hapus token lokal (INI TETAP DI-AWAIT KARENA CEPAT & PENTING)
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');

      if (!mounted) return;

      // NAVIGASI AKAN TERJADI SANGAT CEPAT SEKARANG
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (Route<dynamic> route) => false,
      );
    }
  }
  // --- AKHIR FUNGSI LOGOUT YANG DIPERBARUI ---

  // --- Fungsi untuk Toggle Tema ---
  void _toggleTheme(ThemeMode currentMode) async {
    final newMode =
        currentMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    themeNotifier.value = newMode; // Update notifier

    // Simpan preferensi
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', newMode == ThemeMode.dark);
  }
  // ---------------------------------

  Widget _buildContent() {
    switch (_loadingState) {
      case LoadingState.loading:
        return Center(
          child: CircularProgressIndicator(
            // GANTI: Menggunakan primaryColor dari tema
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).primaryColor,
            ),
          ),
        );
      case LoadingState.noInternet:
        return NoInternetView(onRetry: _initializeScreen);
      case LoadingState.error:
        return ErrorView(
          errorMessage: _errorMessage,
          onRetry: _initializeScreen,
        );
      case LoadingState.loaded:
        return _buildSettingsContent();
    }
  }

  Widget _buildSettingsContent() {
    // --- Ambil warna dari Tema ---
    final subtitleColor = Theme.of(context).hintColor;
    // Baris yang BENAR:
    final iconColor =
        Theme.of(context).iconTheme.color ??
        Theme.of(context).hintColor; // GANTI: Fallback ke hintColor
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final currentThemeMode = themeNotifier.value; // Dapatkan mode saat ini
    final primaryColor = Theme.of(context).primaryColor; // GANTI
    // --------------------------------

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      children: [
        // Profile Section
        ProfileTile(
          userProfile: _userProfile,
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
            _fetchUserProfile();
          },
        ),

        const SizedBox(height: 20),

        // General Section
        SettingsSection(
          title: 'General',
          children: [
            SettingsTile(
              icon: Icons.timer_outlined,
              title: 'Focus Timer',
              iconColor: iconColor, // Gunakan warna tema
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FocusTimerScreen(),
                  ),
                );
              },
            ),
            // --- Tambahkan Divider ---
            Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: subtitleColor.withOpacity(0.5),
            ),
            // --- Tambahkan Switch Mode Gelap ---
            SwitchListTile(
              secondary: Icon(
                currentThemeMode == ThemeMode.dark
                    ? Icons.dark_mode
                    : Icons.light_mode,
                color: iconColor, // Gunakan warna tema
              ),
              title: Text(
                'Dark Mode',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: textColor, // Gunakan warna tema
                ),
              ),
              value: currentThemeMode == ThemeMode.dark,
              onChanged: (bool value) {
                _toggleTheme(currentThemeMode);
              },
              activeColor: primaryColor, // GANTI
            ),
            // ---------------------------------
          ],
        ),

        const SizedBox(height: 20),

        // About Section
        SettingsSection(
          title: 'About',
          children: [
            SettingsTile(
              icon: Icons.message_outlined,
              title: 'Send Feedback',
              iconColor: iconColor, // Gunakan warna tema
              onTap: () {
                launch(
                  'https://play.google.com/store/apps/details?id=com.tascaid.app',
                );
              },
            ),
            Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: subtitleColor.withOpacity(0.5),
            ),
            SettingsTile(
              icon: Icons.thumb_up_alt_outlined,
              title: 'Leave Rating',
              iconColor: iconColor, // Gunakan warna tema
              onTap: () {
                context.showRatingModal(username: _userProfile?.username ?? '');
              },
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Account Section
        SettingsSection(
          title: 'Account',
          children: [
            SettingsTile(
              icon: Icons.password_outlined,
              title: 'Change Password',
              iconColor: iconColor, // Gunakan warna tema
              showTrailing: false,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ChangePasswordPage(),
                  ),
                );
              },
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Logout Button
        LogoutTile(onTap: () => _logout(context)),

        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // --- Ganti hard-coded color dengan ValueListenableBuilder ---
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, mode, __) {
        // Ambil warna dari tema
        final backgroundColor = Theme.of(context).scaffoldBackgroundColor;
        final titleColor = Theme.of(context).textTheme.titleLarge?.color;

        return Scaffold(
          backgroundColor: backgroundColor, // Terapkan warna tema
          body: SafeArea(
            child: Column(
              children: [
                // Status bar and title
                Padding(
                  padding: const EdgeInsets.only(top: 16.0, bottom: 24.0),
                  child: Center(
                    child: Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: titleColor, // Terapkan warna tema
                      ),
                    ),
                  ),
                ),

                // Main content
                Expanded(child: _buildContent()),

                // !!! --- PERUBAHAN PENTING DI SINI --- !!!
                Navbar(initialActiveIndex: 3), // <-- DIGANTI DARI 2 MENJADI 3
              ],
            ),
          ),
        );
      },
    );
    // -----------------------------------------------------------
  }
}
