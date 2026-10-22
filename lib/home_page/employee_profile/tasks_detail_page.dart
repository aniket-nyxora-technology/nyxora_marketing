import 'package:flutter/material.dart';

import 'employee_data_service.dart';

class TasksDetailPage extends StatefulWidget {
  const TasksDetailPage({super.key});

  @override
  State<TasksDetailPage> createState() => _TasksDetailPageState();
}

class _TasksDetailPageState extends State<TasksDetailPage> {
  Future<void> _createTask() async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    var priority = 'MEDIUM';
    final task = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            DropdownButtonFormField<String>(
              value: priority,
              items: const [
                DropdownMenuItem(value: 'HIGH', child: Text('High')),
                DropdownMenuItem(value: 'MEDIUM', child: Text('Medium')),
                DropdownMenuItem(value: 'LOW', child: Text('Low')),
              ],
              onChanged: (value) {
                if (value != null) priority = value;
              },
              decoration: const InputDecoration(labelText: 'Priority'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, {
              'title': titleController.text.trim(),
              'description': descriptionController.text.trim(),
              'priority': priority,
              'status': 'TODO',
            }),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    titleController.dispose();
    descriptionController.dispose();
    if (task == null) return;
    if ((task['title'] as String).isEmpty) {
      _showMessage('Enter a title before creating the task.');
      return;
    }
    final success = await EmployeeDataService.createTask(task);
    _showMessage(
      success
          ? 'Task created.'
          : EmployeeDataService.apiErrorNotifier.value ??
                'Task could not be created.',
      isError: !success,
    );
  }

  Future<void> _toggleTask(Map<String, dynamic> task) async {
    final current = (task['status'] ?? 'TODO').toString().toUpperCase();
    final success = await EmployeeDataService.updateTaskStatus(
      task['id'].toString(),
      current == 'COMPLETED' ? 'TODO' : 'COMPLETED',
    );
    _showMessage(
      success
          ? 'Task status updated.'
          : EmployeeDataService.apiErrorNotifier.value ??
                'Task could not be updated.',
      isError: !success,
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? null : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tasks & Assignments',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Operational Deliverables',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createTask,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Task'),
      ),
      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: EmployeeDataService.tasksNotifier,
        builder: (context, tasks, _) {
          final completed = tasks
              .where(
                (t) =>
                    (t['status'] ?? '').toString().toUpperCase() == 'COMPLETED',
              )
              .length;
          final pending = tasks.length - completed;

          return Column(
            children: [
              // Summary Counters
              Container(
                padding: const EdgeInsets.all(16),
                color: const Color(0xFF0F3966),
                child: Row(
                  children: [
                    _buildTaskCounter(
                      'Total Tasks',
                      tasks.length.toString(),
                      const Color(0xFF2DD4BF),
                    ),
                    const SizedBox(width: 12),
                    _buildTaskCounter(
                      'Pending Action',
                      pending.toString(),
                      const Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 12),
                    _buildTaskCounter(
                      'Completed',
                      completed.toString(),
                      const Color(0xFF10B981),
                    ),
                  ],
                ),
              ),

              // Task List
              Expanded(
                child: tasks.isEmpty
                    ? const Center(child: Text('No assigned tasks available.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: tasks.length,
                        itemBuilder: (context, idx) {
                          final task = tasks[idx];
                          final isCompleted =
                              (task['status'] ?? '').toString().toUpperCase() ==
                              'COMPLETED';
                          final priority = task['priority'] ?? 'MEDIUM';

                          Color priorityColor = const Color(0xFF2DD4BF);
                          if (priority == 'HIGH')
                            priorityColor = const Color(0xFFEF4444);
                          if (priority == 'LOW')
                            priorityColor = const Color(0xFF10B981);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isCompleted
                                    ? const Color(0xFF10B981)
                                          .withValues(alpha: 0.3)
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () => _toggleTask(task),
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    margin: const EdgeInsets.only(top: 2),
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: isCompleted
                                          ? const Color(0xFF10B981)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: isCompleted
                                            ? const Color(0xFF10B981)
                                            : const Color(0xFF64748B),
                                        width: 2,
                                      ),
                                    ),
                                    child: isCompleted
                                        ? const Icon(
                                            Icons.check,
                                            size: 14,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        task['title'] ?? '',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: isCompleted
                                              ? const Color(0xFF64748B)
                                              : const Color(0xFF0F172A),
                                          decoration: isCompleted
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: priorityColor.withValues(
                                                alpha: 0.15,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              '$priority PRIORITY',
                                              style: TextStyle(
                                                color: priorityColor,
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            task['category'] ?? '',
                                            style: const TextStyle(
                                              color: Color(0xFF64748B),
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.access_time_rounded,
                                            size: 12,
                                            color: Color(0xFF64748B),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Due: ${task['dueDate']}',
                                            style: const TextStyle(
                                              color: Color(0xFF64748B),
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTaskCounter(String label, String count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
