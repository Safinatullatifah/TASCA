import 'package:flutter/material.dart';
import 'package:tasca_mobile1/utils/task_utils.dart';
import 'package:provider/provider.dart';
import 'package:tasca_mobile1/providers/task_provider.dart';

class TaskListWidget extends StatelessWidget {
  final bool isLoading;
  final String? errorMessage;
  final List<dynamic> tasks;
  final GlobalKey addNewTaskKey;
  final VoidCallback onAddTaskTapped;
  final Function(dynamic) onTaskTapped;
  final Function(int, bool) onToggleCompletion;
  final Function(int) onDeleteTask;

  const TaskListWidget({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.tasks,
    required this.addNewTaskKey,
    required this.onAddTaskTapped,
    required this.onTaskTapped,
    required this.onToggleCompletion,
    required this.onDeleteTask,
  });

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color cardColor = Theme.of(context).cardColor;
    final Color shadowColor = Theme.of(context).shadowColor.withOpacity(0.05);
    final Color hintColor = Theme.of(context).hintColor;
    final Color errorColor = Theme.of(context).colorScheme.error;
    final Color onErrorColor = Theme.of(context).colorScheme.onError;
    final Color completedColor = Colors.green; // Tetap hijau untuk status "selesai"
    final Color disabledCardColor = Theme.of(context).dividerColor.withOpacity(0.3);
    final Color textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final Color textDisabledColor = Theme.of(context).disabledColor;
    final Color borderColor = Theme.of(context).dividerColor;
    // ---

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    } else if (errorMessage != null) {
      return Center(child: Text('Error: $errorMessage'));
    } else if (tasks.isEmpty) {
      return GestureDetector(
        key: addNewTaskKey,
        onTap: onAddTaskTapped,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor, // GANTI
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: shadowColor, // GANTI
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(Icons.add, color: hintColor), // GANTI
              const SizedBox(width: 10),
              Text(
                'Add New Task...',
                style: TextStyle(color: hintColor), // GANTI
              ),
            ],
          ),
        ),
      );
    } else {
      return Column(
        children: [
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return Dismissible(
                key: Key('task-${task['id']}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20.0),
                  decoration: BoxDecoration(
                    color: errorColor, // GANTI
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.delete,
                        color: onErrorColor, // GANTI
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Delete',
                        style: TextStyle(
                          color: onErrorColor, // GANTI
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                confirmDismiss: (direction) async {
                  bool confirmDelete = false;
                  await showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      // AlertDialog otomatis pakai tema
                      return AlertDialog(
                        title: const Text('Hapus Task'),
                        content: const Text(
                          'Apakah Anda yakin ingin menghapus task ini?',
                        ),
                        actions: [
                          TextButton(
                            child: const Text('Batal'),
                            onPressed: () {
                              Navigator.of(context).pop();
                              confirmDelete = false;
                            },
                          ),
                          TextButton(
                            child: Text(
                              'Hapus',
                              style: TextStyle(color: errorColor), // GANTI
                            ),
                            onPressed: () {
                              confirmDelete = true;
                              Navigator.of(context).pop();
                            },
                          ),
                        ],
                      );
                    },
                  );
                  return confirmDelete;
                },
                onDismissed: (direction) {
                  onDeleteTask(task['id']);
                },
                child: GestureDetector(
                  onTap: () => onTaskTapped(task),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: task['is_complete'] ? disabledCardColor : cardColor, // GANTI
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: shadowColor, // GANTI
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => onToggleCompletion(task['id'], task['is_complete']),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: task['is_complete']
                                      ? completedColor // GANTI
                                      : borderColor, // GANTI
                                  width: 2,
                                ),
                                color: task['is_complete']
                                    ? completedColor.withOpacity(0.2) // GANTI
                                    : Colors.transparent,
                              ),
                              child: task['is_complete']
                                  ? Center(
                                      child: Icon(
                                        Icons.check,
                                        color: completedColor, // GANTI
                                        size: 16,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 12.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task['title'] ?? 'Unnamed Task',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: task['is_complete'] ? textDisabledColor : textColor, // GANTI
                                  ),
                                ),
                                if (task['description'] != null &&
                                    task['description'].toString().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      task['description'],
                                      style: TextStyle(
                                        color: task['is_complete']
                                            ? textDisabledColor // GANTI
                                            : hintColor, // GANTI
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        // TaskUtils.getPriorityColor BUKAN bagian dari UI Shell, biarkan.
                                        color: TaskUtils.getPriorityColor(task['priority'] ?? 0),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        TaskUtils.getPriorityShortText(task['priority'] ?? 0),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (task['deadline'] != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          // TaskUtils.getDeadlineColor BUKAN bagian dari UI Shell, biarkan.
                                          color: TaskUtils.getDeadlineColor(task['deadline']),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          TaskUtils.formatDeadline(task['deadline']),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          GestureDetector(
            key: addNewTaskKey,
            onTap: onAddTaskTapped,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor, // GANTI
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: shadowColor, // GANTI
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.add, color: hintColor), // GANTI
                  const SizedBox(width: 10),
                  Text(
                    'Add New Task...',
                    style: TextStyle(color: hintColor), // GANTI
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
  }
}