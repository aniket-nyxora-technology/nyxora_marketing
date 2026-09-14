import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';
import 'package:bazaar_flow/services/user_profile_manager.dart';

class StartOfDayPage extends StatefulWidget {
  const StartOfDayPage({super.key});

  @override
  State<StartOfDayPage> createState() => _StartOfDayPageState();
}

class _StartOfDayPageState extends State<StartOfDayPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatusFilter = 'All';
  String _selectedPriorityFilter = 'All';
  String? _fromDate;
  String? _toDate;
  bool _isLoading = false;

  // Initial and dynamic task/plan data list
  List<Map<String, dynamic>> _planHistory = [
    {
      'id': 'SOD-001',
      'title': 'Diwali Social Ads & Retargeting Setup',
      'category': 'Marketing Campaigns',
      'priority': 'High',
      'status': 'In Progress',
      'estimatedHours': 3.5,
      'date': '13-09-2026',
      'employeeName': 'Aniket Kumar Raj',
      'employeeCode': 'NYX-2026-001',
      'plan': 'Finalize Meta carousel copy, configure pixel retargeting funnel, and verify budget allocations for Q3 boost.',
    },
    {
      'id': 'SOD-002',
      'title': 'Client Inbound Lead Qualifications',
      'category': 'Lead Follow-ups',
      'priority': 'Medium',
      'status': 'Planned',
      'estimatedHours': 2.0,
      'date': '13-09-2026',
      'employeeName': 'Aniket Kumar Raj',
      'employeeCode': 'NYX-2026-001',
      'plan': 'Call back 12 high-intent retail distributor leads generated from Google Search ads and log notes in CRM.',
    },
    {
      'id': 'SOD-003',
      'title': 'Weekly Performance Analytics Sync',
      'category': 'Internal Ops',
      'priority': 'Low',
      'status': 'Completed',
      'estimatedHours': 1.5,
      'date': '13-09-2026',
      'employeeName': 'Aniket Kumar Raj',
      'employeeCode': 'NYX-2026-001',
      'plan': 'Compile CPA and ROAS breakdown for executive review and share slides before 4:00 PM.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchStartOfDayPlans();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchStartOfDayPlans() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.getStartOfDay();
      if (response != null && response['success'] == true) {
        final dynamic rawData = response['data'] ?? response['plans'];
        if (rawData is List && rawData.isNotEmpty) {
          setState(() {
            _planHistory = rawData.map<Map<String, dynamic>>((item) {
              return {
                'id': item['id']?.toString() ?? 'SOD-${DateTime.now().millisecondsSinceEpoch % 10000}',
                'title': item['title'] ?? item['taskTitle'] ?? (item['plan'] != null && item['plan'].toString().length > 30 ? '${item['plan'].toString().substring(0, 30)}...' : 'Daily Work Objective'),
                'category': item['category'] ?? 'Operations',
                'priority': item['priority'] ?? 'Medium',
                'status': item['status'] ?? 'Planned',
                'estimatedHours': (item['estimatedHours'] != null) ? double.tryParse(item['estimatedHours'].toString()) ?? 2.0 : 2.0,
                'date': item['date'] ?? '13-09-2026',
                'employeeName': item['employeeName'] ?? UserProfileManager.employeeName,
                'employeeCode': item['employeeCode'] ?? (UserProfileManager.currentProfile['emp_id'] ?? 'NYX-2026-001'),
                'plan': item['plan'] ?? item['summary'] ?? '',
              };
            }).toList();
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching SOD: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _selectDate(BuildContext context, bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0F3966),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      String formattedDate = '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
      setState(() {
        if (isFrom) {
          _fromDate = formattedDate;
        } else {
          _toDate = formattedDate;
        }
      });
    }
  }

  // --- Modal Form to Add New Daily Task / Plan ---
  void _showAddTaskModal(BuildContext context) {
    final titleController = TextEditingController();
    final planController = TextEditingController();
    final hoursController = TextEditingController(text: '2.0');
    String selectedCategory = 'Marketing Campaigns';
    String selectedPriority = 'High';
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (modalContext, setModalState) {
          final bottomInset = MediaQuery.of(modalContext).viewInsets.bottom;
          final screenHeight = MediaQuery.of(modalContext).size.height;
          final availableHeight = (screenHeight - bottomInset) * 0.88;

          return Container(
            constraints: BoxConstraints(maxHeight: availableHeight),
            padding: EdgeInsets.only(bottom: bottomInset),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.wb_sunny_rounded, color: Color(0xFF2563EB), size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Add Daily Plan / Task',
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            ),
                            Text(
                              'Commit today\'s key objective & work targets',
                              style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),

                // Form Fields
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Task Title
                        const Text('Task / Activity Title *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        const SizedBox(height: 6),
                        TextField(
                          controller: titleController,
                          style: const TextStyle(fontSize: 13.5),
                          decoration: InputDecoration(
                            hintText: 'e.g., Launch festive promo campaign on Google Ads',
                            hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF0F3966), width: 1.5)),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Category Dropdown & Hours
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Project / Category', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: const Color(0xFFCBD5E1)),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        isExpanded: true,
                                        value: selectedCategory,
                                        items: [
                                          'Marketing Campaigns',
                                          'Lead Follow-ups',
                                          'Client Engagement',
                                          'Content Creation',
                                          'Technical Support',
                                          'Internal Ops',
                                        ].map((cat) => DropdownMenuItem(value: cat, child: Text(cat, style: const TextStyle(fontSize: 12.5)))).toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            setModalState(() => selectedCategory = val);
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Est. Hours', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller: hoursController,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    style: const TextStyle(fontSize: 13.5),
                                    decoration: InputDecoration(
                                      prefixIcon: const Icon(Icons.timer_outlined, size: 16, color: Color(0xFF64748B)),
                                      hintText: '2.0',
                                      filled: true,
                                      fillColor: const Color(0xFFF8FAFC),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF0F3966), width: 1.5)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Priority Chips
                        const Text('Priority Level', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildPrioritySelectChip('High', selectedPriority, const Color(0xFFDC2626), () {
                              setModalState(() => selectedPriority = 'High');
                            }),
                            const SizedBox(width: 8),
                            _buildPrioritySelectChip('Medium', selectedPriority, const Color(0xFFD97706), () {
                              setModalState(() => selectedPriority = 'Medium');
                            }),
                            const SizedBox(width: 8),
                            _buildPrioritySelectChip('Low', selectedPriority, const Color(0xFF2563EB), () {
                              setModalState(() => selectedPriority = 'Low');
                            }),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Plan Details / Remarks
                        const Text('Detailed Work Plan / Commitment *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        const SizedBox(height: 6),
                        TextField(
                          controller: planController,
                          maxLines: 4,
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'Describe key steps, targets, deliverables, or dependencies required to complete this task...',
                            hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.all(12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF0F3966), width: 1.5)),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // Submit Button Pinned Above Inset
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final title = titleController.text.trim();
                              final details = planController.text.trim();
                              if (title.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please enter a task title.'), backgroundColor: Color(0xFFDC2626)),
                                );
                                return;
                              }
                              if (details.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please describe your work plan for today.'), backgroundColor: Color(0xFFDC2626)),
                                );
                                return;
                              }

                              setModalState(() => isSubmitting = true);

                              final parsedHours = double.tryParse(hoursController.text.trim()) ?? 2.0;
                              final now = DateTime.now();
                              final dateStr = '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';

                              // Call API
                              try {
                                await ApiService.createStartOfDay(plan: '$title - $details');
                              } catch (e) {
                                debugPrint('API createStartOfDay error: $e');
                              }

                              // Add locally
                              final newTask = {
                                'id': 'SOD-${DateTime.now().millisecondsSinceEpoch % 10000}',
                                'title': title,
                                'category': selectedCategory,
                                'priority': selectedPriority,
                                'status': 'Planned',
                                'estimatedHours': parsedHours,
                                'date': dateStr,
                                'employeeName': UserProfileManager.employeeName,
                                'employeeCode': UserProfileManager.currentProfile['emp_id'] ?? 'NYX-2026-001',
                                'plan': details,
                              };

                              setState(() {
                                _planHistory.insert(0, newTask);
                              });

                              if (modalContext.mounted) {
                                Navigator.pop(ctx);
                              }

                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: const [
                                        Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                                        SizedBox(width: 8),
                                        Text('Start of Day task committed successfully!'),
                                      ],
                                    ),
                                    backgroundColor: const Color(0xFF0D9488),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                );
                              }
                            },
                      icon: isSubmitting
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.add_task_rounded, size: 18),
                      label: Text(
                        isSubmitting ? 'Saving Plan...' : 'Save & Commit Daily Plan',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F3966),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPrioritySelectChip(String label, String current, Color color, VoidCallback onTap) {
    final isSelected = current == label;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.12) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? color : const Color(0xFFCBD5E1), width: isSelected ? 1.5 : 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? color : const Color(0xFF475569),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Quick Status Toggle for a Task ---
  void _toggleTaskStatus(int index) {
    setState(() {
      final current = _planHistory[index]['status'];
      if (current == 'Planned') {
        _planHistory[index]['status'] = 'In Progress';
      } else if (current == 'In Progress') {
        _planHistory[index]['status'] = 'Completed';
      } else {
        _planHistory[index]['status'] = 'Planned';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Metrics calculation
    final totalPlanned = _planHistory.length;
    final inProgressCount = _planHistory.where((i) => i['status'] == 'In Progress').length;
    final totalHours = _planHistory.fold<double>(0.0, (sum, i) => sum + (double.tryParse(i['estimatedHours'].toString()) ?? 0.0));

    // Filtering
    List<Map<String, dynamic>> filteredPlans = _planHistory.where((item) {
      final query = _searchController.text.toLowerCase();
      final title = (item['title'] ?? '').toString().toLowerCase();
      final name = (item['employeeName'] ?? '').toString().toLowerCase();
      final code = (item['employeeCode'] ?? '').toString().toLowerCase();
      final planText = (item['plan'] ?? '').toString().toLowerCase();
      final category = (item['category'] ?? '').toString().toLowerCase();

      bool matchesSearch = query.isEmpty ||
          title.contains(query) ||
          name.contains(query) ||
          code.contains(query) ||
          planText.contains(query) ||
          category.contains(query);

      bool matchesStatus = _selectedStatusFilter == 'All' || item['status'] == _selectedStatusFilter;
      bool matchesPriority = _selectedPriorityFilter == 'All' || item['priority'] == _selectedPriorityFilter;

      return matchesSearch && matchesStatus && matchesPriority;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        title: const Text('Start of Day (SOD) Planner', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 30),
            tooltip: 'Refresh Plans',
            onPressed: _fetchStartOfDayPlans,
          ),
          // Padding(
          //   padding: const EdgeInsets.only(right: 12),
          //   child: TextButton.icon(
          //     onPressed: () => _showAddTaskModal(context),
          //     icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
          //     label: const Text('Add Task', style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)),
          //     style: TextButton.styleFrom(
          //       backgroundColor: const Color(0xFF0D9488),
          //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          //       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          //     ),
          //   ),
          // ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTaskModal(context),
        backgroundColor: const Color(0xFF0F3966),
        icon: const Icon(Icons.add_task_rounded, color: Colors.white, size: 20),
        label: const Text('Add Daily Plan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ),
      body: CustomScrollView(
        slivers: [
          // Banner & Quick Stats
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFF0F3966),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.wb_sunny_rounded, color: Color(0xFFFBBF24), size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily Work Commitment',
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Plan daily deliverables, allocate hours & track priorities.',
                              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 3 Metric Cards
                  Row(
                    children: [
                      _buildMetricCard('Total Tasks', '$totalPlanned', Icons.task_alt_rounded, const Color(0xFF3B82F6)),
                      const SizedBox(width: 10),
                      _buildMetricCard('In Progress', '$inProgressCount', Icons.timelapse_rounded, const Color(0xFFF59E0B)),
                      const SizedBox(width: 10),
                      _buildMetricCard('Target Hours', '${totalHours.toStringAsFixed(1)}h', Icons.alarm_on_rounded, const Color(0xFF10B981)),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Filters and Search Row
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 2)),
                  ],
                ),
                child: Column(
                  children: [
                    // Search Bar
                    SizedBox(
                      height: 42,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Search plans, tasks, category, employee...',
                          hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                          prefixIcon: const Icon(Icons.search, size: 18, color: Color(0xFF94A3B8)),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 16, color: Color(0xFF94A3B8)),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                          contentPadding: EdgeInsets.zero,
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF0F3966), width: 1.5)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Filter Dropdowns & Date Pickers
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          // Status Filter
                          Container(
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedStatusFilter,
                                icon: const Icon(Icons.keyboard_arrow_down, size: 16, color: Color(0xFF64748B)),
                                items: ['All', 'Planned', 'In Progress', 'Completed'].map((s) {
                                  return DropdownMenuItem(value: s, child: Text(s == 'All' ? 'All Status' : s, style: const TextStyle(fontSize: 12)));
                                }).toList(),
                                onChanged: (val) => setState(() => _selectedStatusFilter = val!),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Priority Filter
                          Container(
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedPriorityFilter,
                                icon: const Icon(Icons.keyboard_arrow_down, size: 16, color: Color(0xFF64748B)),
                                items: ['All', 'High', 'Medium', 'Low'].map((p) {
                                  return DropdownMenuItem(value: p, child: Text(p == 'All' ? 'All Priority' : p, style: const TextStyle(fontSize: 12)));
                                }).toList(),
                                onChanged: (val) => setState(() => _selectedPriorityFilter = val!),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // From Date
                          InkWell(
                            onTap: () => _selectDate(context, true),
                            child: Container(
                              height: 36,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFCBD5E1)),
                              ),
                              child: Row(
                                children: [
                                  Text(_fromDate ?? 'From Date', style: TextStyle(fontSize: 12, color: _fromDate == null ? const Color(0xFF94A3B8) : Colors.black87)),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.calendar_today_outlined, size: 13, color: Color(0xFF64748B)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // To Date
                          InkWell(
                            onTap: () => _selectDate(context, false),
                            child: Container(
                              height: 36,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFCBD5E1)),
                              ),
                              child: Row(
                                children: [
                                  Text(_toDate ?? 'To Date', style: TextStyle(fontSize: 12, color: _toDate == null ? const Color(0xFF94A3B8) : Colors.black87)),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.calendar_today_outlined, size: 13, color: Color(0xFF64748B)),
                                ],
                              ),
                            ),
                          ),

                          if (_fromDate != null || _toDate != null || _selectedStatusFilter != 'All' || _selectedPriorityFilter != 'All') ...[
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _fromDate = null;
                                  _toDate = null;
                                  _selectedStatusFilter = 'All';
                                  _selectedPriorityFilter = 'All';
                                  _searchController.clear();
                                });
                              },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('Reset', style: TextStyle(color: Color(0xFFDC2626), fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Task List Section
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            sliver: _isLoading
                ? const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: CircularProgressIndicator(color: Color(0xFF0F3966)),
                      ),
                    ),
                  )
                : filteredPlans.isEmpty
                    ? SliverToBoxAdapter(
                        child: Container(
                          padding: const EdgeInsets.all(36),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.event_note_rounded, size: 48, color: Color(0xFF94A3B8)),
                              const SizedBox(height: 12),
                              const Text(
                                'No Start of Day Plans Found',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Add your key targets for today to track your workflow.',
                                style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () => _showAddTaskModal(context),
                                icon: const Icon(Icons.add_rounded, size: 16),
                                label: const Text('Add First Task'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0F3966),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final task = filteredPlans[index];
                            final origIndex = _planHistory.indexOf(task);
                            return _buildTaskCard(task, origIndex);
                          },
                          childCount: filteredPlans.length,
                        ),
                      ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                  Text(label, style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 10.5), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task, int index) {
    final priority = task['priority'] ?? 'Medium';
    Color priorityColor = const Color(0xFF2563EB);
    if (priority == 'High') priorityColor = const Color(0xFFDC2626);
    if (priority == 'Medium') priorityColor = const Color(0xFFD97706);

    final status = task['status'] ?? 'Planned';
    Color statusColor = const Color(0xFF64748B);
    Color statusBg = const Color(0xFFF1F5F9);
    if (status == 'In Progress') {
      statusColor = const Color(0xFF0D9488);
      statusBg = const Color(0xFFCCFBF1);
    } else if (status == 'Completed') {
      statusColor = const Color(0xFF16A34A);
      statusBg = const Color(0xFFDCFCE7);
    }

    final isDone = status == 'Completed';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDone ? const Color(0xFFCBD5E1) : const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            _showTaskDetailsDialog(task);
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Category, Priority, and Status Pill
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        task['category'] ?? 'Operations',
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: priorityColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 5, height: 5, decoration: BoxDecoration(color: priorityColor, shape: BoxShape.circle)),
                          const SizedBox(width: 4),
                          Text(
                            priority.toUpperCase(),
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: priorityColor),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () => _toggleTaskStatus(index),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              status == 'Completed'
                                  ? Icons.check_circle_rounded
                                  : (status == 'In Progress' ? Icons.timelapse_rounded : Icons.radio_button_unchecked),
                              size: 13,
                              color: statusColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              status,
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Task Title
                Text(
                  task['title'] ?? 'Daily Plan',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: isDone ? const Color(0xFF94A3B8) : const Color(0xFF0F172A),
                    decoration: isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 6),

                // Plan Description
                Text(
                  task['plan'] ?? '',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isDone ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                    height: 1.35,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 8),

                // Footer: Hours, Date, Employee
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 14, color: Color(0xFF64748B)),
                    const SizedBox(width: 4),
                    Text(
                      '${task['estimatedHours']} hrs',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.calendar_today_outlined, size: 13, color: Color(0xFF64748B)),
                    const SizedBox(width: 4),
                    Text(
                      task['date'] ?? '',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                    const Spacer(),
                    Text(
                      task['employeeCode'] ?? '',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTaskDetailsDialog(Map<String, dynamic> task) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.task_alt_rounded, color: Color(0xFF0F3966), size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                task['title'] ?? 'Task Details',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailRow('Project Category', task['category'] ?? 'Operations'),
              _detailRow('Priority', task['priority'] ?? 'Medium'),
              _detailRow('Status', task['status'] ?? 'Planned'),
              _detailRow('Estimated Hours', '${task['estimatedHours']} hrs'),
              _detailRow('Planned Date', task['date'] ?? ''),
              _detailRow('Employee', '${task['employeeName']} (${task['employeeCode']})'),
              const SizedBox(height: 12),
              const Text('Full Work Commitment:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  task['plan'] ?? '',
                  style: const TextStyle(fontSize: 12.5, color: Color(0xFF1E293B), height: 1.4),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close', style: TextStyle(color: Color(0xFF64748B))),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
        ],
      ),
    );
  }
}