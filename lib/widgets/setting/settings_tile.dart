import 'package:flutter/material.dart';

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color iconColor;
  final VoidCallback onTap;
  final bool showTrailing;

  const SettingsTile({
    Key? key,
    required this.icon,
    required this.title,
    required this.iconColor,
    required this.onTap,
    this.showTrailing = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black87;
    final subtitleColor = Theme.of(context).hintColor;
    // ---

    return ListTile(
      leading: Icon(icon, color: iconColor), // iconColor sudah di-pass dari setting_page
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: textColor, // GANTI
        ),
      ),
      trailing: showTrailing
          ? Icon(Icons.chevron_right, color: subtitleColor) // GANTI
          : null,
      onTap: onTap,
    );
  }
}