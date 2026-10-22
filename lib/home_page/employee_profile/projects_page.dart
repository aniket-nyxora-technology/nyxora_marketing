import 'package:flutter/material.dart';

import 'employee_data_service.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  Future<void> _editProject([Map<String, dynamic>? project]) async {
    final nameController = TextEditingController(
      text: project?['title']?.toString() ?? '',
    );
    final descriptionController = TextEditingController(
      text: project?['description']?.toString() ?? '',
    );
    final values = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(project == null ? 'New project' : 'Edit project'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Project name'),
            ),
            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, [
              nameController.text.trim(),
              descriptionController.text.trim(),
            ]),
            child: Text(project == null ? 'Create' : 'Save'),
          ),
        ],
      ),
    );
    nameController.dispose();
    descriptionController.dispose();
    if (values == null) return;
    if (values.first.isEmpty) {
      _message('Enter a project name.', isError: true);
      return;
    }
    final success = project == null
        ? await EmployeeDataService.createProject({
            'title': values.first,
            'description': values[1],
            'status': 'Active',
          })
        : await EmployeeDataService.updateProject(project['id'].toString(), {
            'title': values.first,
            'description': values[1],
          });
    _message(
      success
          ? project == null
                ? 'Project created.'
                : 'Project updated.'
          : EmployeeDataService.apiErrorNotifier.value ??
                'Project could not be saved.',
      isError: !success,
    );
  }

  Future<void> _deleteProject(Map<String, dynamic> project) async {
    final id = project['id']?.toString() ?? '';
    if (id.isEmpty) {
      _message(
        'Cannot delete this project: the server did not provide an ID.',
        isError: true,
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete project?'),
        content: Text('Delete "${project['title'] ?? 'project'}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final success = await EmployeeDataService.deleteProject(id);
    _message(
      success
          ? 'Project deleted.'
          : EmployeeDataService.apiErrorNotifier.value ??
                'Project could not be deleted.',
      isError: !success,
    );
  }

  void _message(String text, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: isError ? null : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF8FAFC),
    appBar: AppBar(
      backgroundColor: const Color(0xFF0F3966),
      title: const Text(
        'Projects & Goals',
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Colors.white,
          size: 18,
        ),
        onPressed: () => Navigator.pop(context),
      ),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _editProject(),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New Project'),
    ),
    body: ValueListenableBuilder<List<Map<String, dynamic>>>(
      valueListenable: EmployeeDataService.projectsNotifier,
      builder: (context, projects, _) => projects.isEmpty
          ? const Center(child: Text('No projects assigned.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];
                final progress = project['progressValue'];
                final progressValue = progress is num
                    ? (progress > 1 ? progress / 100 : progress).toDouble()
                    : 0.0;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                project['title']?.toString() ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (action) {
                                if (action == 'edit') _editProject(project);
                                if (action == 'delete') _deleteProject(project);
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if ((project['description'] ?? '')
                            .toString()
                            .isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(project['description'].toString()),
                        ],
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: progressValue.clamp(0, 1),
                        ),
                        const SizedBox(height: 8),
                        Text('Status: ${project['status'] ?? '—'}'),
                      ],
                    ),
                  ),
                );
              },
            ),
    ),
  );
}
