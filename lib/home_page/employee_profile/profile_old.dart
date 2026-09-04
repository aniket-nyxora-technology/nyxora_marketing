import 'dart:io';

import 'package:flutter/material.dart';

import 'package:path_provider/path_provider.dart';

import 'package:permission_handler/permission_handler.dart';



class ProfilePage extends StatelessWidget {

  const ProfilePage({super.key});



  @override

  Widget build(BuildContext context) {

    const navBarBgColor = Color(0xFF0F3966);

    const activeTealColor = Color(0xFF2DD4BF);



    return Scaffold(

      backgroundColor: const Color(0xFFF8FAFC),

      appBar: AppBar(

        backgroundColor: navBarBgColor,

        elevation: 1,

        leading: IconButton(

          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),

          onPressed: () => Navigator.pop(context),

        ),

        title: const Text(

          'Employee Profile',

          style: TextStyle(

            color: Colors.white,

            fontSize: 18,

            fontWeight: FontWeight.bold,

          ),

        ),

        centerTitle: true,

      ),

      body: SingleChildScrollView(

        physics: const BouncingScrollPhysics(),

        padding: const EdgeInsets.all(16.0),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // --- 1. Employee Header Card ---

            Container(

              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(

                gradient: const LinearGradient(

                  colors: [Color(0xFF0F3966), Color(0xFF1E4B7A)],

                  begin: Alignment.topLeft,

                  end: Alignment.bottomRight,

                ),

                borderRadius: BorderRadius.circular(16),

                boxShadow: [

                  BoxShadow(

                    color: const Color(0xFF0F3966).withValues(alpha: 0.2),

                    blurRadius: 12,

                    offset: const Offset(0, 4),

                  ),

                ],

              ),

              child: Row(

                children: [

                  Stack(

                    alignment: Alignment.bottomRight,

                    children: [

                      Container(

                        padding: const EdgeInsets.all(2),

                        decoration: BoxDecoration(

                          shape: BoxShape.circle,

                          border: Border.all(color: activeTealColor, width: 2),

                        ),

                        child: const CircleAvatar(

                          radius: 32,

                          backgroundImage: NetworkImage(

                            'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',

                          ),

                        ),

                      ),

                      Container(

                        width: 14,

                        height: 14,

                        decoration: BoxDecoration(

                          color: const Color(0xFF10B981),

                          shape: BoxShape.circle,

                          border: Border.all(color: Colors.white, width: 2),

                        ),

                      ),

                    ],

                  ),

                  const SizedBox(width: 14),

                  Expanded(

                    child: Column(

                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [

                        Container(

                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),

                          decoration: BoxDecoration(

                            color: Colors.white.withValues(alpha: 0.12),

                            borderRadius: BorderRadius.circular(8),

                          ),

                          child: const Text(

                            'Aniket Raj',

                            style: TextStyle(

                              fontSize: 16,

                              fontWeight: FontWeight.bold,

                              color: Colors.white,

                            ),

                          ),

                        ),

                        const SizedBox(height: 6),

                        const Text(

                          'Marketing Lead • Emp ID: DOC-2041',

                          style: TextStyle(fontSize: 11, color: Color(0xFFBDD2ED)),

                        ),

                        const SizedBox(height: 6),

                        Container(

                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),

                          decoration: BoxDecoration(

                            color: activeTealColor.withValues(alpha: 0.15),

                            borderRadius: BorderRadius.circular(8),

                            border: Border.all(color: activeTealColor.withValues(alpha: 0.3)),

                          ),

                          child: Row(

                            mainAxisSize: MainAxisSize.min,

                            children: const [

                              Icon(Icons.email_outlined, size: 13, color: activeTealColor),

                              SizedBox(width: 5),

                              Text(

                                'aniket.raj@nyxora.com',

                                style: TextStyle(

                                  fontSize: 11,

                                  color: activeTealColor,

                                  fontWeight: FontWeight.w600,

                                ),

                              ),

                            ],

                          ),

                        ),

                      ],

                    ),

                  ),

                ],

              ),

            ),

            const SizedBox(height: 24),



            // --- 2. Navigation Cards ---

            _buildNavigationCard(

              context,

              title: 'Tasks & Assignments',

              subtitle: 'View completed, pending & active tasks',

              icon: Icons.task_alt_rounded,

              iconColor: const Color(0xFF10B981),

              destinationPage: const TasksDetailPage(),

            ),

            const SizedBox(height: 12),



            _buildNavigationCard(

              context,

              title: 'SOD & EOD Updates',

              subtitle: 'Start/End of Day reporting sent directly to Manager',

              icon: Icons.wb_sunny_rounded,

              iconColor: const Color(0xFFEAB308),

              destinationPage: const SodEodDetailPage(),

            ),

            const SizedBox(height: 12),



            _buildNavigationCard(

              context,

              title: 'Attendance & Leave Summary',

              subtitle: 'Dynamic calendar, Leave apply policy',

              icon: Icons.calendar_month_rounded,

              iconColor: const Color(0xFF3B82F6),

              destinationPage: const AttendanceDetailPage(),

            ),

            const SizedBox(height: 12),



            _buildNavigationCard(

              context,

              title: 'Employee Documents',

              subtitle: 'Contracts, salary slips & tax declarations',

              icon: Icons.folder_shared_rounded,

              iconColor: const Color(0xFFF97316),

              destinationPage: const DocumentsDetailPage(),

            ),

            const SizedBox(height: 12),



            _buildNavigationCard(

              context,

              title: 'News & Announcements',

              subtitle: 'Office updates, circulars & company news',

              icon: Icons.campaign_rounded,

              iconColor: const Color(0xFF8B5CF6),

              destinationPage: const NewsAnnouncementsDetailPage(),

            ),

            const SizedBox(height: 12),



            _buildNavigationCard(

              context,

              title: 'Contact & Support',

              subtitle: 'HR helpline, support email & office info',

              icon: Icons.support_agent_rounded,

              iconColor: const Color(0xFF06B6D4),

              destinationPage: const ContactSupportDetailPage(),

            ),

