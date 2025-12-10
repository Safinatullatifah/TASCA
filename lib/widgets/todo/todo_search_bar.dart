import 'package:flutter/material.dart';

class TodoSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onSearch;

  const TodoSearchBar({
    Key? key,
    required this.controller,
    required this.onSearch,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color cardColor = Theme.of(context).cardColor;
    final Color hintColor = Theme.of(context).hintColor;
    // ✅ PERBAIKAN: Tambahkan fallback color (??) jika iconTheme.color null
    final Color iconColor = Theme.of(context).iconTheme.color ?? hintColor;
    // ---

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: 'Cari Task....',
          hintStyle: TextStyle(color: hintColor), // GANTI
          prefixIcon: Icon(Icons.search, color: iconColor), // GANTI
          suffixIcon:
              controller.text.isNotEmpty
                  ? IconButton(
                    icon: Icon(Icons.clear, color: iconColor), // GANTI
                    onPressed: () {
                      controller.clear();
                      onSearch('');
                    },
                  )
                  : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: cardColor, // GANTI
        ),
        onChanged: onSearch,
      ),
    );
  }
}