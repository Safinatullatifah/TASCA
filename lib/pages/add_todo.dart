import 'package:flutter/material.dart';
import 'package:tasca_mobile1/widgets/add_todo/add_todo_coach_mark.dart';

class AddTodoPage extends StatefulWidget {
  final Function(Map<String, dynamic>) onTodoAdded;

  const AddTodoPage({super.key, required this.onTodoAdded});

  @override
  _AddTodoPageState createState() => _AddTodoPageState();
}

class _AddTodoPageState extends State<AddTodoPage> {
  final TextEditingController _titleController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Global keys untuk coach mark
  final GlobalKey _titleInputKey = GlobalKey();
  // HAPUS KEY YANG TIDAK PERLU
  // final GlobalKey _priorityColorKey = GlobalKey();
  // final GlobalKey _prioritySelectionKey = GlobalKey();
  final GlobalKey _addTaskButtonKey = GlobalKey();

  // Coach mark manager
  // AddTodoCoachMark? _coachMark; // Kita nonaktifkan coach mark untuk halaman ini

  // HAPUS STATE PRIORITAS
  // String? _selectedUrgency;
  // String? _selectedImportance;
  // bool _showValidationError = false;

  @override
  void initState() {
    super.initState();
    // Inisialisasi coach mark setelah build pertama selesai
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _initCoachMark();
    // });
  }

  // HAPUS FUNGSI COACH MARK
  // void _initCoachMark() { ... }
  // void _showCoachMark() { ... }

  // HAPUS SEMUA FUNGSI PRIORITAS
  // int _getPriorityLevel() { ... }
  // String _getColorBasedOnPriority() { ... }
  // Color _getColorFromHex(String hexColor) { ... }

  void _addTodo() {
    if (_formKey.currentState!.validate()) {
      // HAPUS VALIDASI PRIORITAS
      // if (_selectedUrgency == null || _selectedImportance == null) { ... }
      
      // Kirim data HANYA title
      final task = {
        'title': _titleController.text.trim(),
        // 'priority': _getPriorityLevel(), // HAPUS
        // 'color': _getColorBasedOnPriority(), // HAPUS
      };
      widget.onTodoAdded(task);
    }
  }

  // HAPUS FUNGSI DESKRIPSI PRIORITAS
  // String _getPriorityDescription() { ... }

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color primaryColor = Theme.of(context).primaryColor;
    // final Color hintColor = Theme.of(context).hintColor;
    // final Color errorColor = Theme.of(context).colorScheme.error;
    // final Color textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final Color cardColor = Theme.of(context).cardColor;
    // final Color dividerColor = Theme.of(context).dividerColor;
    // ---

    return Padding(
      // Padding akan otomatis menggunakan warna tema BottomSheet
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: _titleInputKey,
                controller: _titleController,
                autofocus: true, // <-- Tambahkan ini agar keyboard langsung muncul
                decoration: InputDecoration(
                  hintText: 'To Do title...',
                  filled: true, // GANTI
                  fillColor: cardColor, // GANTI
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none, // GANTI
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              
              // --- SEMUA BAGIAN PRIORITAS DIHAPUS ---
              
              const SizedBox(height: 20),
              ElevatedButton(
                key: _addTaskButtonKey,
                onPressed: _addTodo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor, // GANTI
                  foregroundColor: Theme.of(context).colorScheme.onPrimary, // GANTI
                  padding: EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text('Add Todo'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// HAPUS WIDGET _PriorityChip
// class _PriorityChip extends StatelessWidget { ... }