            const SizedBox(height: 24),

          ],

        ),

      ),

    );

  }



  Widget _buildNavigationCard(

      BuildContext context, {

        required String title,

        required String subtitle,

        required IconData icon,

        required Color iconColor,

        required Widget destinationPage,

      }) {

    return Container(

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: const Color(0xFFE2E8F0)),

        boxShadow: [

          BoxShadow(

            color: Colors.black.withValues(alpha: 0.02),

            blurRadius: 8,

            offset: const Offset(0, 2),

          ),

        ],

      ),

      child: Material(

        color: Colors.transparent,

        child: InkWell(

          borderRadius: BorderRadius.circular(16),

          onTap: () {

            Navigator.push(

              context,

              MaterialPageRoute(builder: (context) => destinationPage),

            );

          },

          child: Padding(

            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

            child: Row(

              children: [

                Container(

                  padding: const EdgeInsets.all(10),

                  decoration: BoxDecoration(

                    color: iconColor.withValues(alpha: 0.1),

                    borderRadius: BorderRadius.circular(12),

                  ),

                  child: Icon(icon, color: iconColor, size: 22),

                ),

                const SizedBox(width: 14),

                Expanded(

                  child: Column(

                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      Text(

                        title,

                        style: const TextStyle(

                          fontSize: 15,

                          fontWeight: FontWeight.bold,

                          color: Color(0xFF0F172A),

                        ),

                      ),

                      const SizedBox(height: 2),

                      Text(

                        subtitle,

                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),

                      ),

                    ],

                  ),

                ),

                const Icon(

                  Icons.arrow_forward_ios_rounded,

                  color: Color(0xFF94A3B8),

                  size: 16,

                ),

              ],

            ),

          ),

        ),

      ),

    );

  }

}



// ==========================================

// 1. TASKS & ASSIGNMENTS DETAIL PAGE

// ==========================================

class TasksDetailPage extends StatelessWidget {

  const TasksDetailPage({super.key});



  @override

  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFF8FAFC),

      appBar: AppBar(

        backgroundColor: const Color(0xFF0F3966),

        title: const Text('Tasks & Assignments', style: TextStyle(color: Colors.white, fontSize: 16)),

        leading: IconButton(

          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),

          onPressed: () => Navigator.pop(context),

        ),

      ),

      body: ListView(

        padding: const EdgeInsets.all(16),

        children: [

          Row(

            children: [

              Expanded(child: _taskCountCard('Completed', '24', Icons.check_circle_outline_rounded, const Color(0xFF10B981))),

              const SizedBox(width: 12),

              Expanded(child: _taskCountCard('Pending', '6', Icons.pending_actions_rounded, const Color(0xFFF97316))),

            ],

          ),

          const SizedBox(height: 16),

          _taskItemRow('Finalize Q4 Lead Gen Campaign Strategy', 'Completed', const Color(0xFF10B981)),

          const SizedBox(height: 8),

          _taskItemRow('Review Google Ads ROAS attribution', 'Pending review', const Color(0xFFF97316)),

          const SizedBox(height: 8),

          _taskItemRow('Update landing page dynamic CTA tracking', 'In progress', const Color(0xFF3B82F6)),

        ],

      ),

    );

  }



  Widget _taskCountCard(String title, String count, IconData icon, Color color) {

    return Container(

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(12),

        border: Border.all(color: const Color(0xFFE2E8F0)),

      ),

      child: Row(

        children: [

          Container(

            padding: const EdgeInsets.all(8),

            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),

            child: Icon(icon, color: color, size: 20),

          ),

          const SizedBox(width: 10),

          Expanded(

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Text(count, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),

                Text(title, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),

              ],

            ),

          ),

        ],

      ),

    );

  }



  Widget _taskItemRow(String title, String status, Color statusColor) {

    return Container(

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(12),

        border: Border.all(color: const Color(0xFFE2E8F0)),

      ),

      child: Row(

        children: [

          Icon(Icons.radio_button_checked, size: 16, color: statusColor),

          const SizedBox(width: 12),

          Expanded(child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF334155)))),

          Container(

            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),

            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),

            child: Text(status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor)),

          ),

        ],

      ),

    );

  }

}



// ==========================================

// 2. SOD & EOD UPDATES & TASK HISTORY PAGE

// ==========================================

class SodEodDetailPage extends StatefulWidget {

  const SodEodDetailPage({super.key});



  @override

  State<SodEodDetailPage> createState() => _SodEodDetailPageState();

}



class _SodEodDetailPageState extends State<SodEodDetailPage> {

  final TextEditingController _sodController = TextEditingController(text: '1. ');

  final TextEditingController _eodController = TextEditingController(text: '1. ');



  bool isSodSubmitted = false;

  bool isEodSubmitted = false;



  // Filter for Task History (Default: Last 7 Days)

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



  void _handleTextChange(String value, TextEditingController controller) {

    if (value.isEmpty) {

      controller.text = '1. ';

      controller.selection = TextSelection.fromPosition(TextPosition(offset: controller.text.length));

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

      controller.value = TextEditingValue(

        text: newText,

        selection: TextSelection.fromPosition(TextPosition(offset: newText.length)),

      );

    }

  }



  String _cleanInputText(String text) {

    List<String> lines = text.split('\n');

    List<String> validLines = [];

    for (var line in lines) {

      String content = line.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim();

      if (content.isNotEmpty) {

        validLines.add(line);

      }

    }

    return validLines.join('\n');

  }



  void _submitSod() {

    String cleanedText = _cleanInputText(_sodController.text);

    if (cleanedText.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(content: Text('Please enter at least one valid task before submitting!'), backgroundColor: Colors.red),

      );

      return;

    }

    setState(() {

      _sodController.text = cleanedText;

      isSodSubmitted = true;

    });

