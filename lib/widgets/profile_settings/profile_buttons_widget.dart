import 'package:flutter/material.dart';

class ProfileButtonsWidget extends StatelessWidget {
  final bool isEdited;
  final VoidCallback onReset;
  final VoidCallback onSave;

  const ProfileButtonsWidget({
    Key? key,
    required this.isEdited,
    required this.onReset,
    required this.onSave,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color resetBackgroundColor = Theme.of(context).cardColor;
    final Color resetForegroundColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final Color resetDisabledBackgroundColor = Theme.of(context).cardColor.withOpacity(0.7);
    final Color resetDisabledForegroundColor = Theme.of(context).disabledColor;
    final Color resetBorderColor = Theme.of(context).dividerColor;
    // ---

    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: isEdited ? onReset : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: resetBackgroundColor, // GANTI
              foregroundColor: resetForegroundColor, // GANTI
              disabledBackgroundColor: resetDisabledBackgroundColor, // GANTI
              disabledForegroundColor: resetDisabledForegroundColor, // GANTI
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              side: BorderSide(
                color: resetBorderColor, // GANTI
              ),
            ),
            child: const Text('Reset'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: isEdited ? onSave : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor, // GANTI
              foregroundColor: Colors.white, // Asumsi tombol primary selalu teks putih
              disabledBackgroundColor: primaryColor.withOpacity(0.5), // GANTI
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Save'),
          ),
        ),
      ],
    );
  }
}