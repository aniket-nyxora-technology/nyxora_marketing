import 'package:flutter/material.dart';

import 'employee_data_service.dart';
import '../../../services/nyxora_marketing_api_service.dart';

class NewsAnnouncementsDetailPage extends StatefulWidget {
  const NewsAnnouncementsDetailPage({super.key});

  @override
  State<NewsAnnouncementsDetailPage> createState() =>
      _NewsAnnouncementsDetailPageState();
}

class _NewsAnnouncementsDetailPageState
    extends State<NewsAnnouncementsDetailPage> {
  final NyxoraMarketingApiService _api = NyxoraMarketingApiService();
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'all';
  bool _isSaving = false;

  Future<void> _refresh() async {
    await EmployeeDataService.refreshAnnouncements();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _filtered(
    List<Map<String, dynamic>> announcements,
  ) {
    final query = _searchController.text.trim().toLowerCase();
    return announcements.where((item) {
      final status = (item['status'] ?? 'published').toString().toLowerCase();
      final matchesStatus =
          _selectedStatus == 'all' || status == _selectedStatus;
      final matchesSearch =
          query.isEmpty ||
          (item['title'] ?? '').toString().toLowerCase().contains(query) ||
          (item['description'] ?? '').toString().toLowerCase().contains(query);
      return matchesStatus && matchesSearch;
    }).toList();
  }

  Future<void> _createAnnouncement() async {
    final payload = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AnnouncementFormSheet(),
    );
    if (payload == null || !mounted) return;
    await _mutate(
      () => _api.createAnnouncement(payload),
      successMessage: 'Announcement created.',
    );
  }

  Future<void> _editAnnouncement(Map<String, dynamic> item) async {
    final id = item['id']?.toString() ?? '';
    if (id.isEmpty) {
      _showMessage('This announcement is missing its API ID.');
      return;
    }
    Map<String, dynamic> current = item;
    try {
      final response = await _api.getAnnouncement(id);
      if (response['success'] != true) {
        throw StateError(
          response['message']?.toString() ?? 'Could not load announcement.',
        );
      }
      final data = response['data'];
      final record = data is Map
          ? Map<String, dynamic>.from(
              data['announcement'] is Map ? data['announcement'] as Map : data,
            )
          : <String, dynamic>{};
      current = {
        ...item,
        ...record,
        'description': record['content'] ?? item['description'],
        'date': record['publishDate'] ?? item['date'],
      };
    } catch (error) {
      _showMessage('Could not load announcement: $error');
      return;
    }
    if (!mounted) return;
    final payload = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AnnouncementFormSheet(announcement: current),
    );
    if (payload == null || !mounted) return;
    await _mutate(
      () => _api.updateAnnouncement(id, payload),
      successMessage: 'Announcement updated.',
    );
  }

  Future<void> _togglePinned(Map<String, dynamic> item) async {
    final id = item['id']?.toString() ?? '';
    if (id.isEmpty) {
      _showMessage('This announcement is missing its API ID.');
      return;
    }
    await _mutate(
      () => _api.updateAnnouncement(id, {'pinned': item['pinned'] != true}),
      successMessage: item['pinned'] == true
          ? 'Announcement unpinned.'
          : 'Announcement pinned.',
    );
  }

  Future<void> _deleteAnnouncement(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete announcement?'),
        content: Text('Delete "${item['title']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final id = item['id']?.toString() ?? '';
    if (id.isEmpty) {
      _showMessage('This announcement is missing its API ID.');
      return;
    }
    await _mutate(
      () => _api.deleteAnnouncement(id),
      successMessage: 'Announcement deleted.',
    );
  }

  Future<void> _mutate(
    Future<Map<String, dynamic>> Function() request, {
    required String successMessage,
  }) async {
    setState(() => _isSaving = true);
    try {
      final response = await request();
      if (response['success'] != true) {
        throw StateError(
          response['message']?.toString() ?? 'Announcement request failed.',
        );
      }
      final refreshed = await EmployeeDataService.refreshAnnouncements();
      if (!mounted) return;
      _showMessage(
        refreshed
            ? successMessage
            : '$successMessage The list could not be refreshed.',
      );
    } catch (error) {
      if (mounted) _showMessage('Announcement request failed: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void initState() {
    super.initState();
    EmployeeDataService.refreshAnnouncements();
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
              'Company Announcements',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Corporate News & Circulars',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isSaving ? null : _createAnnouncement,
        backgroundColor: const Color(0xFF0D9488),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Announcement'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search announcements',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final status in const [
                  ('all', 'All'),
                  ('published', 'Published'),
                  ('draft', 'Drafts'),
                  ('archived', 'Archived'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(status.$2),
                      selected: _selectedStatus == status.$1,
                      onSelected: (_) =>
                          setState(() => _selectedStatus = status.$1),
                    ),
                  ),
              ],
            ),
          ),
          if (_isSaving) const LinearProgressIndicator(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: ValueListenableBuilder<List<Map<String, dynamic>>>(
                valueListenable: EmployeeDataService.announcementsNotifier,
                builder: (context, list, _) {
                  final filtered = _filtered(list);
                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.isEmpty ? 1 : filtered.length,
                    itemBuilder: (context, idx) {
                      if (filtered.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.only(top: 100),
                          child: Center(
                            child: Text('No matching announcements.'),
                          ),
                        );
                      }
                      final item = filtered[idx];
                      final tag = (item['tag'] ?? 'NOTICE')
                          .toString()
                          .toUpperCase();
                      final status = (item['status'] ?? 'published')
                          .toString()
                          .toUpperCase();
                      final tagColor = switch ((item['priority'] ??
                              item['type'] ??
                              '')
                          .toString()) {
                        'high' || 'urgent' => const Color(0xFFDC2626),
                        'medium' || 'event' => const Color(0xFFF59E0B),
                        _ => const Color(0xFF10B981),
                      };
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: item['pinned'] == true
                                ? const Color(0xFF99F6E4)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tagColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    tag,
                                    style: TextStyle(
                                      color: tagColor,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  status,
                                  style: const TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 10,
                                  ),
                                ),
                                const Spacer(),
                                if (item['pinned'] == true)
                                  const Icon(
                                    Icons.push_pin_rounded,
                                    size: 16,
                                    color: Color(0xFF0D9488),
                                  ),
                                PopupMenuButton<String>(
                                  onSelected: (action) {
                                    if (action == 'edit') {
                                      _editAnnouncement(item);
                                    } else if (action == 'pin') {
                                      _togglePinned(item);
                                    } else if (action == 'delete') {
                                      _deleteAnnouncement(item);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'pin',
                                      child: Text(
                                        item['pinned'] == true
                                            ? 'Unpin'
                                            : 'Pin',
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              (item['title'] ?? '').toString(),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              (item['description'] ?? '').toString(),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item['author'] ?? ''}  ${(item['date'] ?? '').toString()}',
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ),
                                if (item['tags'] is List)
                                  Text(
                                    (item['tags'] as List).join(', '),
                                    style: const TextStyle(
                                      color: Color(0xFF0D9488),
                                      fontSize: 10,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementFormSheet extends StatefulWidget {
  final Map<String, dynamic>? announcement;

  const _AnnouncementFormSheet({this.announcement});

  @override
  State<_AnnouncementFormSheet> createState() => _AnnouncementFormSheetState();
}

class _AnnouncementFormSheetState extends State<_AnnouncementFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _content;
  late final TextEditingController _author;
  late final TextEditingController _publishDate;
  late final TextEditingController _tags;
  late final TextEditingController _imageUrl;
  late String _type;
  late String _priority;
  late String _status;
  late String _audience;
  late bool _pinned;

  @override
  void initState() {
    super.initState();
    final item = widget.announcement;
    _title = TextEditingController(text: item?['title']?.toString() ?? '');
    _content = TextEditingController(
      text: item?['description']?.toString() ?? '',
    );
    _author = TextEditingController(text: item?['author']?.toString() ?? '');
    _publishDate = TextEditingController(
      text: item?['date']?.toString().split('T').first ?? '',
    );
    final tags = item?['tags'];
    _tags = TextEditingController(
      text: tags is List ? tags.join(', ') : tags?.toString() ?? '',
    );
    _imageUrl = TextEditingController(
      text: item?['imageUrl']?.toString() ?? '',
    );
    _type = _valid(item?['type']?.toString(), const [
      'general',
      'urgent',
      'event',
      'update',
    ], 'general');
    _priority = _valid(item?['priority']?.toString(), const [
      'low',
      'medium',
      'high',
    ], 'medium');
    _status = _valid(item?['status']?.toString(), const [
      'draft',
      'published',
      'archived',
    ], 'published');
    _audience = _valid(item?['audience']?.toString(), const [
      'all',
      'branches',
      'employees',
      'marketing',
      'sales',
    ], 'all');
    _pinned = item?['pinned'] == true;
  }

  String _valid(String? value, List<String> choices, String fallback) =>
      choices.contains(value) ? value! : fallback;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    _author.dispose();
    _publishDate.dispose();
    _tags.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  Widget _dropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) => DropdownButtonFormField<String>(
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: options
        .map((option) => DropdownMenuItem(value: option, child: Text(option)))
        .toList(),
    onChanged: onChanged,
  );

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.announcement != null;
    return SafeArea(
      top: false,
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.9,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit announcement' : 'New announcement',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    TextFormField(
                      controller: _title,
                      decoration: const InputDecoration(labelText: 'Title'),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Title is required'
                          : null,
                    ),
                    TextFormField(
                      controller: _content,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Announcement content',
                      ),
                    ),
                    if (!isEditing) ...[
                      _dropdown('Type', _type, const [
                        'general',
                        'urgent',
                        'event',
                        'update',
                      ], (value) => setState(() => _type = value ?? 'general')),
                      _dropdown(
                        'Priority',
                        _priority,
                        const ['low', 'medium', 'high'],
                        (value) =>
                            setState(() => _priority = value ?? 'medium'),
                      ),
                      _dropdown('Audience', _audience, const [
                        'all',
                        'branches',
                        'employees',
                        'marketing',
                        'sales',
                      ], (value) => setState(() => _audience = value ?? 'all')),
                      _dropdown(
                        'Status',
                        _status,
                        const ['draft', 'published', 'archived'],
                        (value) =>
                            setState(() => _status = value ?? 'published'),
                      ),
                      TextFormField(
                        controller: _publishDate,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Publish date',
                          suffixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (date != null) {
                            _publishDate.text =
                                '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                          }
                        },
                      ),
                      TextFormField(
                        controller: _author,
                        decoration: const InputDecoration(labelText: 'Author'),
                      ),
                      TextFormField(
                        controller: _tags,
                        decoration: const InputDecoration(
                          labelText: 'Tags (comma separated)',
                        ),
                      ),
                      TextFormField(
                        controller: _imageUrl,
                        decoration: const InputDecoration(
                          labelText: 'Image URL (optional)',
                        ),
                      ),
                    ] else
                      _dropdown(
                        'Status',
                        _status,
                        const ['draft', 'published', 'archived'],
                        (value) =>
                            setState(() => _status = value ?? 'published'),
                      ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Pin announcement'),
                      value: _pinned,
                      onChanged: (value) => setState(() => _pinned = value),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        if (!_formKey.currentState!.validate()) return;
                        final payload = <String, dynamic>{
                          'title': _title.text.trim(),
                          'content': _content.text.trim(),
                          'pinned': _pinned,
                          'status': _status,
                          if (!isEditing) ...{
                            'type': _type,
                            'priority': _priority,
                            'audience': _audience,
                            if (_publishDate.text.trim().isNotEmpty)
                              'publishDate': _publishDate.text.trim(),
                            if (_author.text.trim().isNotEmpty)
                              'author': _author.text.trim(),
                            if (_tags.text.trim().isNotEmpty)
                              'tags': _tags.text
                                  .split(',')
                                  .map((tag) => tag.trim())
                                  .where((tag) => tag.isNotEmpty)
                                  .toList(),
                            if (_imageUrl.text.trim().isNotEmpty)
                              'imageUrl': _imageUrl.text.trim(),
                          },
                        };
                        Navigator.pop(context, payload);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D9488),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        isEditing ? 'Save changes' : 'Create announcement',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
