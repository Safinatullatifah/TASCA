import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TodoEmptyState extends StatelessWidget {
  const TodoEmptyState({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color textColor = Theme.of(context).hintColor;
    // ---

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Image.asset(
            'images/empty.png',
            width: 250, // Ukuran asli dipertahankan
            height: 250,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 20),
          Text(
            'There are no scheduled tasks.',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor, // GANTI
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 10.0),
            child: Text(
              'Create a new task or activity to ensure it is always scheduled.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.normal,
                color: textColor, // GANTI
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}