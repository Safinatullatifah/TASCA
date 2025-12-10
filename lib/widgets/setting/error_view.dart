import 'package:flutter/material.dart';

class ErrorView extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const ErrorView({
    Key? key,
    required this.errorMessage,
    required this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color errorColor = Theme.of(context).colorScheme.error;
    final Color primaryTextColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final Color secondaryTextColor = Theme.of(context).hintColor;
    final Color buttonColor = Theme.of(context).primaryColor;
    // ---

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 100, color: errorColor), // GANTI
          SizedBox(height: 20),
          Text(
            'Terjadi kesalahan',
            style: TextStyle(fontSize: 18, color: primaryTextColor), // GANTI
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              errorMessage,
              style: TextStyle(fontSize: 14, color: secondaryTextColor), // GANTI
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor, // GANTI
              foregroundColor: Colors.white,
            ),
            child: Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}