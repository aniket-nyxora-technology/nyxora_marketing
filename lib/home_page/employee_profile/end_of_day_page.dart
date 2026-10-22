import 'package:flutter/material.dart';

import 'employee_data_service.dart';

class EndOfDayPage extends StatefulWidget {
  const EndOfDayPage({super.key});

  @override
  State<EndOfDayPage> createState() => _EndOfDayPageState();
}

class _EndOfDayPageState extends State<EndOfDayPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    EmployeeDataService.refreshEndOfDayData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSubmitEodModal(BuildContext context) {
    final summaryCtrl = TextEditingController();
    final achievementsCtrl = TextEditingController();
    final challengesCtrl = TextEditingController();
    final tomorrowCtrl = TextEditingController();
    final hoursCtrl = TextEditingController(text: '8.5');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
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
                      Icons.nightlight_round,
                      color: Color(0xFF818CF8),
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Submit End of Day (EOD) Report',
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
                  'Daily Work Summary',
                  summaryCtrl,
                  'Brief overview of today’s field operations and deals...',
                ),
                const SizedBox(height: 12),
                _buildDarkInput(
                  'Key Achievements',
                  achievementsCtrl,
                  '• Completed client visits...\n• Advanced negotiation...',
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                _buildDarkInput(
                  'Roadblocks / Challenges Faced',
                  challengesCtrl,
                  'Any client objections or operational delays (or "None")...',
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                _buildDarkInput(
                  'Action Agenda for Tomorrow',
                  tomorrowCtrl,
                  'Priority leads to contact, demos, or meetings...',
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                _buildDarkInput(
                  'Total Hours Worked',
                  hoursCtrl,
                  '8.5',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF818CF8),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      if (summaryCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please enter summary'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      final newReport = {
                        'date': DateTime.now()
                            .toIso8601String()
                            .split('T')
                            .first,
                        'employeeName': EmployeeDataService.employeeName,
                        'employeeCode': EmployeeDataService.employeeCode,
                        'hoursWorked':
                            double.tryParse(hoursCtrl.text.trim()) ?? 8.0,
                        'summary': summaryCtrl.text.trim(),
                        'achievements': achievementsCtrl.text.trim().isEmpty
                            ? 'Operations executed successfully.'
                            : achievementsCtrl.text.trim(),
                        'challenges': challengesCtrl.text.trim().isEmpty
                            ? 'None. Smooth field execution.'
                            : challengesCtrl.text.trim(),
                        'planForTomorrow': tomorrowCtrl.text.trim().isEmpty
                            ? 'Continue planned client outreach.'
                            : tomorrowCtrl.text.trim(),
                      };
                      final saved =
                          await EmployeeDataService.submitEndOfDayReport(
                            newReport,
                          );
                      if (!mounted) return;
                      if (!saved) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              EmployeeDataService.apiErrorNotifier.value ??
                                  'End of Day report could not be submitted.',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'End of Day report submitted successfully!',
                          ),
                          backgroundColor: Color(0xFF10B981),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: const Text(
                      'Submit EOD Report',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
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
          style: const TextStyle(color: Colors.black87, fontSize: 13),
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
              borderSide: const BorderSide(color: Color(0xFF818CF8)),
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
              'End of Day (EOD)',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Work Log & Evening Submissions',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF818CF8),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.send_rounded),
        label: const Text(
          'Submit EOD',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () => _openSubmitEodModal(context),
      ),
      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: EmployeeDataService.eodReportsNotifier,
        builder: (context, reports, _) {
          final query = _searchController.text.trim().toLowerCase();
          final filtered = reports.where((r) {
            final summary = (r['summary'] ?? '').toString().toLowerCase();
            final achievements = (r['achievements'] ?? '')
                .toString()
                .toLowerCase();
            return query.isEmpty ||
                summary.contains(query) ||
                achievements.contains(query);
          }).toList();

          return Column(
            children: [
              // Search Bar
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                color: const Color(0xFF0F3966),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 13,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search submitted logs, achievements...',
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
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // Reports List
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await EmployeeDataService.refreshEndOfDayData();
                  },
                  child: filtered.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: MediaQuery.sizeOf(context).height * 0.55,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.nightlight_round,
                                      size: 48,
                                      color: const Color(0xFF64748B)
                                          .withValues(alpha: 0.5),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'No EOD reports logged yet',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                          itemCount: filtered.length,
                          itemBuilder: (context, idx) {
                            final item = filtered[idx];
                            return _buildEodCard(context, item);
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEodCard(BuildContext context, Map<String, dynamic> item) {
    final hours = item['hoursWorked'] ?? 8.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF818CF8).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item['date'] ?? '',
                  style: const TextStyle(
                    color: Color(0xFF818CF8),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${hours}h Logged',
                  style: const TextStyle(
                    color: Color(0xFF10B981),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                item['id'] ?? '',
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item['summary'] ?? '',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          _buildDetailBlock(
            'Key Achievements:',
            item['achievements'] ?? '',
            const Color(0xFF22C55E),
          ),
          if ((item['challenges'] ?? '').toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildDetailBlock(
              'Challenges Encountered:',
              item['challenges'] ?? '',
              const Color(0xFFF59E0B),
            ),
          ],
          if ((item['planForTomorrow'] ?? '').toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildDetailBlock(
              'Plan for Tomorrow:',
              item['planForTomorrow'] ?? '',
              const Color(0xFF2DD4BF),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailBlock(String title, String content, Color dotColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: dotColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            content,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black87,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
