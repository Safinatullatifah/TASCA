import 'package:flutter/material.dart';

class ProfileFieldWidget extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool editable;
  final Function(String)? onChanged;

  const ProfileFieldWidget({
    Key? key,
    required this.label,
    required this.controller,
    this.editable = false,
    this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color labelColor = Theme.of(context).hintColor.withOpacity(0.7);
    final Color borderColor = Theme.of(context).dividerColor;
    final Color editableBackgroundColor = Theme.of(context).cardColor; // Ganti Colors.white
    final Color readOnlyBackgroundColor = Theme.of(context).dividerColor.withOpacity(0.2); // Ganti Colors.grey.shade50
    final Color editableTextColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final Color readOnlyTextColor = Theme.of(context).hintColor; // Ganti Colors.grey.shade700
    // ---

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, color: labelColor), // GANTI
        ),
        const SizedBox(height: 6),
        Container(
          height: 50,
          decoration: BoxDecoration(
            border: Border.all(color: borderColor), // GANTI
            borderRadius: BorderRadius.circular(8),
            color: editable ? editableBackgroundColor : readOnlyBackgroundColor, // GANTI
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12.0),
                  child: TextField(
                    controller: controller,
                    readOnly: !editable,
                    enabled: editable,
                    onChanged: onChanged,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: TextStyle(
                      fontSize: 15,
                      color: editable ? editableTextColor : readOnlyTextColor, // GANTI
                    ),
                  ),
                ),
              ),
              if (editable)
                const Padding(padding: EdgeInsets.only(right: 12.0)),
            ],
          ),
        ),
      ],
    );
  }
}