import 'package:flutter/material.dart';

class TodoSelectionFAB extends StatelessWidget {
  final int selectedCount;
  final VoidCallback onPressed;

  const TodoSelectionFAB({
    Key? key,
    required this.selectedCount,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color errorColor = Theme.of(context).colorScheme.error;
    final Color onErrorColor = Theme.of(context).colorScheme.onError; // Biasanya putih
    // ---

    return Padding(
      padding: const EdgeInsets.only(bottom: 90.0),
      child: FloatingActionButton.extended(
        onPressed: onPressed,
        backgroundColor: errorColor, // GANTI
        icon: Icon(Icons.delete_outline, color: onErrorColor), // GANTI
        label: Text(
          'Hapus ($selectedCount)',
          style: TextStyle(color: onErrorColor), // GANTI
        ),
        extendedPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }
}