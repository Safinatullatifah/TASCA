import 'package:flutter/material.dart';

class NoInternetView extends StatelessWidget {
  final VoidCallback onRetry;

  const NoInternetView({Key? key, required this.onRetry}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color iconColor = Theme.of(context).hintColor.withOpacity(0.7);
    final Color textColor = Theme.of(context).hintColor;
    final Color buttonColor = Theme.of(context).primaryColor;
    // ---

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off_rounded, size: 100, color: iconColor), // GANTI
          SizedBox(height: 20),
          Text(
            'Tidak ada koneksi internet',
            style: TextStyle(fontSize: 18, color: textColor), // GANTI
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor, // GANTI
              foregroundColor:
                  Colors.white, // Asumsi tombol primary selalu teks putih
            ),
            child: Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}
