import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:tasca_mobile1/providers/task_provider.dart';
import 'package:tasca_mobile1/services/task_service.dart';
import 'package:tasca_mobile1/widgets/add_task/add_task_coach_mark.dart';

// Konstanta untuk mode pengujian coach mark
// Set ke true untuk menampilkan button testing, false untuk production
const bool TESTING_MODE = false;

class AddTaskPage extends StatefulWidget {
  final int todoId;
  final int? taskId;
  final Map<String, dynamic>? initialData;
  final VoidCallback onTaskAdded;

  const AddTaskPage({
    super.key,
    required this.todoId,
    this.taskId,
    this.initialData,
    required this.onTaskAdded,
  });

  @override
  _AddTaskPageState createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TaskService _taskService = TaskService();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  // int _selectedPriority = 0; // <-- HAPUS STATE INI
  bool _isLoading = false;

  // Global keys untuk coach mark
  final GlobalKey _titleKey = GlobalKey();
  final GlobalKey _notesKey = GlobalKey();
  final GlobalKey _priorityKey = GlobalKey(); // <-- Key ini masih dipakai, tapi widget-nya akan dihapus
  final GlobalKey _deadlineDateKey = GlobalKey();
  final GlobalKey _deadlineTimeKey = GlobalKey();

  late AddTaskCoachMark _coachMark;

