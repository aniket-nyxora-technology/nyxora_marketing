import 'package:flutter/material.dart';
import 'employee_data_service.dart';

class TargetsPage extends StatefulWidget {
  const TargetsPage({super.key});

  @override
  State<TargetsPage> createState() => _TargetsPageState();
}

class _TargetsPageState extends State<TargetsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedPeriod = 'This Month';
  String _selectedCategory = 'All';
  final Set<String> _expandedHistory = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatNumber(num val, String metricType) {
    if (metricType == 'currency') {
      if (val >= 10000000) {
        return '₹${(val / 10000000).toStringAsFixed(2)} Cr';
      } else if (val >= 100000) {
        return '₹${(val / 100000).toStringAsFixed(2)}L';
      } else {
        return '₹${val.toInt().toString().replaceAllMapped(RegExp(r'(\d+?)(?=(\d\d)+(\d)(?!\d))'), (m) => '${m[1]},')}';
      }
    } else {
      if (val == val.toInt()) {
        return val.toInt().toString();
      }
      return val.toStringAsFixed(1);
    }
  }

  void _openLogProgressModal(BuildContext context, Map<String, dynamic> target) {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final metricType = target['metricType'] ?? 'count';
    final unit = target['unit'] ?? (metricType == 'currency' ? '₹' : 'Units');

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
                    decoration: BoxDecoration(color: const Color(0xFF333A44), borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.add_task_rounded, color: Color(0xFF10B981), size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Log Target Progress', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                          Text(target['title'] ?? '', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Current Achieved: ${_formatNumber(target['currentValue'] ?? 0, metricType)} / ${_formatNumber(target['targetValue'] ?? 0, metricType)} $unit',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF2DD4BF), fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 14),
                _buildDarkInput(
                  'Progress Amount to Add ($unit) *',
                  amountCtrl,
                  metricType == 'currency' ? 'e.g. 50000' : 'e.g. 2',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _buildDarkInput(
                  'Activity Reference / Deal Note',
                  noteCtrl,
                  'e.g. Advance collected from Apex Logistics or demo conducted at Noida Sec 62...',
                  maxLines: 2,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      final val = double.tryParse(amountCtrl.text.trim());
                      if (val == null || val <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter a valid numeric progress amount'), behavior: SnackBarBehavior.floating),
                        );
                        return;
                      }
                      EmployeeDataService.logTargetProgress(target['id'], val, noteCtrl.text);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Progress logged: +${_formatNumber(val, metricType)} $unit added!'),
                          backgroundColor: const Color(0xFF10B981),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: const Text('Save & Update Target', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // void _openAddTargetModal(BuildContext context) {
  //   final titleCtrl = TextEditingController();
  //   final descCtrl = TextEditingController();
  //   final targetValCtrl = TextEditingController();
  //   final currentValCtrl = TextEditingController(text: '0');
  //   String category = 'Revenue';
  //   String metricType = 'currency';
  //   String period = 'This Month';
  //   String priority = 'High';
  //
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     builder: (ctx) {
  //       return StatefulBuilder(
  //         builder: (ctx, setModalState) {
  //           return Container(
  //             padding: EdgeInsets.only(
  //               bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
  //               left: 20,
  //               right: 20,
  //               top: 16,
  //             ),
  //             decoration: const BoxDecoration(
  //               color: Colors.white,
  //               borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //               border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
  //             ),
  //             child: SingleChildScrollView(
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Center(
  //                     child: Container(
  //                       width: 44,
  //                       height: 4,
  //                       decoration: BoxDecoration(color: const Color(0xFF333A44), borderRadius: BorderRadius.circular(2)),
  //                     ),
  //                   ),
  //                   const SizedBox(height: 16),
  //                   const Row(
  //                     children: [
  //                       Icon(Icons.track_changes_rounded, color: Color(0xFFF472B6), size: 22),
  //                       SizedBox(width: 8),
  //                       Text(
  //                         'Create New Sales Target',
  //                         style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
  //                       ),
  //                     ],
  //                   ),
  //                   const SizedBox(height: 16),
  //                   _buildDarkInput('Target Title *', titleCtrl, 'e.g. October ERP Expansion Quota'),
  //                   const SizedBox(height: 12),
  //                   _buildDarkInput('Objective / Description', descCtrl, 'Key milestone, vertical focus, or deliverable...'),
  //                   const SizedBox(height: 12),
  //                   Row(
  //                     children: [
  //                       Expanded(
  //                         child: Column(
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             const Text('Category', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
  //                             const SizedBox(height: 6),
  //                             Container(
  //                               padding: const EdgeInsets.symmetric(horizontal: 10),
  //                               decoration: BoxDecoration(
  //                                 color: const Color(0xFF0F3966),
  //                                 borderRadius: BorderRadius.circular(10),
  //                                 border: Border.all(color: const Color(0xFFE2E8F0)),
  //                               ),
  //                               child: DropdownButtonHideUnderline(
  //                                 child: DropdownButton<String>(
  //                                   value: category,
  //                                   isExpanded: true,
  //                                   dropdownColor: Colors.white,
  //                                   style: const TextStyle(color: Colors.white, fontSize: 13),
  //                                   items: const [
  //                                     DropdownMenuItem(value: 'Revenue', child: Text('Revenue')),
  //                                     DropdownMenuItem(value: 'Deals', child: Text('Deals')),
  //                                     DropdownMenuItem(value: 'Field Visits', child: Text('Field Visits')),
  //                                     DropdownMenuItem(value: 'Collections', child: Text('Collections')),
  //                                     DropdownMenuItem(value: 'Leads', child: Text('Leads')),
  //                                   ],
  //                                   onChanged: (val) {
  //                                     if (val != null) {
  //                                       setModalState(() {
  //                                         category = val;
  //                                         if (val == 'Revenue' || val == 'Collections') {
  //                                           metricType = 'currency';
  //                                         } else {
  //                                           metricType = 'count';
  //                                         }
  //                                       });
  //                                     }
  //                                   },
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                       const SizedBox(width: 12),
  //                       Expanded(
  //                         child: Column(
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             const Text('Period', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
  //                             const SizedBox(height: 6),
  //                             Container(
  //                               padding: const EdgeInsets.symmetric(horizontal: 10),
  //                               decoration: BoxDecoration(
  //                                 color: const Color(0xFF0F3966),
  //                                 borderRadius: BorderRadius.circular(10),
  //                                 border: Border.all(color: const Color(0xFFE2E8F0)),
  //                               ),
  //                               child: DropdownButtonHideUnderline(
  //                                 child: DropdownButton<String>(
  //                                   value: period,
  //                                   isExpanded: true,
  //                                   dropdownColor: Colors.white,
  //                                   style: const TextStyle(color: Colors.white, fontSize: 13),
  //                                   items: const [
  //                                     DropdownMenuItem(value: 'This Month', child: Text('This Month')),
  //                                     DropdownMenuItem(value: 'This Quarter', child: Text('This Quarter')),
  //                                     DropdownMenuItem(value: 'Annual', child: Text('Annual')),
  //                                   ],
  //                                   onChanged: (val) {
  //                                     if (val != null) setModalState(() => period = val);
  //                                   },
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                   const SizedBox(height: 12),
  //                   Row(
  //                     children: [
  //                       Expanded(
  //                         child: _buildDarkInput(
  //                           'Target Goal (${metricType == 'currency' ? '₹' : 'Units'}) *',
  //                           targetValCtrl,
  //                           metricType == 'currency' ? '1500000' : '25',
  //                           keyboardType: TextInputType.number,
  //                         ),
  //                       ),
  //                       const SizedBox(width: 12),
  //                       Expanded(
  //                         child: _buildDarkInput(
  //                           'Starting Achieved',
  //                           currentValCtrl,
  //                           '0',
  //                           keyboardType: TextInputType.number,
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                   const SizedBox(height: 12),
  //                   Row(
  //                     children: [
  //                       Expanded(
  //                         child: Column(
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             const Text('Priority', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
  //                             const SizedBox(height: 6),
  //                             Container(
  //                               padding: const EdgeInsets.symmetric(horizontal: 10),
  //                               decoration: BoxDecoration(
  //                                 color: const Color(0xFF0F3966),
  //                                 borderRadius: BorderRadius.circular(10),
  //                                 border: Border.all(color: const Color(0xFFE2E8F0)),
  //                               ),
  //                               child: DropdownButtonHideUnderline(
  //                                 child: DropdownButton<String>(
  //                                   value: priority,
  //                                   isExpanded: true,
  //                                   dropdownColor: Colors.white,
  //                                   style: const TextStyle(color: Colors.white, fontSize: 13),
  //                                   items: const [
  //                                     DropdownMenuItem(value: 'High', child: Text('High Priority')),
  //                                     DropdownMenuItem(value: 'Medium', child: Text('Medium Priority')),
  //                                     DropdownMenuItem(value: 'Low', child: Text('Low Priority')),
  //                                   ],
  //                                   onChanged: (val) {
  //                                     if (val != null) setModalState(() => priority = val);
  //                                   },
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                   const SizedBox(height: 20),
  //                   SizedBox(
  //                     width: double.infinity,
  //                     height: 46,
  //                     child: ElevatedButton(
  //                       style: ElevatedButton.styleFrom(
  //                         backgroundColor: const Color(0xFFF472B6),
  //                         foregroundColor: Colors.white,
  //                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  //                       ),
  //                       onPressed: () {
  //                         if (titleCtrl.text.trim().isEmpty) {
  //                           ScaffoldMessenger.of(context).showSnackBar(
  //                             const SnackBar(content: Text('Please enter target title'), behavior: SnackBarBehavior.floating),
  //                           );
  //                           return;
  //                         }
  //                         final tVal = double.tryParse(targetValCtrl.text.trim());
  //                         if (tVal == null || tVal <= 0) {
  //                           ScaffoldMessenger.of(context).showSnackBar(
  //                             const SnackBar(content: Text('Please enter a valid positive target goal'), behavior: SnackBarBehavior.floating),
  //                           );
  //                           return;
  //                         }
  //                         final cVal = double.tryParse(currentValCtrl.text.trim()) ?? 0.0;
  //                         final now = DateTime.now();
  //                         final newTarget = {
  //                           'id': 'TGT-${now.millisecondsSinceEpoch % 10000}',
  //                           'title': titleCtrl.text.trim(),
  //                           'description': descCtrl.text.trim().isEmpty ? 'Sales performance target' : descCtrl.text.trim(),
  //                           'category': category,
  //                           'period': period,
  //                           'metricType': metricType,
  //                           'targetValue': tVal,
  //                           'currentValue': cVal,
  //                           'unit': metricType == 'currency' ? '₹' : (category == 'Deals' ? 'Deals' : 'Units'),
  //                           'deadline': '30-09-2026',
  //                           'status': cVal >= tVal ? 'Achieved' : (cVal / tVal >= 0.8 ? 'Ahead' : 'On Track'),
  //                           'priority': priority,
  //                           'history': <Map<String, dynamic>>[],
  //                         };
  //                         EmployeeDataService.addTarget(newTarget);
  //                         Navigator.pop(ctx);
  //                         ScaffoldMessenger.of(context).showSnackBar(
  //                           const SnackBar(
  //                             content: Text('New sales target created!'),
  //                             backgroundColor: Color(0xFF10B981),
  //                             behavior: SnackBarBehavior.floating,
  //                           ),
  //                         );
  //                       },
  //                       child: const Text('Save & Publish Target', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           );
  //         },
  //       );
  //     },
  //   );
  // }

  void _confirmDeleteTarget(BuildContext context, String id, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        title: const Text('Delete Target', style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete "$title"?', style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            onPressed: () {
              EmployeeDataService.deleteTarget(id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Target deleted'), behavior: SnackBarBehavior.floating),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  static Widget _buildDarkInput(String label, TextEditingController ctrl, String hint, {int maxLines = 1, TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF7C8DB5), fontSize: 12),
            filled: true,
            fillColor: const Color(0xFF0F3966),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFF472B6)),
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
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sales Targets & Goals',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              'Performance Quotas & Milestones',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
            ),
          ],
        ),
      ),
      // floatingActionButton: FloatingActionButton.extended(
      //   backgroundColor: const Color(0xFFF472B6),
      //   foregroundColor: Colors.white,
      //   icon: const Icon(Icons.add_rounded),
      //   label: const Text('New Target', style: TextStyle(fontWeight: FontWeight.bold)),
      //   onPressed: () => _openAddTargetModal(context),
      // ),
      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: EmployeeDataService.targetsNotifier,
        builder: (context, targets, _) {
          final query = _searchController.text.trim().toLowerCase();

          // Calculate Overall Stats for Selected Period
          final periodTargets = targets.where((t) {
            if (_selectedPeriod == 'All Periods') return true;
            return (t['period'] ?? '') == _selectedPeriod;
          }).toList();

          double totalRevenueTarget = 0;
          double totalRevenueAchieved = 0;
          int achievedCount = 0;

          for (final t in periodTargets) {
            final tVal = (t['targetValue'] as num?)?.toDouble() ?? 0.0;
            final cVal = (t['currentValue'] as num?)?.toDouble() ?? 0.0;
            if (t['category'] == 'Revenue') {
              totalRevenueTarget += tVal;
              totalRevenueAchieved += cVal;
            }
            if (cVal >= tVal) achievedCount++;
          }

          final overallRevenuePct = totalRevenueTarget > 0
              ? ((totalRevenueAchieved / totalRevenueTarget) * 100).clamp(0, 150)
              : 0.0;

          // Filter by search, period, and category
          final filtered = targets.where((t) {
            final matchesPeriod = _selectedPeriod == 'All Periods' || (t['period'] ?? '') == _selectedPeriod;
            final matchesCategory = _selectedCategory == 'All' || (t['category'] ?? '') == _selectedCategory;
            final title = (t['title'] ?? '').toString().toLowerCase();
            final desc = (t['description'] ?? '').toString().toLowerCase();
            final matchesQuery = query.isEmpty || title.contains(query) || desc.contains(query);
            return matchesPeriod && matchesCategory && matchesQuery;
          }).toList();

          return Column(
            children: [
              // Hero Performance Summary Card
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.white12, Color(0xFF261E2E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF472B6).withValues(alpha: 0.25)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 10, offset: const Offset(0, 3)),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Circular Gauge Badge
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 60,
                              height: 60,
                              child: CircularProgressIndicator(
                                value: (overallRevenuePct / 100).clamp(0.0, 1.0),
                                strokeWidth: 6,
                                backgroundColor: const Color(0xFF0F3966),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  overallRevenuePct >= 80 ? const Color(0xFF10B981) : const Color(0xFFF472B6),
                                ),
                              ),
                            ),
                            Text(
                              '${overallRevenuePct.toInt()}%',
                              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    _selectedPeriod.toUpperCase(),
                                    style: const TextStyle(color: Color(0xFFF472B6), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '$achievedCount / ${periodTargets.length} Achieved',
                                      style: const TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Overall Sales Quota Realized',
                                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${_formatNumber(totalRevenueAchieved, 'currency')} achieved of ${_formatNumber(totalRevenueTarget, 'currency')} target',
                                style: const TextStyle(color: Colors.black, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F3966),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.workspace_premium_rounded, size: 14, color: Color(0xFFFDE047)),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Incentive Bonus Tier 2 Active • 12 Days Remaining in Cycle',
                              style: TextStyle(fontSize: 11, color: Color(0xFFFDE047), fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Period Selector Tabs
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildPeriodTab('This Month'),
                    const SizedBox(width: 8),
                    _buildPeriodTab('This Quarter'),
                    const SizedBox(width: 8),
                    _buildPeriodTab('All Periods'),
                  ],
                ),
              ),

              // Search & Category Chips
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Search targets, quotas, milestones...',
                        hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF64748B), size: 18),
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildCategoryChip('All Categories', 'All'),
                          const SizedBox(width: 6),
                          _buildCategoryChip('Revenue', 'Revenue'),
                          const SizedBox(width: 6),
                          _buildCategoryChip('Deals', 'Deals'),
                          const SizedBox(width: 6),
                          _buildCategoryChip('Field Visits', 'Field Visits'),
                          const SizedBox(width: 6),
                          _buildCategoryChip('Collections', 'Collections'),
                          const SizedBox(width: 6),
                          _buildCategoryChip('Leads', 'Leads'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Target Cards List
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.track_changes_outlined, size: 48, color: const Color(0xFF64748B).withValues(alpha: 0.5)),
                            const SizedBox(height: 12),
                            const Text('No sales targets found for this selection', style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                        itemCount: filtered.length,
                        itemBuilder: (context, idx) {
                          final item = filtered[idx];
                          return _buildTargetCard(context, item);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPeriodTab(String period) {
    final isSelected = _selectedPeriod == period;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedPeriod = period),
        borderRadius: BorderRadius.circular(8),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFF472B6).withValues(alpha: 0.15) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? const Color(0xFFF472B6) : const Color(0xFFE2E8F0)),
          ),
          alignment: Alignment.center,
          child: Text(
            period,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? const Color(0xFFF472B6) : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String label, String value) {
    final isSelected = _selectedCategory == value;
    return InkWell(
      onTap: () => setState(() => _selectedCategory = value),
      borderRadius: BorderRadius.circular(6),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF472B6).withValues(alpha: 0.2) : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: isSelected ? const Color(0xFFF472B6) : const Color(0xFFE2E8F0)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? const Color(0xFFF472B6) : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildTargetCard(BuildContext context, Map<String, dynamic> item) {
    final id = (item['id'] ?? '').toString();
    final targetVal = ((item['targetValue'] as num?)?.toDouble() ?? 1.0);
    final currentVal = ((item['currentValue'] as num?)?.toDouble() ?? 0.0);
    final metricType = (item['metricType'] ?? 'currency').toString();
    final unit = item['unit'] ?? (metricType == 'currency' ? '₹' : 'Units');
    final progress = targetVal > 0 ? (currentVal / targetVal).clamp(0.0, 1.5) : 0.0;
    final pct = (progress * 100).toInt();
    final category = item['category'] ?? 'Sales';
    final priority = item['priority'] ?? 'Medium';
    final status = item['status'] ?? 'On Track';
    final deadline = item['deadline'] ?? '30-09-2026';
    final history = List<Map<String, dynamic>>.from(item['history'] ?? []);
    final isHistoryExpanded = _expandedHistory.contains(id);

    Color statusColor = const Color(0xFF2DD4BF);
    if (status == 'Achieved') statusColor = const Color(0xFF10B981);
    if (status == 'Ahead') statusColor = const Color(0xFF34D399);
    if (status == 'Needs Push') statusColor = const Color(0xFFF87171);

    Color progressColor = const Color(0xFF2DD4BF);
    if (progress >= 1.0) {
      progressColor = const Color(0xFF10B981);
    } else if (progress >= 0.75) {
      progressColor = const Color(0xFF34D399);
    } else if (progress < 0.5) {
      progressColor = const Color(0xFFF87171);
    }

    final gap = (targetVal - currentVal) > 0 ? (targetVal - currentVal) : 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: progress >= 1.0
              ? const Color(0xFF10B981).withValues(alpha: 0.35)
              : const Color(0xFFE2E8F0),
          width: progress >= 1.0 ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Category, Status, Priority, Menu
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF472B6).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  category,
                  style: const TextStyle(color: Color(0xFFF472B6), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
              const Spacer(),
              Text(
                '$priority Priority',
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, size: 18, color: Color(0xFF64748B)),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                onSelected: (val) {
                  if (val == 'log_progress') {
                    _openLogProgressModal(context, item);
                  } else if (val == 'delete') {
                    _confirmDeleteTarget(context, id, item['title'] ?? 'Target');
                  }
                },
                itemBuilder: (ctx) => const [
                  PopupMenuItem(
                    value: 'log_progress',
                    child: Row(
                      children: [
                        Icon(Icons.add_task_rounded, color: Color(0xFF10B981), size: 16),
                        SizedBox(width: 8),
                        Text('Log Progress', style: TextStyle(color: Color(0xFF0F172A), fontSize: 12)),
                      ],
                    ),
                  ),
                  PopupMenuDivider(height: 1),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 16),
                        SizedBox(width: 8),
                        Text('Delete Target', style: TextStyle(color: Color(0xFFEF4444), fontSize: 12)),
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
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 4),
          Text(
            item['description'] ?? '',
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.3),
          ),
          const SizedBox(height: 12),
          // Metric Values & Progress
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Achieved / Target Goal', style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        _formatNumber(currentVal, metricType),
                        style: TextStyle(color: progressColor, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        ' / ${_formatNumber(targetVal, metricType)} $unit',
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: progressColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$pct%',
                  style: TextStyle(color: progressColor, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: const Color(0xFF0F3966),
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                gap > 0
                    ? 'Gap: ${_formatNumber(gap, metricType)} $unit to reach target'
                    : '🎉 Target Goal 100% Achieved!',
                style: TextStyle(
                  fontSize: 11,
                  color: gap > 0 ? const Color(0xFF94A3B8) : const Color(0xFF10B981),
                  fontWeight: gap > 0 ? FontWeight.normal : FontWeight.bold,
                ),
              ),
              const Spacer(),
              const Icon(Icons.event_outlined, size: 12, color: Color(0xFF64748B)),
              const SizedBox(width: 4),
              Text('Due $deadline', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
            ],
          ),
          const Divider(color: Color(0xFFE2E8F0), height: 20),
          // Action row: Log Progress button & History Toggle
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.add_task_rounded, size: 16),
                  label: const Text('Log Progress', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  onPressed: () => _openLogProgressModal(context, item),
                ),
              ),
              if (history.isNotEmpty) ...[
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2DD4BF),
                    side: const BorderSide(color: Color(0xFF2DD4BF)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: Icon(
                    isHistoryExpanded ? Icons.expand_less_rounded : Icons.history_rounded,
                    size: 16,
                  ),
                  label: Text(
                    isHistoryExpanded ? 'Hide (${history.length})' : 'History (${history.length})',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  onPressed: () {
                    setState(() {
                      if (isHistoryExpanded) {
                        _expandedHistory.remove(id);
                      } else {
                        _expandedHistory.add(id);
                      }
                    });
                  },
                ),
              ],
            ],
          ),
          // Expanded History View
          if (isHistoryExpanded && history.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF0F3966),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Recent Progress Contributions:', style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  ...history.map((h) => Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
                            Text(
                              '+${_formatNumber(h['amount'] ?? 0, metricType)}',
                              style: const TextStyle(color: Color(0xFF10B981), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${h['note'] ?? ''} (${h['date'] ?? ''})',
                                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
