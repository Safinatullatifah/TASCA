import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  final String title;
  final String value;

  const StatCard({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    // Ambil warna dan style dari tema
    final Color cardColor = Theme.of(context).cardColor;
    final Color shadowColor = Theme.of(context).brightness == Brightness.light
        ? Colors.black12
        : Colors.white.withOpacity(0.05); // Shadow yang lebih subtle untuk dark mode
    final Color titleColor = Theme.of(context).hintColor; // hintColor cocok untuk teks "Task Done"
    final TextStyle? valueStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: 20, // Tetap 20, tapi ambil bold dan color dari tema
        );

    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor, // GANTI: Menggunakan cardColor dari tema
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: shadowColor, // GANTI: Menggunakan shadowColor dinamis
              blurRadius: 4, 
              offset: Offset(2, 2)
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title, 
              style: TextStyle(color: titleColor) // GANTI: Menggunakan titleColor dari tema
            ),
            const SizedBox(height: 4),
            Text(
              value, 
              style: valueStyle // GANTI: Menggunakan valueStyle dari tema
            ),
          ],
        ),
      ),
    );
  }
}