    ScaffoldMessenger.of(context).showSnackBar(

      const SnackBar(content: Text('SOD plan sent successfully to your Manager!'), backgroundColor: Color(0xFF10B981)),

    );

  }



  void _submitEod() {

    String cleanedText = _cleanInputText(_eodController.text);

    if (cleanedText.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(content: Text('Please enter valid task updates before submitting!'), backgroundColor: Colors.red),

      );

      return;

    }

    setState(() {

      _eodController.text = cleanedText;

      isEodSubmitted = true;

      _taskHistory.insert(0, {

        'date': 'Today (Sep 04, 2026)',

        'daysAgo': 0,

        'tasks': _sodController.text

            .split('\n')

            .where((line) => line.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim().isNotEmpty)

            .map((line) => {'title': line.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim(), 'done': false})

            .toList(),

        'eod': _eodController.text.trim(),

      });

    });

    ScaffoldMessenger.of(context).showSnackBar(

      const SnackBar(content: Text('EOD update sent successfully to your Manager!'), backgroundColor: Color(0xFF10B981)),

    );

  }



  @override

  Widget build(BuildContext context) {

    // Filter history based on selected range

    List<Map<String, dynamic>> filteredHistory = _taskHistory.where((item) {

      int days = item['daysAgo'] ?? 0;

      if (_selectedFilter == 'Last 7 Days') return days <= 7;

      if (_selectedFilter == 'Last 15 Days') return days <= 15;

      if (_selectedFilter == 'Last 30 Days') return days <= 30;

      return true;

    }).toList();



    return DefaultTabController(

      length: 2,

      child: Scaffold(

        backgroundColor: const Color(0xFFF8FAFC),

        appBar: AppBar(

          backgroundColor: const Color(0xFF0F3966),

          title: const Text('SOD & EOD Reporting', style: TextStyle(color: Colors.white, fontSize: 16)),

          leading: IconButton(

            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),

            onPressed: () => Navigator.pop(context),

          ),

          bottom: const TabBar(

            indicatorColor: Color(0xFF2DD4BF),

            labelColor: Colors.white,

            unselectedLabelColor: Color(0xFF94A3B8),

            tabs: [

              Tab(text: 'Today\'s Update'),

              Tab(text: 'Task History & Monitor'),

            ],

          ),

        ),

        body: TabBarView(

          children: [

            // Tab 1: Today's SOD & EOD Submission

            SingleChildScrollView(

              padding: const EdgeInsets.all(16),

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Container(

                    padding: const EdgeInsets.all(10),

                    decoration: BoxDecoration(

                      color: const Color(0xFFEFF6FF),

                      borderRadius: BorderRadius.circular(8),

                      border: Border.all(color: const Color(0xFF93C5FD)),

                    ),

                    child: const Row(

                      children: [

                        Icon(Icons.info_outline, color: Color(0xFF1D4ED8), size: 18),

                        SizedBox(width: 8),

                        Expanded(

                          child: Text(

                            'Note: Your SOD & EOD reports are submitted directly to your Reporting Manager only.',

                            style: TextStyle(fontSize: 11, color: Color(0xFF1E40AF), fontWeight: FontWeight.w500),

                          ),

                        ),

                      ],

                    ),

                  ),

                  const SizedBox(height: 16),



                  // SOD Section

                  Container(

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

                            Icon(Icons.wb_sunny_rounded, color: Color(0xFFEAB308), size: 20),

                            SizedBox(width: 8),

                            Text('Start of Day (SOD) Plan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),

                          ],

                        ),

                        const SizedBox(height: 6),

                        const Text('Press Enter to automatically generate next serial numbers.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),

                        const SizedBox(height: 12),

                        TextField(

                          controller: _sodController,

                          maxLines: 4,

                          enabled: !isSodSubmitted,

                          onChanged: (val) => _handleTextChange(val, _sodController),

                          decoration: const InputDecoration(

                            border: OutlineInputBorder(),

                            isDense: true,

                          ),

                        ),

                        const SizedBox(height: 12),

                        SizedBox(

                          width: double.infinity,

                          height: 40,

                          child: ElevatedButton(

                            style: ElevatedButton.styleFrom(

                              backgroundColor: isSodSubmitted ? Colors.grey : const Color(0xFF0F3966),

                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),

                            ),

                            onPressed: isSodSubmitted ? null : _submitSod,

                            child: Text(isSodSubmitted ? 'SOD Submitted' : 'Submit SOD to Manager', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),

                          ),

                        ),

                      ],

                    ),

                  ),

                  const SizedBox(height: 20),



                  // EOD Section

                  Container(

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

                            Icon(Icons.nightlight_round, color: Color(0xFF8B5CF6), size: 20),

                            SizedBox(width: 8),

                            Text('End of Day (EOD) Update', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),

                          ],

                        ),

                        const SizedBox(height: 6),

                        const Text('Review completed work and pending left-over tasks.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),

                        const SizedBox(height: 12),

                        TextField(

                          controller: _eodController,

                          maxLines: 4,

                          enabled: !isEodSubmitted,

                          onChanged: (val) => _handleTextChange(val, _eodController),

                          decoration: const InputDecoration(

                            border: OutlineInputBorder(),

                            isDense: true,

                          ),

                        ),

                        const SizedBox(height: 12),

                        SizedBox(

                          width: double.infinity,

                          height: 40,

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

                ],

              ),

            ),



            // Tab 2: Task History & Monitor with Filter Bar

            Column(

              children: [

                // Filter Dropdown Header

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



                // Filtered History List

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

      ),

    );

  }

}



// ==========================================

// 3. ATTENDANCE & LEAVE SUMMARY DETAIL PAGE

// ==========================================

class AttendanceDetailPage extends StatefulWidget {

  const AttendanceDetailPage({super.key});



  @override

  State<AttendanceDetailPage> createState() => _AttendanceDetailPageState();

}



class _AttendanceDetailPageState extends State<AttendanceDetailPage> {

  int _selectedMonthIndex = 8;

  int _selectedYear = 2026;



  final List<String> _months = [

    'January', 'February', 'March', 'April', 'May', 'June',

    'July', 'August', 'September', 'October', 'November', 'December'

  ];



  final List<int> _years = [2024, 2025, 2026, 2027];



  int clBalance = 3;

  int plBalance = 10;



  final Map<DateTime, String> _appliedLeaves = {};



