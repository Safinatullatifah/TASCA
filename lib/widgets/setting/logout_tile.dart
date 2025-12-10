import 'package:flutter/material.dart';

class LogoutTile extends StatelessWidget {
  final VoidCallback onTap;

  const LogoutTile({
    Key? key,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color cardColor = Theme.of(context).cardColor;
    final Color errorColor = Theme.of(context).colorScheme.error;
    // ---

    return Container(
      decoration: BoxDecoration(
        color: cardColor, // GANTI: Menggunakan cardColor
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        title: Center(
          child: Text(
            'Log Out',
            style: TextStyle(
              color: errorColor, // GANTI: Menggunakan errorColor
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}