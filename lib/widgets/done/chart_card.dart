import 'package:flutter/material.dart';

class ChartCard extends StatelessWidget {
  final String title;
  final String? dateRange;
  final Widget child;

  const ChartCard({super.key, required this.title, this.dateRange, required this.child});

  @override
  Widget build(BuildContext context) {
    // Ambil warna dari tema
    final Color cardColor = Theme.of(context).cardColor;
    final Color shadowColor = Theme.of(context).brightness == Brightness.light
        ? Colors.black12
        : Colors.white.withOpacity(0.05);
    final Color titleColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final Color dateColor = Theme.of(context).hintColor;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor, // GANTI: Menggunakan cardColor dari tema
        borderRadius: BorderRadius.circular(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title, 
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: titleColor // GANTI: Menggunakan titleColor dari tema
                )
              ),
              if (dateRange != null)
                Text(
                  dateRange!, 
                  style: TextStyle(
                    color: dateColor, // GANTI: Menggunakan dateColor (hintColor) dari tema
                    fontSize: 12
                  )
                ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(height: 150, child: child),
        ],
      ),
    );
  }
}