  @override
  void initState() {
    super.initState();
    // Populate fields if editing existing task
    if (widget.initialData != null) {
      _titleController.text = widget.initialData!['title'] ?? '';
      _notesController.text = widget.initialData!['description'] ?? '';
      // _selectedPriority = widget.initialData!['priority'] ?? 0; // <-- HAPUS INI

      // Parse deadline if exists
      if (widget.initialData!['deadline'] != null) {
        // Parse the deadline and convert to local time
        DateTime deadline =
            DateTime.parse(widget.initialData!['deadline']).toLocal();
        _selectedDate = DateTime(deadline.year, deadline.month, deadline.day);
        _selectedTime = TimeOfDay(hour: deadline.hour, minute: deadline.minute);
      }
    }

    // Inisialisasi coach mark
    _coachMark = AddTaskCoachMark(
      context: context,
      titleKey: _titleKey,
      notesKey: _notesKey,
      priorityKey: _priorityKey, // Biarkan key-nya untuk coach mark (meski widget aslinya hilang)
      deadlineDateKey: _deadlineDateKey,
      deadlineTimeKey: _deadlineTimeKey,
    );

    // Tampilkan coach mark setelah frame pertama
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (TESTING_MODE) {
        // Untuk pengujian, selalu tampilkan
        _coachMark.showCoachMark();
      } else {
        // Untuk produksi, cek shared preference
        _coachMark.showCoachMarkIfNeeded();
      }
    });
  }

  // Method untuk menampilkan coach mark saat tombol bantuan diklik
  void _showCoachMark() {
    // Reset status untuk menampilkan ulang
    if (!TESTING_MODE) {
      AddTaskCoachMark.resetCoachMarkStatus().then((_) {
        _coachMark.showCoachMark();
      });
    } else {
      _coachMark.showCoachMark();
    }
  }

  // --- HAPUS SEMUA FUNGSI PRIORITAS ---
  // void _showPriorityBottomSheet() { ... }
  // String _getPriorityText(int priority) { ... }
  // --- AKHIR PENGHAPUSAN ---


  Future<void> _selectDate(BuildContext context) async {
    // Fix: Ensure initialDate is not before firstDate
    final DateTime now = DateTime.now();
    final DateTime firstDate = now;

    // Ensure initialDate is valid (not before firstDate)
    final DateTime initialDate = (_selectedDate != null && _selectedDate!.isAfter(now))
        ? _selectedDate!
        : now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2101),
      // DatePicker akan otomatis menggunakan tema
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      // TimePicker akan otomatis menggunakan tema
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  // Prepare the request body for both add and update
  Map<String, dynamic> _prepareRequestBody() {
    // Prepare deadline in the format expected by the API
    String? deadlineString;
    if (_selectedDate != null) {
      final hour = _selectedTime?.hour ?? 23;
      final minute = _selectedTime?.minute ?? 59;

      final deadline =
          DateTime(
            _selectedDate!.year,
            _selectedDate!.month,
            _selectedDate!.day,
            hour,
            minute,
            00,
          ).toUtc();

      deadlineString = deadline.toIso8601String();
    }

    // Request body
    final Map<String, dynamic> requestBody = {
      'title': _titleController.text,
      'description': _notesController.text,
      // 'priority': _selectedPriority, // <-- HAPUS INI
    };

    if (deadlineString != null) {
      requestBody['deadline'] = deadlineString;
    }

    return requestBody;
  }

  // Add a new task using TaskService with Provider
  Future<void> _addTask() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Task title is required')));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Prepare request body
      final requestBody = _prepareRequestBody();

      // Use TaskService with Provider support
      await _taskService.addTask(context, widget.todoId, requestBody);

      // Call the callback
      widget.onTaskAdded();

      // Show success message and navigate back
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Task added successfully')));

      // Menggunakan WidgetsBinding untuk memastikan sinkronisasi terjadi setelah build selesai
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Manually sync the provider
        try {
          final taskProvider = Provider.of<TaskProvider>(
            context,
            listen: false,
          );
          taskProvider.dataChanged = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              taskProvider.syncTaskChanges();
            }
          });
        } catch (e) {
          debugPrint('Provider sync error (non-critical): $e');
        }
      });
    } catch (e) {
      print('Add Task Error: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Update an existing task using TaskService with Provider
  Future<void> _updateTask() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Task title is required')));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Prepare request body
      final requestBody = _prepareRequestBody();

      // Use TaskService with Provider support
      await _taskService.updateTask(
        context,
        widget.todoId,
        widget.taskId!,
        requestBody,
      );

      // Call the callback
      widget.onTaskAdded();

      // Show success message and navigate back
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Task updated successfully')));

      // Menggunakan WidgetsBinding untuk memastikan sinkronisasi terjadi setelah build selesai
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Manually sync the provider
        try {
          final taskProvider = Provider.of<TaskProvider>(
            context,
            listen: false,
          );
          taskProvider.dataChanged = true; // Set flag bahwa data telah berubah

          // Gunakan WidgetsBinding untuk menghindari error build
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              taskProvider.syncTaskChanges();
            }
          });
        } catch (e) {
          debugPrint('Provider sync error (non-critical): $e');
        }
      });
    } catch (e) {
      print('Update Task Error: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Call the appropriate function based on whether we're adding or editing
  void _addOrUpdateTask() {
    if (widget.taskId == null) {
      _addTask();
    } else {
      _updateTask();
    }
  }

  bool _isTaskReady() {
    bool isTitleFilled = _titleController.text.trim().isNotEmpty;

    // bool isDeadlineValid = _selectedDate != null && _selectedTime != null; // Deadline tidak lagi wajib
    
    return isTitleFilled;
  }

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color disabledColor = Theme.of(context).disabledColor;
    final Color onPrimaryColor = Theme.of(context).colorScheme.onPrimary; // Teks di atas primary
    final Color hintColor = Theme.of(context).hintColor;
    final Color progressIndicatorColor = onPrimaryColor; // Teks di atas primary
    final Color cardColor = Theme.of(context).cardColor;
    final Color iconColor = Theme.of(context).iconTheme.color ?? hintColor;
    // ---

    return Scaffold(
      // Scaffold akan otomatis menggunakan scaffoldBackgroundColor
      appBar: AppBar(
        // AppBar akan otomatis menggunakan appBarTheme
        leading: IconButton(
          icon: Icon(Icons.close), // Akan menggunakan appBarTheme.iconTheme.color
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.taskId == null ? 'Add Task' : 'Edit Task'), // Akan menggunakan appBarTheme.titleTextStyle
        actions: [
          // ✅ BUTTON TESTING COACH MARK
          if (TESTING_MODE)
            IconButton(
              icon: Icon(
                Icons.help_outline,
                color: Colors.blue, // Biarkan biru untuk testing
              ),
              onPressed: _showCoachMark,
              tooltip: 'Show Coach Mark (Testing)',
            ),
          
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Center(
                child: SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: progressIndicatorColor, // GANTI
                    strokeWidth: 2,
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: TextButton(
                onPressed: _isTaskReady() ? _addOrUpdateTask : null,
                style: TextButton.styleFrom(
                  backgroundColor:
                      _isTaskReady()
                          ? primaryColor // GANTI
                          : disabledColor, // GANTI
                ),
                child: Text(
                  widget.taskId == null ? 'Add' : 'Save',
                  style: TextStyle(
                    color:
                        _isTaskReady()
                            ? onPrimaryColor // GANTI
                            : hintColor, // GANTI
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: _titleKey,
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'Add Task...',
                  filled: true,
                  fillColor: cardColor, // GANTI
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none, // Hapus border agar menyatu
                  ),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                key: _notesKey,
                controller: _notesController,
                decoration: InputDecoration(
                  hintText: 'Add Notes...',
                  filled: true,
                  fillColor: cardColor, // GANTI
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none, // Hapus border
                  ),
                ),
                maxLines: 3,
              ),
              SizedBox(height: 16),
              
              // --- HAPUS BAGIAN PRIORITAS ---
              // ListTile(
              //   key: _priorityKey,
              //   title: Text('Priority'),
              //   subtitle: Text(_getPriorityText(_selectedPriority)),
              //   trailing: Icon(Icons.chevron_right, color: iconColor), // GANTI
              //   onTap: _showPriorityBottomSheet,
              // ),
              // -----------------------------

              ListTile(
                key: _deadlineDateKey,
                leading: Icon(Icons.calendar_today, color: iconColor), // GANTI
                title: Text('Deadline (day)'),
                trailing: Text(
                  _selectedDate != null
                      ? DateFormat('dd MMM yyyy').format(_selectedDate!)
                      : 'None',
                ),
                onTap: () => _selectDate(context),
              ),
              ListTile(
                key: _deadlineTimeKey,
                leading: Icon(Icons.access_time, color: iconColor), // GANTI
                title: Text('Deadline (time)'),
                trailing: Text(
                  _selectedTime != null
                      ? _selectedTime!.format(context)
                      : 'None',
                ),
                onTap: () => _selectTime(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}