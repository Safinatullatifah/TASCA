// lib/theme.dart
import 'package:flutter/material.dart';

final lightTheme = ThemeData(
  brightness: Brightness.light,
  primarySwatch: Colors.blue,
  scaffoldBackgroundColor: const Color(0xFFF7F1FE), // Latar belakang utama
  cardColor: Colors.white, // Warna untuk card, search bar, header
  iconTheme: const IconThemeData(
    color: Colors.black87, // Ikon
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.black), // Teksssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssssss utama
    titleLarge: TextStyle(
      color: Colors.black,
      fontWeight: FontWeight.bold,
    ), // Judul
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFFF7F1FE), // Latar belakang AppBar
    elevation: 0,
    iconTheme: IconThemeData(color: Colors.black87), // Ikon di AppBar
    titleTextStyle: TextStyle(
      color: Colors.black,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  ),
  // Warna untuk hint text
  hintColor: Colors.grey.shade600,
);

final darkTheme = ThemeData(
  brightness: Brightness.dark,
  primarySwatch: Colors.blue,
  scaffoldBackgroundColor: Colors.black, // Latar belakang utama
  cardColor: const Color(0xFF1E1E1E), // Warna untuk card, search bar, header
  iconTheme: const IconThemeData(
    color: Colors.white70, // Ikon
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.white), // Teks utama
    titleLarge: TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
    ), // Judul
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.black, // Latar belakang AppBar
    elevation: 0,
    iconTheme: IconThemeData(color: Colors.white70), // Ikon di AppBar
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  ),
  // Warna untuk hint text
  hintColor: Colors.grey.shade400,
);

class ThemeNotifier extends ValueNotifier<ThemeMode> {
  ThemeNotifier(ThemeMode value) : super(value);

  void toggleTheme() {
    value = value == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }
}

// Global ValueNotifier untuk tema
final themeNotifier = ThemeNotifier(ThemeMode.light);