  void _showApplyLeaveBottomSheet(BuildContext context) {

    String selectedLeaveType = 'Casual Leave (CL)';

    final TextEditingController reasonController = TextEditingController();

    DateTime? singleDate;

    DateTime? fromDate;

    DateTime? toDate;



    showModalBottomSheet(

      context: context,

      isScrollControlled: true,

      shape: const RoundedRectangleBorder(

        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),

      ),

      builder: (context) {

        return Padding(

          padding: EdgeInsets.only(

            bottom: MediaQuery.of(context).viewInsets.bottom,

            left: 20,

            right: 20,

            top: 20,

          ),

          child: StatefulBuilder(

            builder: (context, setModalState) {

              bool isPaidLeave = selectedLeaveType == 'Paid Leave (PL)';



              return Column(

                mainAxisSize: MainAxisSize.min,

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  const Text(

                    'Apply for Leave',

                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),

                  ),

                  const SizedBox(height: 12),



                  Container(

                    padding: const EdgeInsets.all(10),

                    decoration: BoxDecoration(

                      color: const Color(0xFFFEF3C7),

                      borderRadius: BorderRadius.circular(8),

                      border: Border.all(color: const Color(0xFFF59E0B)),

                    ),

                    child: const Row(

                      children: [

                        Icon(Icons.info_outline, color: Color(0xFFD97706), size: 18),

                        SizedBox(width: 8),

                        Expanded(

                          child: Text(

                            'Policy: Monthly allocation of 1 CL & 1 PL with carry-forward enabled. CL is strictly for 1-day emergencies before midnight. PL requires 14-15 days advance range.',

                            style: TextStyle(fontSize: 11, color: Color(0xFF92400E)),

                          ),

                        ),

                      ],

                    ),

                  ),

                  const SizedBox(height: 16),



                  const Text('Select Leave Type', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),

                  const SizedBox(height: 6),

                  Container(

                    padding: const EdgeInsets.symmetric(horizontal: 12),

                    decoration: BoxDecoration(

                      border: Border.all(color: const Color(0xFFCBD5E1)),

                      borderRadius: BorderRadius.circular(8),

                    ),

                    child: DropdownButton<String>(

                      value: selectedLeaveType,

                      isExpanded: true,

                      underline: const SizedBox(),

                      items: ['Casual Leave (CL)', 'Paid Leave (PL)']

                          .map((type) => DropdownMenuItem(value: type, child: Text(type, style: const TextStyle(fontSize: 13))))

                          .toList(),

                      onChanged: (val) {

                        if (val != null) {

                          setModalState(() {

                            selectedLeaveType = val;

                            singleDate = null;

                            fromDate = null;

                            toDate = null;

                          });

                        }

                      },

                    ),

                  ),

                  const SizedBox(height: 16),



                  if (!isPaidLeave) ...[

                    const Text('Select Date (1-Day Emergency CL before midnight)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),

                    const SizedBox(height: 4),

                    SizedBox(

                      width: double.infinity,

                      child: OutlinedButton.icon(

                        onPressed: () async {

                          DateTime? picked = await showDatePicker(

                            context: context,

                            initialDate: DateTime.now(),

                            firstDate: DateTime.now().subtract(const Duration(days: 1)),

                            lastDate: DateTime.now().add(const Duration(days: 30)),

                          );

                          if (picked != null) {

                            setModalState(() => singleDate = picked);

                          }

                        },

                        icon: const Icon(Icons.calendar_today, size: 14),

                        label: Text(

                          singleDate == null ? 'Select Date' : '${singleDate!.day}/${singleDate!.month}/${singleDate!.year}',

                          style: const TextStyle(fontSize: 12),

                        ),

                      ),

                    ),

                  ] else ...[

                    Row(

                      children: [

                        Expanded(

                          child: Column(

                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [

                              const Text('From Date (PL)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),

                              const SizedBox(height: 4),

                              OutlinedButton.icon(

                                onPressed: () async {

                                  DateTime? picked = await showDatePicker(

                                    context: context,

                                    initialDate: DateTime.now().add(const Duration(days: 14)),

                                    firstDate: DateTime.now(),

                                    lastDate: DateTime(2027),

                                  );

                                  if (picked != null) {

                                    setModalState(() => fromDate = picked);

                                  }

                                },

                                icon: const Icon(Icons.calendar_today, size: 14),

                                label: Text(

                                  fromDate == null ? 'Start Date' : '${fromDate!.day}/${fromDate!.month}/${fromDate!.year}',

                                  style: const TextStyle(fontSize: 12),

                                ),

                              ),

                            ],

                          ),

                        ),

                        const SizedBox(width: 12),

                        Expanded(

                          child: Column(

                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [

                              const Text('To Date (PL)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),

                              const SizedBox(height: 4),

                              OutlinedButton.icon(

                                onPressed: () async {

                                  DateTime? picked = await showDatePicker(

                                    context: context,

                                    initialDate: fromDate ?? DateTime.now().add(const Duration(days: 15)),

                                    firstDate: fromDate ?? DateTime.now(),

                                    lastDate: DateTime(2027),

                                  );

                                  if (picked != null) {

                                    setModalState(() => toDate = picked);

                                  }

                                },

                                icon: const Icon(Icons.calendar_today, size: 14),

                                label: Text(

                                  toDate == null ? 'End Date' : '${toDate!.day}/${toDate!.month}/${toDate!.year}',

                                  style: const TextStyle(fontSize: 12),

                                ),

                              ),

                            ],

                          ),

                        ),

                      ],

                    ),

                  ],

                  const SizedBox(height: 16),



                  const Text('Reason / Description', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),

                  const SizedBox(height: 6),

                  TextField(

                    controller: reasonController,

                    maxLines: 2,

                    decoration: const InputDecoration(

                      hintText: 'Enter reason for leave...',

                      border: OutlineInputBorder(),

                      isDense: true,

                    ),

                  ),

                  const SizedBox(height: 20),



                  SizedBox(

                    width: double.infinity,

                    height: 45,

                    child: ElevatedButton(

                      style: ElevatedButton.styleFrom(

                        backgroundColor: const Color(0xFF0F3966),

                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),

                      ),

                      onPressed: () {

                        if (!isPaidLeave && singleDate == null) {

                          ScaffoldMessenger.of(context).showSnackBar(

                            const SnackBar(content: Text('Please select the leave date!'), backgroundColor: Colors.red),

                          );

                          return;

                        }

                        if (isPaidLeave && (fromDate == null || toDate == null)) {

                          ScaffoldMessenger.of(context).showSnackBar(

                            const SnackBar(content: Text('Please select both From and To dates for PL!'), backgroundColor: Colors.red),

                          );

                          return;

                        }



                        setState(() {

                          if (selectedLeaveType.contains('Casual')) {

                            if (clBalance > 0) {

                              clBalance -= 1;

                              DateTime d = DateTime(singleDate!.year, singleDate!.month, singleDate!.day);

                              _appliedLeaves[d] = 'CL';

                            } else {

                              ScaffoldMessenger.of(context).showSnackBar(

                                const SnackBar(content: Text('Insufficient CL balance!'), backgroundColor: Colors.red),

                              );

                              return;

                            }

                          } else if (selectedLeaveType.contains('Paid')) {

                            int diffDays = toDate!.difference(fromDate!).inDays + 1;

                            if (diffDays < 1) diffDays = 1;

                            if (plBalance >= diffDays) {

                              plBalance -= diffDays;

                              for (int i = 0; i < diffDays; i++) {

                                DateTime d = fromDate!.add(Duration(days: i));

                                DateTime normalized = DateTime(d.year, d.month, d.day);

                                _appliedLeaves[normalized] = 'PL';

                              }

                            } else {

                              ScaffoldMessenger.of(context).showSnackBar(

                                const SnackBar(content: Text('Insufficient PL balance!'), backgroundColor: Colors.red),

                              );

                              return;

                            }

                          }

                        });



                        Navigator.pop(context);

                        ScaffoldMessenger.of(context).showSnackBar(

                          SnackBar(

                            content: Text('$selectedLeaveType marked on calendar & sent to Manager!'),

                            backgroundColor: const Color(0xFF10B981),

                          ),

                        );

                      },

                      child: const Text('Submit to Manager', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),

                    ),

                  ),

                  const SizedBox(height: 20),

                ],

              );

            },

          ),

        );

      },

    );

  }



  @override

  Widget build(BuildContext context) {

    int daysInMonth = DateUtils.getDaysInMonth(_selectedYear, _selectedMonthIndex + 1);

    DateTime firstDayOfMonth = DateTime(_selectedYear, _selectedMonthIndex + 1, 1);

    int startingWeekdayOffset = firstDayOfMonth.weekday - 1;



    return Scaffold(

      backgroundColor: const Color(0xFFF8FAFC),

      appBar: AppBar(

        backgroundColor: const Color(0xFF0F3966),

        title: const Text('Attendance & Leave Summary', style: TextStyle(color: Colors.white, fontSize: 16)),

        leading: IconButton(

          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),

          onPressed: () => Navigator.pop(context),

        ),

      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text(

              'Leave Balances (Carry-Forward)',

              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),

            ),

            const SizedBox(height: 10),

            Row(

              children: [

                Expanded(child: _leaveQuotaCard('Casual (CL)', '$clBalance Left', const Color(0xFF3B82F6))),

                const SizedBox(width: 8),

                Expanded(child: _leaveQuotaCard('Paid (PL)', '$plBalance Left', const Color(0xFF10B981))),

                const SizedBox(width: 8),

                Expanded(child: _leaveQuotaCard('Holidays', '2 Days', const Color(0xFFF97316))),

              ],

            ),

            const SizedBox(height: 20),

            SizedBox(

              width: double.infinity,

              height: 46,

              child: ElevatedButton.icon(

                style: ElevatedButton.styleFrom(

                  backgroundColor: const Color(0xFF0F3966),

                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

                ),

                icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 18),

                label: const Text('Apply for New Leave (CL / PL)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),

                onPressed: () => _showApplyLeaveBottomSheet(context),

              ),

            ),

            const SizedBox(height: 24),



            // --- Dynamic Month & Year Selector Header ---

            Row(

              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [

                const Text(

                  'Attendance Calendar',

                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),

                ),

                Row(

                  children: [

                    Container(

                      padding: const EdgeInsets.symmetric(horizontal: 8),

                      decoration: BoxDecoration(

                        color: Colors.white,

                        borderRadius: BorderRadius.circular(8),

                        border: Border.all(color: const Color(0xFFCBD5E1)),

                      ),

                      child: DropdownButton<int>(

                        value: _selectedMonthIndex,

                        underline: const SizedBox(),

                        icon: const Icon(Icons.arrow_drop_down, size: 18),

                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F3966)),

                        items: List.generate(12, (index) {

                          return DropdownMenuItem<int>(

                            value: index,

                            child: Text(_months[index]),

                          );

                        }),

                        onChanged: (int? newIndex) {

                          if (newIndex != null) {

                            setState(() => _selectedMonthIndex = newIndex);

                          }

                        },

                      ),

                    ),

                    const SizedBox(width: 8),

                    Container(

                      padding: const EdgeInsets.symmetric(horizontal: 8),

                      decoration: BoxDecoration(

                        color: Colors.white,

                        borderRadius: BorderRadius.circular(8),

                        border: Border.all(color: const Color(0xFFCBD5E1)),

                      ),

                      child: DropdownButton<int>(

                        value: _selectedYear,

                        underline: const SizedBox(),

                        icon: const Icon(Icons.arrow_drop_down, size: 18),

                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F3966)),

                        items: _years.map((int year) {

                          return DropdownMenuItem<int>(

                            value: year,

                            child: Text('$year'),

                          );

                        }).toList(),

                        onChanged: (int? newYear) {

                          if (newYear != null) {

                            setState(() => _selectedYear = newYear);

                          }

                        },

                      ),

                    ),

                  ],

                ),

              ],

            ),

            const SizedBox(height: 12),



            // --- Dynamic Calendar Grid Box ---

            Container(

              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(

                color: Colors.white,

                borderRadius: BorderRadius.circular(16),

                border: Border.all(color: const Color(0xFFE2E8F0)),

              ),

              child: Column(

                children: [

                  Row(

                    mainAxisAlignment: MainAxisAlignment.spaceAround,

                    children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']

                        .map((day) => Text(day, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8))))

                        .toList(),

                  ),

                  const SizedBox(height: 12),

                  const Divider(color: Color(0xFFF1F5F9)),

                  const SizedBox(height: 8),



                  GridView.builder(

                    shrinkWrap: true,

                    physics: const NeverScrollableScrollPhysics(),

                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(

                      crossAxisCount: 7,

                      mainAxisSpacing: 8,

                      crossAxisSpacing: 8,

                      childAspectRatio: 0.85,

                    ),

                    itemCount: daysInMonth + startingWeekdayOffset,

                    itemBuilder: (context, index) {

                      if (index < startingWeekdayOffset) {

                        return const SizedBox.shrink();

                      }



                      int day = index - startingWeekdayOffset + 1;

                      DateTime currentDate = DateTime(_selectedYear, _selectedMonthIndex + 1, day);



                      String? leaveType = _appliedLeaves[currentDate];



                      Color statusColor = const Color(0xFF10B981); // Present

                      String labelText = '$day';



                      if (leaveType != null) {

                        statusColor = const Color(0xFFF97316);

                        labelText = '$day\n$leaveType';

                      } else if (currentDate.weekday == DateTime.saturday || currentDate.weekday == DateTime.sunday) {

                        statusColor = const Color(0xFF94A3B8); // Weekend

                      }



                      return Container(

                        decoration: BoxDecoration(

                          color: statusColor.withValues(alpha: 0.15),

                          borderRadius: BorderRadius.circular(8),

                          border: Border.all(color: statusColor.withValues(alpha: 0.4)),

                        ),

                        alignment: Alignment.center,

                        child: Text(

                          labelText,

                          textAlign: TextAlign.center,

                          style: TextStyle(

                            fontSize: leaveType != null ? 10 : 12,

                            fontWeight: FontWeight.bold,

                            color: statusColor,

                          ),

                        ),

                      );

                    },

                  ),

                ],

              ),

            ),

            const SizedBox(height: 16),

            Row(

              mainAxisAlignment: MainAxisAlignment.spaceAround,

              children: [

                _legendItem('Present', const Color(0xFF10B981)),

                _legendItem('Leave (CL/PL)', const Color(0xFFF97316)),

                _legendItem('Weekend', const Color(0xFF94A3B8)),

              ],

            ),

          ],

        ),

      ),

    );

  }



  Widget _leaveQuotaCard(String title, String count, Color color) {

    return Container(

      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(12),

        border: Border.all(color: const Color(0xFFE2E8F0)),

      ),

      child: Column(

        children: [

          Text(count, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),

          const SizedBox(height: 4),

          Text(title, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)), maxLines: 1),

        ],

      ),

    );

  }



  Widget _legendItem(String label, Color color) {

    return Row(

      children: [

        Container(

          width: 10,

          height: 10,

          decoration: BoxDecoration(color: color, shape: BoxShape.circle),

        ),

        const SizedBox(width: 6),

        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),

      ],

    );

  }

}



