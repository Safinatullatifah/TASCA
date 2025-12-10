import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color shadowColor = Theme.of(context).primaryColor.withOpacity(0.2);
    // ---

    return Scaffold(
      // GANTI: Scaffold akan otomatis menggunakan scaffoldBackgroundColor dari tema
      // Container dengan gradient dihapus
      body: Stack(
        children: [
          // Purple moon shadow in the top right corner
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: shadowColor, // GANTI
                    blurRadius: 70,
                    spreadRadius: 20,
                  ),
                ],
              ),
            ),
          ),

          // Purple moon shadow in the bottom left corner
          Positioned(
            bottom: 0,
            left: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: shadowColor.withOpacity(0.15), // GANTI
                    blurRadius: 60,
                    spreadRadius: 15,
                  ),
                ],
              ),
            ),
          ),

          // Main content (logo and text)
          SafeArea(
            child: Column(
              children: [
                // Add space at the top to push logo down
                const SizedBox(height: 80),

                // Logo and text in a centered column
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo dari folder images
                        Image.asset('images/logo.png', width: 280, height: 280),
                        const SizedBox(height: 40),
                        // Nama aplikasi dengan teks berwarna dan font Poppins
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'T',
                              style: GoogleFonts.poppins(
                                fontSize: 56,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue, // TETAP (Brand color)
                              ),
                            ),
                            Text(
                              'a',
                              style: GoogleFonts.poppins(
                                fontSize: 56,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue, // TETAP (Brand color)
                              ),
                            ),
                            Text(
                              's',
                              style: GoogleFonts.poppins(
                                fontSize: 56,
                                fontWeight: FontWeight.bold,
                                color: Colors.green, // TETAP (Brand color)
                              ),
                            ),
                            Text(
                              'c',
                              style: GoogleFonts.poppins(
                                fontSize: 56,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange, // TETAP (Brand color)
                              ),
                            ),
                            Text(
                              'a',
                              style: GoogleFonts.poppins(
                                fontSize: 56,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange, // TETAP (Brand color)
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
