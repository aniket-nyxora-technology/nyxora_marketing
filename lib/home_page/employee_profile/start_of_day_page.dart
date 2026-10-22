import 'package:flutter/material.dart';

import 'employee_data_service.dart';

class StartOfDayPage extends StatefulWidget {
  const StartOfDayPage({super.key});

  @override
  State<StartOfDayPage> createState() => _StartOfDayPageState();
}

class _StartOfDayPageState extends State<StartOfDayPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatusFilter = 'All';
  String _selectedPriorityFilter = 'All';

  Future<bool> _updatePlanStatus(
    BuildContext context,
    String id,
    String status,
  ) async {
    final success = await EmployeeDataService.updateStartOfDayPlanStatus(
      id,
      status,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Plan status updated to $status.'
                : EmployeeDataService.apiErrorNotifier.value ??
                      'Plan status could not be updated.',
          ),
          backgroundColor: success ? const Color(0xFF10B981) : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    return success;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddPlanModal(BuildContext context) {
    final titleCtrl = TextEditingController();
    final planCtrl = TextEditingController();
    final hoursCtrl = TextEditingController(text: '2.5');
    String category = 'Sales Presentations';
    String priority = 'High';
    String initialStatus = 'Planned';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                left: 20,
                right: 20,
                top: 16,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF333A44),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Icon(
                          Icons.wb_sunny_rounded,
                          color: Color(0xFFFDE047),
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'New Start of Day (SOD) Plan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildDarkInput(
                      'Task / Objective Title',
                      titleCtrl,
                      'e.g. In-person client demo at Sector 62',
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Category',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: category,
                          isExpanded: true,
                          dropdownColor: Colors.white,
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 13,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Sales Presentations',
                              child: Text(
                                'Sales Presentations',
                                style: TextStyle(color: Color(0xFF0F172A)),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Lead Follow-ups',
                              child: Text(
                                'Lead Follow-ups',
                                style: TextStyle(color: Color(0xFF0F172A)),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Field Visits',
                              child: Text(
                                'Field Visits',
                                style: TextStyle(color: Color(0xFF0F172A)),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Internal Ops',
                              child: Text(
                                'Internal Ops',
                                style: TextStyle(color: Color(0xFF0F172A)),
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null)
                              setModalState(() => category = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Priority',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: priority,
                                    isExpanded: true,
                                    dropdownColor: Colors.white,
                                    style: const TextStyle(
                                      color: Color(0xFF0F172A),
                                      fontSize: 13,
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'High',
                                        child: Text(
                                          'High Priority',
                                          style: TextStyle(
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Medium',
                                        child: Text(
                                          'Medium Priority',
                                          style: TextStyle(
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Low',
                                        child: Text(
                                          'Low Priority',
                                          style: TextStyle(
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null)
                                        setModalState(() => priority = val);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDarkInput(
                            'Est. Hours',
                            hoursCtrl,
                            'e.g. 3.0',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Initial Status Selection (Start now vs Planned)
                    const Text(
                      'Task Status',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () =>
                                setModalState(() => initialStatus = 'Planned'),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: initialStatus == 'Planned'
                                    ? const Color(0xFFEAB308)
                                          .withValues(alpha: 0.18)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: initialStatus == 'Planned'
                                      ? const Color(0xFFEAB308)
                                      : const Color(0xFFE2E8F0),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 15,
                                    color: initialStatus == 'Planned'
                                        ? const Color(0xFFEAB308)
                                        : const Color(0xFF64748B),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Planned (Later)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: initialStatus == 'Planned'
                                          ? const Color(0xFFEAB308)
                                          : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () => setModalState(
                              () => initialStatus = 'In Progress',
                            ),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: initialStatus == 'In Progress'
                                    ? const Color(0xFF2DD4BF)
                                          .withValues(alpha: 0.18)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: initialStatus == 'In Progress'
                                      ? const Color(0xFF2DD4BF)
                                      : const Color(0xFFE2E8F0),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.play_circle_rounded,
                                    size: 15,
                                    color: initialStatus == 'In Progress'
                                        ? const Color(0xFF2DD4BF)
                                        : const Color(0xFF64748B),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Start Now (In Progress)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: initialStatus == 'In Progress'
                                          ? const Color(0xFF2DD4BF)
                                          : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      initialStatus == 'In Progress'
                          ? '• Task will stay "In Progress" until explicitly marked as Completed.'
                          : '• Task will be added to your plan and can be started anytime.',
                      style: TextStyle(
                        fontSize: 11,
                        color: initialStatus == 'In Progress'
                            ? const Color(0xFF2DD4BF)
                            : const Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDarkInput(
                      'Execution Plan / Action Items',
                      planCtrl,
                      'Key steps, expected outcomes, deliverables...',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: initialStatus == 'In Progress'
                              ? const Color(0xFF0284C7)
                              : const Color(0xFFEAB308),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () async {
                          if (titleCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter task title'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                          final now = DateTime.now();
                          final timeString =
                              '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
                          final dateString =
                              '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';

                          final newPlan = {
                            'title': titleCtrl.text.trim(),
                            'category': category,
                            'priority': priority,
                            'status': initialStatus,
                            'estimatedHours':
                                double.tryParse(hoursCtrl.text.trim()) ?? 2.0,
                            'date': dateString,
                            'employeeName': EmployeeDataService.employeeName,
                            'employeeCode': EmployeeDataService.employeeCode,
                            'plan': planCtrl.text.trim().isEmpty
                                ? 'Execution in progress'
                                : planCtrl.text.trim(),
                            if (initialStatus == 'In Progress')
                              'startedAt': timeString,
                          };
                          final saved =
                              await EmployeeDataService.addStartOfDayPlan(
                                newPlan,
                              );
                          if (!mounted) return;
                          if (!saved) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  EmployeeDataService.apiErrorNotifier.value ??
                                      'Start of Day plan could not be saved.',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                initialStatus == 'In Progress'
                                    ? 'Plan created & marked In Progress! Will remain active until completed.'
                                    : 'Start of Day plan saved!',
                              ),
                              backgroundColor: initialStatus == 'In Progress'
                                  ? const Color(0xFF0284C7)
                                  : const Color(0xFF10B981),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: Text(
                          initialStatus == 'In Progress'
                              ? 'Publish & Start Task'
                              : 'Publish SOD Plan',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static Widget _buildDarkInput(
    String label,
    TextEditingController ctrl,
    String hint, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.black, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF7C8DB5), fontSize: 12),
            filled: true,
            fillColor: Colors.white,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF2DD4BF)),
            ),
          ),
        ),
      ],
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
              'Start of Day (SOD)',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Daily Planning & Work Tracking',
              style: TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0284C7),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New Plan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () => _openAddPlanModal(context),
      ),
      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: EmployeeDataService.sodPlansNotifier,
        builder: (context, plans, _) {
          final inProgressCount = plans
              .where((p) => p['status'] == 'In Progress')
              .length;
          final completedCount = plans
              .where((p) => p['status'] == 'Completed')
              .length;
          final plannedCount = plans
              .where((p) => p['status'] == 'Planned')
              .length;

          final query = _searchController.text.trim().toLowerCase();
          final filtered = plans.where((p) {
            final title = (p['title'] ?? '').toString().toLowerCase();
            final category = (p['category'] ?? '').toString().toLowerCase();
            final matchesQuery =
                query.isEmpty ||
                title.contains(query) ||
                category.contains(query);
            final matchesStatus =
                _selectedStatusFilter == 'All' ||
                p['status'] == _selectedStatusFilter;
            final matchesPriority =
                _selectedPriorityFilter == 'All' ||
                p['priority'] == _selectedPriorityFilter;
            return matchesQuery && matchesStatus && matchesPriority;
          }).toList();

          return Column(
            children: [
              // Summary Counter Cards (In Progress, Completed, Planned)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                color: const Color(0xFF0F3966),
                child: Row(
                  children: [
                    _buildStatBox(
                      'In Progress',
                      inProgressCount.toString(),
                      const Color(0xFF2DD4BF),
                      Icons.play_arrow_rounded,
                      () => setState(() {
                        _selectedStatusFilter =
                            _selectedStatusFilter == 'In Progress'
                            ? 'All'
                            : 'In Progress';
                      }),
                      _selectedStatusFilter == 'In Progress',
                    ),
                    const SizedBox(width: 8),
                    _buildStatBox(
                      'Completed',
                      completedCount.toString(),
                      const Color(0xFF10B981),
                      Icons.check_circle_rounded,
                      () => setState(() {
                        _selectedStatusFilter =
                            _selectedStatusFilter == 'Completed'
                            ? 'All'
                            : 'Completed';
                      }),
                      _selectedStatusFilter == 'Completed',
                    ),
                    const SizedBox(width: 8),
                    _buildStatBox(
                      'Planned',
                      plannedCount.toString(),
                      const Color(0xFFEAB308),
                      Icons.schedule_rounded,
                      () => setState(() {
                        _selectedStatusFilter =
                            _selectedStatusFilter == 'Planned'
                            ? 'All'
                            : 'Planned';
                      }),
                      _selectedStatusFilter == 'Planned',
                    ),
                  ],
                ),
              ),

              // Search & Status Filter Chips
              Container(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                color: Colors.white,
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search planned objectives...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: Color(0xFF64748B),
                          size: 18,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFF0284C7),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip(
                            'All Status',
                            'All',
                            _selectedStatusFilter,
                            (v) => setState(() => _selectedStatusFilter = v),
                          ),
                          const SizedBox(width: 6),
                          _buildFilterChip(
                            'In Progress',
                            'In Progress',
                            _selectedStatusFilter,
                            (v) => setState(() => _selectedStatusFilter = v),
                          ),
                          const SizedBox(width: 6),
                          _buildFilterChip(
                            'Planned',
                            'Planned',
                            _selectedStatusFilter,
                            (v) => setState(() => _selectedStatusFilter = v),
                          ),
                          const SizedBox(width: 6),
                          _buildFilterChip(
                            'Completed',
                            'Completed',
                            _selectedStatusFilter,
                            (v) => setState(() => _selectedStatusFilter = v),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 1,
                            height: 16,
                            color: const Color(0xFFE2E8F0),
                          ),
                          const SizedBox(width: 12),
                          _buildFilterChip(
                            'All Priority',
                            'All',
                            _selectedPriorityFilter,
                            (v) => setState(() => _selectedPriorityFilter = v),
                          ),
                          const SizedBox(width: 6),
                          _buildFilterChip(
                            'High',
                            'High',
                            _selectedPriorityFilter,
                            (v) => setState(() => _selectedPriorityFilter = v),
                          ),
                          const SizedBox(width: 6),
                          _buildFilterChip(
                            'Medium',
                            'Medium',
                            _selectedPriorityFilter,
                            (v) => setState(() => _selectedPriorityFilter = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Plans List
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.wb_sunny_outlined,
                              size: 48,
                              color: const Color(0xFF64748B)
                                  .withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No SOD plans found',
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                        itemCount: filtered.length,
                        itemBuilder: (context, idx) {
                          final item = filtered[idx];
                          return _buildPlanCard(context, item);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatBox(
    String label,
    String count,
    Color color,
    IconData icon,
    VoidCallback onTap,
    bool isSelected,
  ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.15) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? color : const Color(0xFFE2E8F0),
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      count,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? color : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF64748B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    String value,
    String current,
    Function(String) onSelect,
  ) {
    final isSelected = current == value;
    return InkWell(
      onTap: () => onSelect(value),
      borderRadius: BorderRadius.circular(6),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF0284C7).withValues(alpha: 0.15)
              : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF0284C7)
                : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected
                ? const Color(0xFF0284C7)
                : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(BuildContext context, Map<String, dynamic> item) {
    final id = (item['id'] ?? '').toString();
    final priority = item['priority'] ?? 'Medium';
    final status = item['status'] ?? 'Planned';
    final hours = item['estimatedHours'] ?? 2.0;
    final startedAt = item['startedAt'];
    final completedAt = item['completedAt'];

    Color priorityColor = const Color(0xFF2DD4BF);
    if (priority == 'High') priorityColor = const Color(0xFFEF4444);
    if (priority == 'Low') priorityColor = const Color(0xFF10B981);

    Color statusColor = const Color(0xFFEAB308);
    IconData statusIcon = Icons.schedule_rounded;
    if (status == 'Completed') {
      statusColor = const Color(0xFF10B981);
      statusIcon = Icons.check_circle_rounded;
    } else if (status == 'In Progress') {
      statusColor = const Color(0xFF2DD4BF);
      statusIcon = Icons.play_circle_fill_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: status == 'In Progress'
              ? const Color(0xFF2DD4BF).withValues(alpha: 0.45)
              : status == 'Completed'
              ? const Color(0xFF10B981).withValues(alpha: 0.3)
              : const Color(0xFFE2E8F0),
          width: status == 'In Progress' ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Priority & Interactive Status Badges + Menu
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: priorityColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '$priority',
                        style: TextStyle(
                          color: priorityColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => _showChangeStatusSheet(
                        context,
                        id,
                        status,
                        item['title'] ?? 'Task',
                      ),
                      borderRadius: BorderRadius.circular(6),
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: statusColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 11, color: statusColor),
                            const SizedBox(width: 3),
                            Text(
                              status,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.arrow_drop_down_rounded,
                              size: 14,
                              color: statusColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'Time Allocate: ${hours}h',
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 2),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  size: 18,
                  color: Color(0xFF64748B),
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                color: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                onSelected: (val) {
                  if (val == 'status_planned') {
                    _updatePlanStatus(context, id, 'Planned');
                  } else if (val == 'status_progress') {
                    _updatePlanStatus(context, id, 'In Progress');
                  } else if (val == 'status_complete') {
                    _updatePlanStatus(context, id, 'Completed');
                  }
                },
                itemBuilder: (ctx) => [
                  if (status != 'In Progress')
                    const PopupMenuItem(
                      value: 'status_progress',
                      child: Row(
                        children: [
                          Icon(
                            Icons.play_arrow_rounded,
                            color: Color(0xFF2DD4BF),
                            size: 16,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Mark as In Progress',
                            style: TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (status != 'Completed')
                    const PopupMenuItem(
                      value: 'status_complete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF10B981),
                            size: 16,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Mark as Completed',
                            style: TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (status != 'Planned')
                    const PopupMenuItem(
                      value: 'status_planned',
                      child: Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            color: Color(0xFFEAB308),
                            size: 16,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Reset to Planned',
                            style: TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item['title'] ?? '',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item['plan'] ?? '',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              height: 1.4,
            ),
          ),
          // Status tracking info banner
          if (status == 'In Progress') ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF0284C7).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.autorenew_rounded,
                    size: 14,
                    color: Color(0xFF2DD4BF),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      startedAt != null
                          ? 'Started at $startedAt • Remains In Progress until Completed'
                          : 'Task is In Progress • Remains active until marked Complete',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF2DD4BF),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (status == 'Completed') ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF10B981).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 14,
                    color: Color(0xFF10B981),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      completedAt != null
                          ? 'Completed at $completedAt'
                          : 'Task successfully completed',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF10B981),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 12,
                color: Color(0xFF64748B),
              ),
              const SizedBox(width: 5),
              Text(
                item['date'] ?? '',
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              const Spacer(),
              Text(
                item['category'] ?? '',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF2DD4BF),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Divider(color: Color(0xFFE2E8F0), height: 22),
          // Action Buttons: Start Task / Mark as Completed / In Progress
          _buildActionButtons(context, id, status),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, String id, String status) {
    if (status == 'Planned') {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0284C7),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: const Text(
                'Start Work (In Progress)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              onPressed: () => _updatePlanStatus(context, id, 'In Progress'),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF10B981),
              side: const BorderSide(color: Color(0xFF10B981)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.check_rounded, size: 16),
            label: const Text(
              'Complete',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            onPressed: () => _updatePlanStatus(context, id, 'Completed'),
          ),
        ],
      );
    } else if (status == 'In Progress') {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.check_circle_rounded, size: 18),
              label: const Text(
                'Mark as Completed',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              onPressed: () => _updatePlanStatus(context, id, 'Completed'),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF64748B),
              side: const BorderSide(color: Color(0xFF333A44)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.pause_rounded, size: 16),
            label: const Text(
              'Pause',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            onPressed: () => _updatePlanStatus(context, id, 'Planned'),
          ),
        ],
      );
    } else {
      // Completed status
      return Row(
        children: [
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.task_alt_rounded, color: Color(0xFF10B981), size: 16),
              SizedBox(width: 6),
              Text(
                'Task Completed',
                style: TextStyle(
                  color: Color(0xFF10B981),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF2DD4BF),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
            icon: const Icon(Icons.restart_alt_rounded, size: 16),
            label: const Text(
              'Reopen (In Progress)',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            onPressed: () => _updatePlanStatus(context, id, 'In Progress'),
          ),
        ],
      );
    }
  }

  void _showChangeStatusSheet(
    BuildContext context,
    String id,
    String currentStatus,
    String title,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF333A44),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Update Status for:',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            _buildStatusOption(
              ctx,
              'Planned',
              'Task is planned / pending start',
              Icons.schedule_rounded,
              const Color(0xFFEAB308),
              currentStatus == 'Planned',
              () async {
                if (await _updatePlanStatus(context, id, 'Planned') &&
                    ctx.mounted) {
                  Navigator.pop(ctx);
                }
              },
            ),
            const SizedBox(height: 8),
            _buildStatusOption(
              ctx,
              'In Progress',
              'Task started & currently active (remains active until completed)',
              Icons.play_circle_fill_rounded,
              const Color(0xFF2DD4BF),
              currentStatus == 'In Progress',
              () async {
                if (await _updatePlanStatus(context, id, 'In Progress') &&
                    ctx.mounted) {
                  Navigator.pop(ctx);
                }
              },
            ),
            const SizedBox(height: 8),
            _buildStatusOption(
              ctx,
              'Completed',
              'Task is finished and completed',
              Icons.check_circle_rounded,
              const Color(0xFF10B981),
              currentStatus == 'Completed',
              () async {
                if (await _updatePlanStatus(context, id, 'Completed') &&
                    ctx.mounted) {
                  Navigator.pop(ctx);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusOption(
    BuildContext ctx,
    String statusTitle,
    String subtitle,
    IconData icon,
    Color color,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.15)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    statusTitle,
                    style: TextStyle(
                      color: isSelected ? color : const Color(0xFF0F172A),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected) Icon(Icons.check_rounded, color: color, size: 18),
          ],
        ),
      ),
    );
  }
}