// ==========================================

// 4. EMPLOYEE DOCUMENTS DETAIL PAGE

// ==========================================

class DocumentsDetailPage extends StatelessWidget {

  const DocumentsDetailPage({super.key});



  Future<void> _downloadDocument(BuildContext context, String filename) async {

    try {

      Directory? directory;



      if (Platform.isAndroid) {

        var status = await Permission.manageExternalStorage.status;

        if (!status.isGranted) {

          status = await Permission.manageExternalStorage.request();

        }



        if (!status.isGranted) {

          directory = await getApplicationDocumentsDirectory();

        } else {

          directory = Directory('/storage/emulated/0/Download');

          if (!await directory.exists()) {

            directory = await getExternalStorageDirectory();

          }

        }

      } else {

        directory = await getApplicationDocumentsDirectory();

      }



      if (directory == null) {

        directory = await getApplicationDocumentsDirectory();

      }



      String filePath = '${directory.path}/$filename';

      File file = File(filePath);



      await file.writeAsBytes([

        0x25, 0x50, 0x44, 0x46, 0x2d, 0x31, 0x2e, 0x35,

        0x0a, 0x25, 0xc4, 0xe5, 0xf2, 0xe5, 0xa7, 0xf3

      ]);



      if (context.mounted) {

        ScaffoldMessenger.of(context).showSnackBar(

          SnackBar(

            content: Text('Successfully downloaded "$filename"!\nSaved to: $filePath'),

            backgroundColor: const Color(0xFF10B981),

            duration: const Duration(seconds: 4),

          ),

        );

      }

    } catch (e) {

      if (context.mounted) {

        ScaffoldMessenger.of(context).showSnackBar(

          SnackBar(

            content: Text('Download failed: ${e.toString()}'),

            backgroundColor: Colors.red,

          ),

        );

      }

    }

  }



