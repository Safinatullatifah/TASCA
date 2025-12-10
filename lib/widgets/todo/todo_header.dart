import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TodoHeader extends StatelessWidget {
  final bool isInSelectionMode;
  final int selectedCount;
  final VoidCallback onToggleSelectionMode;
  final VoidCallback onAddTodo;

  const TodoHeader({
    Key? key,
    required this.isInSelectionMode,
    required this.selectedCount,
    required this.onToggleSelectionMode,
    required this.onAddTodo,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color errorColor = Theme.of(context).colorScheme.error;
    final Color iconColor = Theme.of(context).iconTheme.color ?? Colors.black;
    final Color disabledColor = Theme.of(context).disabledColor;
    final Color selectionBgColor = primaryColor.withOpacity(0.1);
    final Color disabledBgColor = Theme.of(context).dividerColor.withOpacity(0.5);
    final TextStyle? titleStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: 25,
        );
    // ---

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'To Do',
            style: GoogleFonts.poppins(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: titleStyle?.color, // GANTI: Menggunakan warna dari tema
            ),
          ),
          Row(
            children: [
              if (isInSelectionMode)
                Container(
                  margin: const EdgeInsets.only(right: 12),
                  child: Text(
                    '$selectedCount dipilih',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: primaryColor, // Tetap menggunakan primaryColor (sudah dari tema)
                    ),
                  ),
                ),
              InkWell(
                onTap: onToggleSelectionMode,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color:
                        isInSelectionMode
                            ? selectionBgColor // GANTI
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isInSelectionMode ? Icons.close : Icons.delete_outline,
                    size: 24,
                    color:
                        isInSelectionMode
                            ? primaryColor // GANTI
                            : errorColor, // GANTI
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: isInSelectionMode ? null : onAddTodo,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color:
                        isInSelectionMode
                            ? disabledBgColor // GANTI
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.add,
                    size: 24,
                    color: isInSelectionMode ? disabledColor : iconColor, // GANTI
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}