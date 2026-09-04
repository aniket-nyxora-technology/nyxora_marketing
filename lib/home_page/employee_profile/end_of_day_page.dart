import 'package:flutter/material.dart';

class EndOfDayPage extends StatefulWidget {
  const EndOfDayPage({super.key});

  @override
  State<EndOfDayPage> createState() => _EndOfDayPageState();
}

class _EndOfDayPageState extends State<EndOfDayPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _eodController = TextEditingController(text: '1. ');
  bool isEodSubmitted = false;
  String _selectedFilter = 'Last 7 Days';

  final List<Map<String, dynamic>> _taskHistory = [
    {
      'date': 'Sep 03, 2026',
      'daysAgo': 1,
      'tasks': [
        {'title': 'Create SEO keyword map', 'done': true},
        {'title': 'Coordinate with design team', 'done': false},
      ],
      'eod': '1. Completed SEO map.\n2. Design coordination delayed to tomorrow.',
    },
    {
      'date': 'Aug 28, 2026',
      'daysAgo': 7,
      'tasks': [
        {'title': 'Analyze Q3 conversion rates', 'done': true},
      ],
      'eod': '1. Analyzed Q3 metrics successfully.',
    },
    {
      'date': 'Aug 20, 2026',
      'daysAgo': 15,
      'tasks': [
        {'title': 'Client onboarding portal review', 'done': true},
      ],
      'eod': '1. Portal review finished.',
    },
    {
      'date': 'Aug 05, 2026',
      'daysAgo': 30,
      'tasks': [
        {'title': 'Monthly strategic roadmap sync', 'done': true},
      ],
      'eod': '1. Roadmap shared with leadership.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _eodController.dispose();
    super.dispose();
  }

  void _handleTextChange(String value) {
    if (value.isEmpty) {
      _eodController.text = '1. ';
      _eodController.selection = TextSelection.fromPosition(TextPosition(offset: _eodController.text.length));
      return;
    }

    List<String> lines = value.split('\n');
    List<String> formattedLines = [];
    int counter = 1;

    for (int i = 0; i < lines.length; i++) {
      String line = lines[i];
      String cleanLine = line.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim();

      if (i == lines.length - 1 && line.isEmpty && lines.length > 1) {
        formattedLines.add('$counter. ');
      } else if (cleanLine.isNotEmpty || lines.length == 1) {
        formattedLines.add('$counter. $cleanLine');
        counter++;
      } else {
        formattedLines.add('');
      }
    }

    String newText = formattedLines.join('\n');
    if (newText != value) {
      _eodController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.fromPosition(TextPosition(offset: newText.length)),
      );
    }
  }

  void _submitEod() {
    List<String> lines = _eodController.text.split('\n');
    List<String> validLines = lines.where((line) => line.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim().isNotEmpty).toList();

    if (validLines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid task updates before submitting!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _eodController.text = validLines.join('\n');
      isEodSubmitted = true;
      _taskHistory.insert(0, {
        'date': 'Today (Sep 04, 2026)',
        'daysAgo': 0,
        'tasks': validLines.map((line) => {'title': line.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim(), 'done': false}).toList(),
        'eod': _eodController.text.trim(),
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('End of Day (EOD) update submitted successfully to Manager!'), backgroundColor: Color(0xFF10B981)),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredHistory = _taskHistory.where((item) {
      int days = item['daysAgo'] ?? 0;
      if (_selectedFilter == 'Last 7 Days') return days <= 7;
      if (_selectedFilter == 'Last 15 Days') return days <= 15;
      if (_selectedFilter == 'Last 30 Days') return days <= 30;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        title: const Text('End of Day (EOD) & History', style: TextStyle(color: Colors.white, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF2DD4BF),
          labelColor: Colors.white,
          unselectedLabelColor: const Color(0xFF94A3B8),
          tabs: const [
            Tab(text: 'Submit EOD'),
            Tab(text: 'Task History & Monitor'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.nightlight_round, color: Color(0xFF06B6D4), size: 20),
                      SizedBox(width: 8),
                      Text('End of Day Update', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text('Review completed work and pending left-over tasks.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _eodController,
                    maxLines: 6,
                    enabled: !isEodSubmitted,
                    onChanged: _handleTextChange,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isEodSubmitted ? Colors.grey : const Color(0xFF10B981),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: isEodSubmitted ? null : _submitEod,
                      child: Text(isEodSubmitted ? 'EOD Submitted' : 'Submit EOD to Manager', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Task History Log',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedFilter,
                        underline: const SizedBox(),
                        icon: const Icon(Icons.filter_list_rounded, size: 16, color: Color(0xFF0F3966)),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F3966)),
                        items: ['Last 7 Days', 'Last 15 Days', 'Last 30 Days']
                            .map((range) => DropdownMenuItem(value: range, child: Text(range)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedFilter = val);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredHistory.length,
                  itemBuilder: (context, index) {
                    final item = filteredHistory[index];
                    List tasks = item['tasks'] ?? [];
                    int completedCount = tasks.where((t) => t['done'] == true).length;
                    double progress = tasks.isNotEmpty ? completedCount / tasks.length : 0.0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(item['date']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F3966))),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: progress == 1.0 ? const Color(0xFFECFDF5) : const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '$completedCount/${tasks.length} Completed',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: progress == 1.0 ? const Color(0xFF10B981) : const Color(0xFFD97706),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: const Color(0xFFF1F5F9),
                            color: const Color(0xFF10B981),
                            minHeight: 5,
                          ),
                          const Divider(height: 20),
                          const Text('Tasks Monitoring:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                          const SizedBox(height: 4),

                          ...List.generate(tasks.length, (tIndex) {
                            final task = tasks[tIndex];
                            return Material(
                              color: Colors.transparent,
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                title: Text(
                                  task['title'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    decoration: task['done'] ? TextDecoration.lineThrough : null,
                                    color: task['done'] ? const Color(0xFF94A3B8) : const Color(0xFF0F172A),
                                  ),
                                ),
                                value: task['done'],
                                activeColor: const Color(0xFF10B981),
                                controlAffinity: ListTileControlAffinity.leading,
                                onChanged: (bool? val) {
                                  setState(() {
                                    tasks[tIndex]['done'] = val ?? false;
                                  });
                                },
                              ),
                            );
                          }),

                          const SizedBox(height: 4),
                          const Text('EOD Report:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                          const SizedBox(height: 2),
                          Text(item['eod']!, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}