  void _openDocumentPreview(BuildContext context, String filename, String subtitle) {

    bool isSalarySlip = filename.contains('Salary_Slips');

    bool isContract = filename.contains('Employment_Contract');



    showModalBottomSheet(

      context: context,

      isScrollControlled: true,

      backgroundColor: Colors.white,

      shape: const RoundedRectangleBorder(

        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),

      ),

      builder: (context) {

        return DraggableScrollableSheet(

          initialChildSize: 0.85,

          minChildSize: 0.5,

          maxChildSize: 0.95,

          expand: false,

          builder: (context, scrollController) {

            return SingleChildScrollView(

              controller: scrollController,

              padding: const EdgeInsets.all(24.0),

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Row(

                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

                    children: [

                      Expanded(

                        child: Text(

                          filename,

                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),

                          overflow: TextOverflow.ellipsis,

                        ),

                      ),

                      IconButton(

                        icon: const Icon(Icons.close),

                        onPressed: () => Navigator.pop(context),

                      ),

                    ],

                  ),

                  Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),

                  const Divider(height: 24),

                  const SizedBox(height: 8),



                  if (isSalarySlip) ...[

                    Container(

                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(

                        color: const Color(0xFFF8FAFC),

                        borderRadius: BorderRadius.circular(12),

                        border: Border.all(color: const Color(0xFFE2E8F0)),

                      ),

                      child: Column(

                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [

                          const Center(

                            child: Text(

                              'NYXORA TECHNOLOGY PVT. LTD.',

                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F3966)),

                            ),

                          ),

                          const Center(child: Text('Salary Slip - August 2026', style: TextStyle(fontSize: 11, color: Color(0xFF64748B)))),

                          const Divider(height: 20),

                          const Text('Employee Name: Aniket Raj', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),

                          const Text('Designation: Marketing Lead (Emp ID: DOC-2041)', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),

                          const SizedBox(height: 16),

                          const Text('Earnings & Allowances', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF10B981))),

                          const SizedBox(height: 6),

                          _salaryRow('Basic Salary', '₹ 65,000'),

                          _salaryRow('House Rent Allowance (HRA)', '₹ 25,000'),

                          _salaryRow('Performance Incentive', '₹ 12,500'),

                          _salaryRow('Special Allowance', '₹ 7,500'),

                          const Divider(height: 16),

                          const Text('Deductions', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFEF4444))),

                          const SizedBox(height: 6),

                          _salaryRow('Provident Fund (PF)', '₹ 3,600'),

                          _salaryRow('Professional Tax', '₹ 200'),

                          _salaryRow('TDS (Income Tax)', '₹ 4,500'),

                          const Divider(height: 20),

                          Container(

                            padding: const EdgeInsets.all(12),

                            decoration: BoxDecoration(

                              color: const Color(0xFFEFF6FF),

                              borderRadius: BorderRadius.circular(8),

                            ),

                            child: Row(

                              mainAxisAlignment: MainAxisAlignment.spaceBetween,

                              children: const [

                                Text('Net Take-Home Salary:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F3966))),

                                Text('₹ 1,01,700', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF10B981))),

                              ],

                            ),

                          ),

                        ],

                      ),

                    ),

                  ] else if (isContract) ...[

                    Container(

                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(

                        color: const Color(0xFFF8FAFC),

                        borderRadius: BorderRadius.circular(12),

                        border: Border.all(color: const Color(0xFFE2E8F0)),

                      ),

                      child: Column(

                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: const [

                          Center(

                            child: Text(

                              'EMPLOYMENT AGREEMENT',

                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F3966)),

                            ),

                          ),

                          SizedBox(height: 12),

                          Text('1. Position & Duties:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),

                          Text('Employed as Marketing Lead at Nyxora Technology, responsible for leading campaigns, lead generation strategies, and ROAS attribution.', style: TextStyle(fontSize: 11, color: Color(0xFF334155))),

                          SizedBox(height: 8),

                          Text('2. Compensation & Benefits:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),

                          Text('Annual CTC of ₹ 13,20,000 paid monthly, plus monthly CL & PL carry-forward leave quotas.', style: TextStyle(fontSize: 11, color: Color(0xFF334155))),

                          SizedBox(height: 8),

                          Text('3. Confidentiality & Terms:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),

                          Text('All intellectual property and marketing data remain exclusive property of Nyxora Technology Pvt. Ltd.', style: TextStyle(fontSize: 11, color: Color(0xFF334155))),

                        ],

                      ),

                    ),

                  ] else ...[

                    Container(

                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(

                        color: const Color(0xFFF8FAFC),

                        borderRadius: BorderRadius.circular(12),

                        border: Border.all(color: const Color(0xFFE2E8F0)),

                      ),

                      child: Column(

                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: const [

                          Text('Official Verified Record', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F3966))),

                          SizedBox(height: 8),

                          Text('This document has been verified by the HR Department. All credentials and identifiers are up to date.', style: TextStyle(fontSize: 11, color: Color(0xFF334155))),

                        ],

                      ),

                    ),

                  ],



                  const SizedBox(height: 24),



                  SizedBox(

                    width: double.infinity,

                    height: 46,

                    child: ElevatedButton.icon(

                      style: ElevatedButton.styleFrom(

                        backgroundColor: const Color(0xFF0F3966),

                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),

                      ),

                      icon: const Icon(Icons.download_rounded, color: Colors.white),

                      label: const Text('Download to Device', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),

                      onPressed: () {

                        Navigator.pop(context);

                        _downloadDocument(context, filename);

                      },

                    ),

                  ),

                  const SizedBox(height: 12),

                ],

              ),

            );

          },

        );

      },

    );

  }



  Widget _salaryRow(String label, String amount) {

    return Padding(

      padding: const EdgeInsets.symmetric(vertical: 4),

      child: Row(

        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [

          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),

          Text(amount, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),

        ],

      ),

    );

  }



  @override

  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFF8FAFC),

      appBar: AppBar(

        backgroundColor: const Color(0xFF0F3966),

        title: const Text('Employee Documents', style: TextStyle(color: Colors.white, fontSize: 16)),

        leading: IconButton(

          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),

          onPressed: () => Navigator.pop(context),

        ),

      ),

      body: ListView(

        padding: const EdgeInsets.all(16),

        children: [

          _documentRow(context, 'Employment_Contract.pdf', 'Signed on Jan 15, 2024 • 1.8 MB'),

          const SizedBox(height: 8),

          _documentRow(context, 'Salary_Slips_Aug_2026.pdf', 'Generated on Aug 31, 2026 • 450 KB'),

          const SizedBox(height: 8),

          _documentRow(context, 'Tax_Declaration_FY26-27.pdf', 'Verified • 820 KB'),

          const SizedBox(height: 8),

          _documentRow(context, 'Identity_Verification.pdf', 'ID / Passport • 2.1 MB'),

        ],

      ),

    );

  }



  Widget _documentRow(BuildContext context, String filename, String subtitle) {

    return Container(

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(12),

        border: Border.all(color: const Color(0xFFE2E8F0)),

      ),

      child: Material(

        color: Colors.transparent,

        child: InkWell(

          borderRadius: BorderRadius.circular(12),

          onTap: () => _openDocumentPreview(context, filename, subtitle),

          child: Padding(

            padding: const EdgeInsets.all(12),

            child: Row(

              children: [

                Container(

                  padding: const EdgeInsets.all(8),

                  decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(8)),

                  child: const Icon(Icons.picture_as_pdf_outlined, color: Color(0xFF2563EB), size: 20),

                ),

                const SizedBox(width: 12),

                Expanded(

                  child: Column(

                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      Text(filename, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),

                      const SizedBox(height: 2),

                      Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),

                    ],

                  ),

                ),

                IconButton(

                  icon: const Icon(Icons.download_rounded, color: Color(0xFF0F3966), size: 20),

                  onPressed: () => _downloadDocument(context, filename),

                ),

              ],

            ),

          ),

        ),

      ),

    );

  }

}



