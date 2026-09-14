import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';
import 'package:bazaar_flow/services/user_profile_manager.dart';

class EndOfDayPage extends StatefulWidget {
  const EndOfDayPage({super.key});

  @override
  State<EndOfDayPage> createState() => _EndOfDayPageState();
}

class _EndOfDayPageState extends State<EndOfDayPage> {
  final TextEditingController _searchController = TextEditingController();

  String? _fromDate;
  String? _toDate;
  bool _isLoading = false;

  // Initial and dynamic task/report history list
  List<Map<String, dynamic>> _reportHistory = [
    {
      'id': 'EOD-001',
      'date': '13-09-2026',
      'employeeName': 'Aniket Kumar Raj',
      'employeeCode': 'NYX-2026-001',
      'hoursWorked': 8.5,
      'summary': 'Completed festive ad funnels & resolved 14 lead inquiries.',
      'achievements': '• Configured 3 Google Search Ads campaigns for Diwali season.\n• Qualified 14 inbound retailer leads with sales team.\n• Resolved tracking pixel firing discrepancy on landing page.',
      'challenges': 'Client delayed approval on Diwali banner creatives by 2 hours.',
      'planForTomorrow': 'Scale daily campaign budget by 20% and launch SMS broadcast.',
    },
    {
      'id': 'EOD-002',
      'date': '12-09-2026',
      'employeeName': 'Aniket Kumar Raj',
      'employeeCode': 'NYX-2026-001',
      'hoursWorked': 8.0,
      'summary': 'Conducted weekly marketing sync and optimized cost-per-click.',
      'achievements': '• Presented weekly ROAS slide deck to executive management.\n• Lowered average CPC by 12% across tier-1 geographical clusters.\n• Automated weekly CRM lead status export.',
      'challenges': 'None. Smooth operations throughout the day.',
      'planForTomorrow': 'Build new landing page variants for retail marketing campaign.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchEndOfDayReports();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchEndOfDayReports() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.getEndOfDay();
      if (response != null && response['success'] == true) {
        final dynamic rawData = response['data'] ?? response['reports'];
        if (rawData is List && rawData.isNotEmpty) {
          setState(() {
            _reportHistory = rawData.map<Map<String, dynamic>>((item) {
              return {
                'id': item['id']?.toString() ?? 'EOD-${DateTime.now().millisecondsSinceEpoch % 10000}',
                'date': item['date'] ?? '13-09-2026',
                'employeeName': item['employeeName'] ?? UserProfileManager.employeeName,
                'employeeCode': item['employeeCode'] ?? (UserProfileManager.currentProfile['emp_id'] ?? 'NYX-2026-001'),
                'hoursWorked': (item['hoursWorked'] != null) ? double.tryParse(item['hoursWorked'].toString()) ?? 8.0 : 8.0,
                'summary': item['summary'] ?? item['eod'] ?? 'Daily Work Accomplishment',
                'achievements': item['achievements'] ?? item['summary'] ?? '',
                'challenges': item['challenges'] ?? 'None',
                'planForTomorrow': item['planForTomorrow'] ?? item['plan'] ?? 'Continue scheduled pipeline deliverables.',
              };
            }).toList();
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching EOD: $e');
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

  // --- Modal Form to Submit End of Day Report ---
  void _showSubmitEODModal(BuildContext context) {
    final summaryController = TextEditingController();
    final achievementsController = TextEditingController();
    final challengesController = TextEditingController(text: 'None');
    final tomorrowPlanController = TextEditingController();
    final hoursController = TextEditingController(text: '8.0');
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (modalContext, setModalState) {
          final bottomInset = MediaQuery.of(modalContext).viewInsets.bottom;
          final screenHeight = MediaQuery.of(modalContext).size.height;
          final availableHeight = (screenHeight - bottomInset) * 0.90;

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
                // Modal Header Bar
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
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.nightlight_round, color: Color(0xFF6366F1), size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Submit End of Day (EOD) Report',
                              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            ),
                            Text(
                              'Document completed accomplishments, obstacles & hours',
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
                        // Work Summary Headline
                        const Text('Daily Work Summary (Headline) *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        const SizedBox(height: 6),
                        TextField(
                          controller: summaryController,
                          style: const TextStyle(fontSize: 13.5),
                          decoration: InputDecoration(
                            hintText: 'e.g., Finished festive campaign setup & resolved 14 tickets',
                            hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF0F3966), width: 1.5)),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Hours Logged
                        Row(
                          children: [
                            const Text('Total Hours Logged Today *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                            const Spacer(),
                            SizedBox(
                              width: 120,
                              height: 40,
                              child: TextField(
                                controller: hoursController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.timer_outlined, size: 16, color: Color(0xFF0D9488)),
                                  suffixText: 'hrs',
                                  suffixStyle: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                  filled: true,
                                  fillColor: const Color(0xFFF8FAFC),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF0F3966), width: 1.5)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Key Achievements
                        const Text('Key Deliverables & Achievements *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        const SizedBox(height: 6),
                        TextField(
                          controller: achievementsController,
                          maxLines: 4,
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                            hintText: '• Completed task A\n• Coordinated with marketing team on B\n• Deployed updates to production',
                            hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.all(12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF0F3966), width: 1.5)),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Challenges / Blockers
                        const Text('Challenges / Obstacles Encountered', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        const SizedBox(height: 6),
                        TextField(
                          controller: challengesController,
                          maxLines: 2,
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'State any blockers, delays, or dependency issues (or "None")',
                            hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.all(12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF0F3966), width: 1.5)),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Plan for Tomorrow
                        const Text('Top Priority for Tomorrow', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        const SizedBox(height: 6),
                        TextField(
                          controller: tomorrowPlanController,
                          maxLines: 2,
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'e.g., Launch festive discounts broadcast and review lead conversions',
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
                              final summary = summaryController.text.trim();
                              final achievements = achievementsController.text.trim();
                              final challenges = challengesController.text.trim();
                              final tomorrow = tomorrowPlanController.text.trim();
                              final parsedHours = double.tryParse(hoursController.text.trim()) ?? 8.0;

                              if (summary.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please enter a work summary headline.'), backgroundColor: Color(0xFFDC2626)),
                                );
                                return;
                              }
                              if (achievements.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please record your key achievements for today.'), backgroundColor: Color(0xFFDC2626)),
                                );
                                return;
                              }

                              setModalState(() => isSubmitting = true);

                              final now = DateTime.now();
                              final dateStr = '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';

                              // Call API
                              try {
                                await ApiService.submitEndOfDay(
                                  summary: summary,
                                  achievements: achievements,
                                  challenges: challenges.isEmpty ? 'None' : challenges,
                                  planForTomorrow: tomorrow.isEmpty ? 'Scheduled pipeline deliverables' : tomorrow,
                                );
                              } catch (e) {
                                debugPrint('API submitEndOfDay error: $e');
                              }

                              // Add locally
                              final newReport = {
                                'id': 'EOD-${DateTime.now().millisecondsSinceEpoch % 10000}',
                                'date': dateStr,
                                'employeeName': UserProfileManager.employeeName,
                                'employeeCode': UserProfileManager.currentProfile['emp_id'] ?? 'NYX-2026-001',
                                'hoursWorked': parsedHours,
                                'summary': summary,
                                'achievements': achievements,
                                'challenges': challenges.isEmpty ? 'None' : challenges,
                                'planForTomorrow': tomorrow.isEmpty ? 'Scheduled pipeline deliverables' : tomorrow,
                              };

                              setState(() {
                                _reportHistory.insert(0, newReport);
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
                                        Text('End of Day report submitted successfully!'),
                                      ],
                                    ),
                                    backgroundColor: const Color(0xFF16A34A),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                );
                              }
                            },
                      icon: isSubmitting
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        isSubmitting ? 'Submitting Report...' : 'Submit Daily Report',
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

  @override
  Widget build(BuildContext context) {
    // Metric counters
    final totalReports = _reportHistory.length;
    final totalHours = _reportHistory.fold<double>(0.0, (sum, i) => sum + (double.tryParse(i['hoursWorked'].toString()) ?? 0.0));
    final blockersCount = _reportHistory.where((i) {
      final ch = (i['challenges'] ?? '').toString().trim().toLowerCase();
      return ch.isNotEmpty && ch != 'none' && ch != 'no' && ch != 'n/a';
    }).length;

    // Filter list
    List<Map<String, dynamic>> filteredHistory = _reportHistory.where((item) {
      final query = _searchController.text.toLowerCase();
      final name = (item['employeeName'] ?? '').toString().toLowerCase();
      final code = (item['employeeCode'] ?? '').toString().toLowerCase();
      final summary = (item['summary'] ?? '').toString().toLowerCase();
      final achievements = (item['achievements'] ?? '').toString().toLowerCase();
      final challenges = (item['challenges'] ?? '').toString().toLowerCase();

      bool matchesSearch = query.isEmpty ||
          name.contains(query) ||
          code.contains(query) ||
          summary.contains(query) ||
          achievements.contains(query) ||
          challenges.contains(query);

      return matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        title: const Text('End of Day (EOD) Wrap-up', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 30),
            tooltip: 'Refresh Reports',
            onPressed: _fetchEndOfDayReports,
          ),
          // Padding(
          //   padding: const EdgeInsets.only(right: 12),
          //   child: TextButton.icon(
          //     onPressed: () => _showSubmitEODModal(context),
          //     icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
          //     label: const Text('Submit EOD', style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)),
          //     style: TextButton.styleFrom(
          //       backgroundColor: const Color(0xFF10B981),
          //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          //       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          //     ),
          //   ),
          // ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSubmitEODModal(context),
        backgroundColor: const Color(0xFF0F3966),
        icon: const Icon(Icons.post_add_rounded, color: Colors.white, size: 20),
        label: const Text('Submit EOD Report', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ),
      body: CustomScrollView(
        slivers: [
          // Banner & Metrics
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
                        child: const Icon(Icons.nightlight_round, color: Color(0xFFA5B4FC), size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily Accomplishment Log',
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Summarize results, record blockers, and align next day goals.',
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
                      _buildMetricCard('Submissions', '$totalReports', Icons.assignment_turned_in_rounded, const Color(0xFF38BDF8)),
                      const SizedBox(width: 10),
                      _buildMetricCard('Total Hours', '${totalHours.toStringAsFixed(1)}h', Icons.timelapse_rounded, const Color(0xFF34D399)),
                      const SizedBox(width: 10),
                      _buildMetricCard('Blockers', '$blockersCount', Icons.warning_amber_rounded, blockersCount > 0 ? const Color(0xFFF87171) : const Color(0xFF94A3B8)),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Search and Date Filters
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
                          hintText: 'Search summaries, achievements, blockers, employee...',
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

                    // Date Filters
                    Row(
                      children: [
                        // From Date
                        Expanded(
                          child: InkWell(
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
                                  Expanded(
                                    child: Text(
                                      _fromDate ?? 'From Date',
                                      style: TextStyle(fontSize: 12, color: _fromDate == null ? const Color(0xFF94A3B8) : Colors.black87),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Icon(Icons.calendar_today_outlined, size: 13, color: Color(0xFF64748B)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // To Date
                        Expanded(
                          child: InkWell(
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
                                  Expanded(
                                    child: Text(
                                      _toDate ?? 'To Date',
                                      style: TextStyle(fontSize: 12, color: _toDate == null ? const Color(0xFF94A3B8) : Colors.black87),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Icon(Icons.calendar_today_outlined, size: 13, color: Color(0xFF64748B)),
                                ],
                              ),
                            ),
                          ),
                        ),

                        if (_fromDate != null || _toDate != null || _searchController.text.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _fromDate = null;
                                _toDate = null;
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
                  ],
                ),
              ),
            ),
          ),

          // Report Cards List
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
                : filteredHistory.isEmpty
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
                              const Icon(Icons.description_outlined, size: 48, color: Color(0xFF94A3B8)),
                              const SizedBox(height: 12),
                              const Text(
                                'No End of Day Reports Found',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Submit your first daily accomplishment report to track work output.',
                                style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () => _showSubmitEODModal(context),
                                icon: const Icon(Icons.add_rounded, size: 16),
                                label: const Text('Submit EOD Report'),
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
                            final report = filteredHistory[index];
                            return _buildReportCard(report);
                          },
                          childCount: filteredHistory.length,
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

  Widget _buildReportCard(Map<String, dynamic> report) {
    final challenges = (report['challenges'] ?? '').toString().trim();
    final hasBlockers = challenges.isNotEmpty && challenges.toLowerCase() != 'none' && challenges.toLowerCase() != 'no' && challenges.toLowerCase() != 'n/a';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _showReportDetailsDialog(report),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 11, color: Color(0xFF2563EB)),
                          const SizedBox(width: 4),
                          Text(
                            report['date'] ?? '',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.check_circle_rounded, size: 11, color: Color(0xFF16A34A)),
                          SizedBox(width: 4),
                          Text(
                            'SUBMITTED',
                            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.timer_outlined, size: 12, color: Color(0xFF475569)),
                          const SizedBox(width: 4),
                          Text(
                            '${report['hoursWorked']} hrs',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Work Headline
                Text(
                  report['summary'] ?? '',
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 10),

                // Key Achievements Preview
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Deliverables Completed:',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        report['achievements'] ?? '',
                        style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155), height: 1.35),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Challenges / Blockers Alert Pill
                if (hasBlockers)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.warning_amber_rounded, size: 15, color: Color(0xFFD97706)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Blocker: ${report['challenges']}',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: Color(0xFF92400E)),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Row(
                    children: const [
                      Icon(Icons.done_all_rounded, size: 14, color: Color(0xFF16A34A)),
                      SizedBox(width: 4),
                      Text('No blockers reported', style: TextStyle(fontSize: 11, color: Color(0xFF16A34A))),
                    ],
                  ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 8),

                // Footer Employee info
                Row(
                  children: [
                    Text(
                      '${report['employeeName']} • ${report['employeeCode']}',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                    const Spacer(),
                    const Text('View Full Report →', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F3966))),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showReportDetailsDialog(Map<String, dynamic> report) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.assignment_turned_in_rounded, color: Color(0xFF0F3966), size: 22),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'EOD Report Details',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailRow('Date', report['date'] ?? ''),
              _detailRow('Hours Logged', '${report['hoursWorked']} hrs'),
              _detailRow('Employee', '${report['employeeName']} (${report['employeeCode']})'),
              const SizedBox(height: 10),
              const Text('Work Summary:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
              const SizedBox(height: 4),
              Text(report['summary'] ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
              const SizedBox(height: 12),
              const Text('Key Achievements:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(report['achievements'] ?? '', style: const TextStyle(fontSize: 12.5, color: Color(0xFF1E293B), height: 1.4)),
              ),
              const SizedBox(height: 12),
              const Text('Challenges & Blockers:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Text(report['challenges'] ?? 'None', style: const TextStyle(fontSize: 12.5, color: Color(0xFF92400E), height: 1.4)),
              ),
              const SizedBox(height: 12),
              const Text('Plan for Tomorrow:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Text(report['planForTomorrow'] ?? '', style: const TextStyle(fontSize: 12.5, color: Color(0xFF1E3A8A), height: 1.4)),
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