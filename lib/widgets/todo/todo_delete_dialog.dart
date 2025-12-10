import 'package:flutter/material.dart';

class TodoDeleteDialog extends StatelessWidget {
  final bool isSingleTodo;
  final int? count;
  final VoidCallback onDelete;

  const TodoDeleteDialog({
    Key? key,
    required this.isSingleTodo,
    this.count,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    // AlertDialog secara otomatis menggunakan cardColor dan textTheme dari tema
    final Color errorColor = Theme.of(context).colorScheme.error;
    // ---

    return AlertDialog(
      title: const Text('Hapus Todo'),
      content: Text(
        isSingleTodo
            ? 'Apakah Anda yakin ingin menghapus todo ini?'
            : 'Apakah Anda yakin ingin menghapus $count todo yang dipilih?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: onDelete,
          child: Text(
            'Hapus',
            style: TextStyle(color: errorColor), // GANTI
          ),
        ),
      ],
    );
  }
}