// ==========================================

// 5. NEWS & ANNOUNCEMENTS DETAIL PAGE

// ==========================================

class NewsAnnouncementsDetailPage extends StatelessWidget {

  const NewsAnnouncementsDetailPage({super.key});



  @override

  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFF8FAFC),

      appBar: AppBar(

        backgroundColor: const Color(0xFF0F3966),

        title: const Text('News & Announcements', style: TextStyle(color: Colors.white, fontSize: 16)),

        leading: IconButton(

          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),

          onPressed: () => Navigator.pop(context),

        ),

      ),

      body: ListView(

        padding: const EdgeInsets.all(16),

        children: [

          _announcementCard(

            'Q4 Town Hall Meeting & Annual Rewards',

            'Sep 02, 2026',

            'Nyxora Technology is hosting its Q4 Town Hall this coming Friday at 4:00 PM in the main conference hall. Annual performance rewards and bonuses will be announced.',

            Icons.event_available_rounded,

            const Color(0xFF10B981),

          ),

          const SizedBox(height: 12),

          _announcementCard(

            'Updated Health Insurance Policy',

            'Aug 28, 2026',

            'Management has upgraded employee medical insurance coverage up to ₹ 5,00,000 for family members. Please check your emails for digital ID card downloads.',

            Icons.health_and_safety_rounded,

            const Color(0xFF3B82F6),

          ),

          const SizedBox(height: 12),

          _announcementCard(

            'Office Maintenance & Network Downtime',

            'Aug 20, 2026',

            'Scheduled server upgrades and fiber optic maintenance will occur this Saturday between 1:00 AM and 5:00 AM. Cloud dashboards might experience brief outages.',

            Icons.warning_amber_rounded,

            const Color(0xFFF97316),

          ),

        ],

      ),

    );

  }



  Widget _announcementCard(String title, String date, String description, IconData icon, Color color) {

    return Container(

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: const Color(0xFFE2E8F0)),

        boxShadow: [

          BoxShadow(

            color: Colors.black.withValues(alpha: 0.02),

            blurRadius: 6,

            offset: const Offset(0, 2),

          ),

        ],

      ),

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Row(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Container(

              padding: const EdgeInsets.all(10),

              decoration: BoxDecoration(

                color: color.withValues(alpha: 0.1),

                borderRadius: BorderRadius.circular(12),

              ),

              child: Icon(icon, color: color, size: 24),

            ),

            const SizedBox(width: 14),

            Expanded(

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Row(

                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

                    children: [

                      Expanded(

                        child: Text(

                          title,

                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),

                        ),

                      ),

                      Text(

                        date,

                        style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600),

                      ),

                    ],

                  ),

                  const SizedBox(height: 6),

                  Text(

                    description,

                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4),

                  ),

                ],

              ),

            ),

          ],

        ),

      ),

    );

  }

}



