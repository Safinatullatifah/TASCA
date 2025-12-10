import 'package:flutter/material.dart';

class SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const SettingsSection({
    Key? key,
    required this.title,
    required this.children,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color subtitleColor = Theme.of(context).hintColor;
    final Color cardColor = Theme.of(context).cardColor;
    // ---

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12.0, bottom: 8.0),
          child: Text(
            title,
            style: TextStyle(color: subtitleColor, fontSize: 16), // GANTI
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: cardColor, // GANTI
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}