// ==========================================

// 6. CONTACT & SUPPORT DETAIL PAGE

// ==========================================

class ContactSupportDetailPage extends StatelessWidget {

  const ContactSupportDetailPage({super.key});



  @override

  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFF8FAFC),

      appBar: AppBar(

        backgroundColor: const Color(0xFF0F3966),

        title: const Text('Contact & Support', style: TextStyle(color: Colors.white, fontSize: 16)),

        leading: IconButton(

          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),

          onPressed: () => Navigator.pop(context),

        ),

      ),

      body: ListView(

        padding: const EdgeInsets.all(16),

        children: [

          const Text(

            'Need Help? Get in touch with HR or IT Support.',

            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),

          ),

          const SizedBox(height: 16),

          _supportCard(

            'HR Helpdesk & Payroll Support',

            'For salary, leave policy, or tax queries',

            'hr@nyxora.com',

            '+91 98765 43210',

            Icons.badge_rounded,

            const Color(0xFF0F3966),

          ),

          const SizedBox(height: 12),

          _supportCard(

            'IT Helpdesk & Technical Support',

            'For system access, email or hardware issues',

            'it.support@nyxora.com',

            '+91 98765 43211',

            Icons.computer_rounded,

            const Color(0xFF3B82F6),

          ),

          const SizedBox(height: 12),

          _supportCard(

            'Office Headquarters',

            'Nyxora Technology Pvt. Ltd., Tech Park, Sector 5',

            'contact@nyxora.com',

            '+91 80 1234 5678',

            Icons.business_rounded,

            const Color(0xFFF97316),

          ),

        ],

      ),

    );

  }



  Widget _supportCard(String title, String subtitle, String email, String phone, IconData icon, Color color) {

    return Container(

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: const Color(0xFFE2E8F0)),

        boxShadow: [

          BoxShadow(

            color: Colors.black.withValues(alpha: 0.02),

            blurRadius: 6,

            offset: const Offset(0, 2),

          ),

        ],

      ),

      child: Row(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Container(

            padding: const EdgeInsets.all(10),

            decoration: BoxDecoration(

              color: color.withValues(alpha: 0.1),

              borderRadius: BorderRadius.circular(12),

            ),

            child: Icon(icon, color: color, size: 24),

          ),

          const SizedBox(width: 14),

          Expanded(

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Text(

                  title,

                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),

                ),

                const SizedBox(height: 2),

                Text(

                  subtitle,

                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),

                ),

                const Divider(height: 16),

                Row(

                  children: [

                    const Icon(Icons.email_outlined, size: 14, color: Color(0xFF64748B)),

                    const SizedBox(width: 6),

                    Text(email, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF0F3966))),

                  ],

                ),

                const SizedBox(height: 6),

                Row(

                  children: [

                    const Icon(Icons.phone_outlined, size: 14, color: Color(0xFF64748B)),

                    const SizedBox(width: 6),

                    Text(phone, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF0F172A))),

                  ],

                ),

              ],

            ),

          ),

        ],

      ),

    );

  }

}

