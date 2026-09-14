import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';

class PayrollPage extends StatefulWidget {
  const PayrollPage({super.key});

  @override
  State<PayrollPage> createState() => _PayrollPageState();
}

class _PayrollPageState extends State<PayrollPage> with SingleTickerProviderStateMixin {
  late AnimationController _refreshAnimationController;
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'All Run'; // 'All Run', 'Paid', 'Draft'
  bool _isRefreshing = false;

  // Active Payroll Records
  List<Map<String, dynamic>> _payrollRecords = [
    {
      'id': 'PAY-2026-001',
      'name': 'Harsh Vishwakarma',
      'empCode': 'NYX-2026-001',
      'division': 'Marketing',
      'gross': 10000.0,
      'deductions': 0.0,
      'net': 10000.0,
      'status': 'UNPAID', // 'UNPAID', 'PAID', 'DRAFT'
      'payPeriod': 'September 2026',
      'bankAccount': 'HDFC Bank •••• 4021',
      'pan': 'ABCDE1234F',
    },
  ];

  @override
  void initState() {
    super.initState();
    _refreshAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _loadPayrollFromApi();
  }

  @override
  void dispose() {
    _refreshAnimationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPayrollFromApi() async {
    try {
      final res = await ApiService.getPayroll();
      if (res != null && res['success'] == true) {
        final dynamic raw = res['data'] ?? res['payroll'];
        if (raw is List && raw.isNotEmpty) {
          setState(() {
            _payrollRecords = raw.map<Map<String, dynamic>>((item) {
              final gross = (item['gross'] ?? item['salary'] ?? 10000.0).toDouble();
              final ded = (item['deductions'] ?? 0.0).toDouble();
              return {
                'id': item['id'] ?? 'PAY-2026-001',
                'name': item['name'] ?? item['employeeName'] ?? 'Harsh Vishwakarma',
                'empCode': item['empCode'] ?? item['employeeCode'] ?? 'NYX-2026-001',
                'division': item['division'] ?? item['department'] ?? 'Marketing',
                'gross': gross,
                'deductions': ded,
                'net': gross - ded,
                'status': (item['status'] ?? 'UNPAID').toString().toUpperCase(),
                'payPeriod': item['payPeriod'] ?? 'September 2026',
                'bankAccount': item['bankAccount'] ?? 'HDFC Bank •••• 4021',
                'pan': item['pan'] ?? 'ABCDE1234F',
              };
            }).toList();
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    _refreshAnimationController.repeat();

    await _loadPayrollFromApi();
    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;
    _refreshAnimationController.stop();
    _refreshAnimationController.reset();

    setState(() => _isRefreshing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Payroll records synchronized successfully!'),
        backgroundColor: Color(0xFF005F60),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  // --- Modal: Process New Payroll ---
  void _openProcessPayrollModal() {
    final nameCtrl = TextEditingController(text: 'Harsh Vishwakarma');
    final codeCtrl = TextEditingController(text: 'NYX-2026-001');
    final divisionCtrl = TextEditingController(text: 'Marketing');
    final grossCtrl = TextEditingController(text: '10000');
    final deductionsCtrl = TextEditingController(text: '0');
    String statusValue = 'UNPAID';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            double gross = double.tryParse(grossCtrl.text) ?? 0.0;
            double deductions = double.tryParse(deductionsCtrl.text) ?? 0.0;
            double net = gross - deductions;

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: (MediaQuery.of(ctx).size.height - MediaQuery.of(ctx).viewInsets.bottom) * 0.85,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.monetization_on_outlined, color: Color(0xFF005F60), size: 22),
                              SizedBox(width: 8),
                              Text(
                                'Process Payroll Run',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF64748B)),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Calculate gross earnings, deductions, and finalize net pay disbursements.',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 18),

                      const Text('Employee Full Name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: nameCtrl,
                        decoration: InputDecoration(
                          hintText: 'e.g. Harsh Vishwakarma',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Employee Code', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: codeCtrl,
                                  decoration: InputDecoration(
                                    hintText: 'NYX-2026-001',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                                const Text('Division / Team', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: divisionCtrl,
                                  decoration: InputDecoration(
                                    hintText: 'Marketing',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Gross Salary (₹)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: grossCtrl,
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setModalState(() {}),
                                  decoration: InputDecoration(
                                    prefixText: '₹ ',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                                const Text('Deductions (₹)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: deductionsCtrl,
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setModalState(() {}),
                                  decoration: InputDecoration(
                                    prefixText: '₹ ',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      const Text('Disbursement Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: statusValue,
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(value: 'UNPAID', child: Text('UNPAID (Pending Disbursement)')),
                              DropdownMenuItem(value: 'PAID', child: Text('PAID (Processed & Credited)')),
                              DropdownMenuItem(value: 'DRAFT', child: Text('DRAFT (In Review)')),
                            ],
                            onChanged: (val) {
                              if (val != null) setModalState(() => statusValue = val);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Calculated Net Payout:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                            Text(
                              '₹ ${net < 0 ? 0 : net.toStringAsFixed(0)}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF005F60)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF005F60),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () {
                            final newRecord = {
                              'id': 'PAY-2026-00${_payrollRecords.length + 1}',
                              'name': nameCtrl.text.trim().isEmpty ? 'Employee' : nameCtrl.text.trim(),
                              'empCode': codeCtrl.text.trim().isEmpty ? 'NYX-2026-001' : codeCtrl.text.trim(),
                              'division': divisionCtrl.text.trim().isEmpty ? 'Marketing' : divisionCtrl.text.trim(),
                              'gross': gross,
                              'deductions': deductions,
                              'net': net < 0 ? 0.0 : net,
                              'status': statusValue,
                              'payPeriod': 'September 2026',
                              'bankAccount': 'HDFC Bank •••• 4021',
                              'pan': 'ABCDE1234F',
                            };
                            setState(() {
                              _payrollRecords.insert(0, newRecord);
                            });
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Payroll processed for ${newRecord['name']}!'),
                                backgroundColor: const Color(0xFF10B981),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: const Text('Confirm & Create Payroll Run', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- Modal: Detailed Payslip Breakdown ---
  void _openPayslipModal(Map<String, dynamic> record) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('NYXORA TECHNOLOGY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF005F60), letterSpacing: 1.1)),
                  const SizedBox(height: 2),
                  const Text('Salary Payslip', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF64748B)),
                onPressed: () => Navigator.pop(dialogCtx),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      _payslipInfoRow('Employee Name', record['name']),
                      _payslipInfoRow('Employee Code', record['empCode']),
                      _payslipInfoRow('Division', record['division']),
                      _payslipInfoRow('Pay Period', record['payPeriod']),
                      _payslipInfoRow('Bank Account', record['bankAccount']),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Earnings & Allowances', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                const SizedBox(height: 8),
                _payslipDetailLine('Basic Salary (50%)', '₹ ${(record['gross'] * 0.50).toStringAsFixed(0)}'),
                _payslipDetailLine('House Rent Allowance (HRA)', '₹ ${(record['gross'] * 0.30).toStringAsFixed(0)}'),
                _payslipDetailLine('Special Allowances', '₹ ${(record['gross'] * 0.20).toStringAsFixed(0)}'),
                const Divider(height: 16),
                _payslipDetailLine('Total Gross Earnings', '₹ ${record['gross'].toStringAsFixed(0)}', isBold: true),
                const SizedBox(height: 14),
                const Text('Deductions & Taxes', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                const SizedBox(height: 8),
                _payslipDetailLine('Provident Fund (PF)', '- ₹ 0'),
                _payslipDetailLine('Professional Tax & TDS', '- ₹ ${record['deductions'].toStringAsFixed(0)}', isRed: true),
                const Divider(height: 16),
                _payslipDetailLine('Total Deductions', '- ₹ ${record['deductions'].toStringAsFixed(0)}', isBold: true, isRed: true),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F4F1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF99D5C9)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('NET DISBURSED AMOUNT', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF005F60))),
                      Text(
                        '₹ ${record['net'].toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF005F60)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            OutlinedButton.icon(
              icon: const Icon(Icons.download_rounded, size: 16),
              label: const Text('Download PDF'),
              onPressed: () {
                Navigator.pop(dialogCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Downloading Payslip for ${record['name']}...'),
                    backgroundColor: const Color(0xFF005F60),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF005F60),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _payslipInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
        ],
      ),
    );
  }

  Widget _payslipDetailLine(String label, String value, {bool isBold = false, bool isRed = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: const Color(0xFF334155),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: isRed ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF005F60);
    const darkNavy = Color(0xFF0F3966);

    // Metrics calculation
    double totalNetPayout = 0;
    int inReviewDraft = 0;
    int headcount = _payrollRecords.length;

    for (var rec in _payrollRecords) {
      totalNetPayout += (rec['net'] as num);
      if (rec['status'] == 'DRAFT' || rec['status'] == 'UNPAID') {
        inReviewDraft++;
      }
    }

    // Filter cards
    final filteredList = _payrollRecords.where((item) {
      final q = _searchController.text.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          item['name'].toString().toLowerCase().contains(q) ||
          item['empCode'].toString().toLowerCase().contains(q);

      bool matchesFilter = true;
      if (_selectedFilter == 'Paid') {
        matchesFilter = item['status'] == 'PAID';
      } else if (_selectedFilter == 'Draft') {
        matchesFilter = item['status'] == 'DRAFT' || item['status'] == 'UNPAID';
      }

      return matchesSearch && matchesFilter;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: darkNavy,
        elevation: 1,
        title: const Text('Payroll Management', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Header Banner (Responsive layout avoiding RenderFlex overflow)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: teal,
                borderRadius: BorderRadius.circular(12),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 500;
                  final headerContent = Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.attach_money_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Payroll Command Center',
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${filteredList.length} active records',
                              style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.8)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );

                  final processButton = ElevatedButton.icon(
                    onPressed: _openProcessPayrollModal,
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 16, color: Color(0xFF005F60)),
                    label: const Text('Process Payroll', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF005F60))),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  );

                  if (isNarrow) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        headerContent,
                        const SizedBox(height: 14),
                        processButton,
                      ],
                    );
                  }

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: headerContent),
                      const SizedBox(width: 12),
                      processButton,
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // 2. Metrics Cards Row (Matching exact 3 cards from screenshot)
            LayoutBuilder(
              builder: (context, constraints) {
                double cardWidth = constraints.maxWidth < 650 ? double.infinity : (constraints.maxWidth - 24) / 3;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: _buildMetricCard(
                        'TOTAL NET PAYOUT',
                        '₹ ${totalNetPayout.toStringAsFixed(0)}',
                        Icons.attach_money_rounded,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _buildMetricCard(
                        'IN REVIEW (DRAFT)',
                        '$inReviewDraft',
                        Icons.description_outlined,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _buildMetricCard(
                        'HEADCOUNT',
                        '$headcount',
                        Icons.people_outline_rounded,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // 3. Filter Bar (Pills: All Run, Paid, Draft, Refresh, and Search input)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _filterPill('All Run'),
                    const SizedBox(width: 8),
                    _filterPill('Paid'),
                    const SizedBox(width: 8),
                    _filterPill('Draft'),
                    const Spacer(),
                    InkWell(
                      onTap: _isRefreshing ? null : _handleRefresh,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: RotationTransition(
                          turns: _refreshAnimationController,
                          child: const Icon(Icons.refresh_rounded, size: 18, color: Color(0xFF334155)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search employee...',
                      hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                      prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF94A3B8)),
                      contentPadding: EdgeInsets.zero,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 4. Payroll Cards Grid / List (Matching screenshot card layout)
            if (filteredList.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: const [
                    Icon(Icons.receipt_long_outlined, size: 48, color: Color(0xFFCBD5E1)),
                    SizedBox(height: 12),
                    Text('No payroll records found.', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                  ],
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  double cardWidth = constraints.maxWidth < 650 ? double.infinity : (constraints.maxWidth - 16) / 2;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: filteredList.map((record) {
                      return SizedBox(
                        width: cardWidth,
                        child: _buildPayrollCard(record),
                      );
                    }).toList(),
                  );
                },
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // --- Filter Pill Widget ---
  Widget _filterPill(String title) {
    bool isSelected = _selectedFilter == title;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = title),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF005F60) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? const Color(0xFF005F60) : const Color(0xFFCBD5E1)),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }

  // --- Metric Card Widget (Matching screenshot) ---
  Widget _buildMetricCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F4F1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF005F60), size: 22),
          ),
        ],
      ),
    );
  }

  // --- Payroll Card (Exact match to screenshot) ---
  Widget _buildPayrollCard(Map<String, dynamic> record) {
    String status = record['status'] ?? 'UNPAID';
    Color badgeBg;
    Color badgeFg;

    if (status == 'PAID') {
      badgeBg = const Color(0xFFDCFCE7);
      badgeFg = const Color(0xFF15803D);
    } else if (status == 'DRAFT') {
      badgeBg = const Color(0xFFFEF3C7);
      badgeFg = const Color(0xFFB45309);
    } else {
      badgeBg = const Color(0xFFFFE4E6);
      badgeFg = const Color(0xFFBE123C);
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Employee Info & 3-dots Menu
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F7F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        record['name'].isNotEmpty ? record['name'][0] : 'H',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF005F60)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record['name'],
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${record['empCode']} • ${record['division']}',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, size: 20, color: Color(0xFF64748B)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                onSelected: (action) {
                  if (action == 'view_payslip') {
                    _openPayslipModal(record);
                  } else if (action == 'toggle_paid') {
                    setState(() {
                      record['status'] = record['status'] == 'PAID' ? 'UNPAID' : 'PAID';
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${record['name']} marked as ${record['status']}!'),
                        backgroundColor: const Color(0xFF005F60),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(
                    value: 'view_payslip',
                    child: Row(
                      children: [
                        Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF005F60)),
                        SizedBox(width: 8),
                        Text('View Payslip Breakdown', style: TextStyle(fontSize: 12.5)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'toggle_paid',
                    child: Row(
                      children: [
                        Icon(record['status'] == 'PAID' ? Icons.undo_rounded : Icons.check_circle_outline_rounded, size: 16, color: Color(0xFF16A34A)),
                        const SizedBox(width: 8),
                        Text(record['status'] == 'PAID' ? 'Mark as Unpaid' : 'Mark as Paid', style: const TextStyle(fontSize: 12.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 2. Gross & Deductions Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('GROSS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, letterSpacing: 0.6, color: Color(0xFF64748B))),
                    const SizedBox(height: 3),
                    Text(
                      '₹${(record['gross'] as num).toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DEDUCTIONS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, letterSpacing: 0.6, color: Color(0xFF64748B))),
                    const SizedBox(height: 3),
                    Text(
                      '-₹${(record['deductions'] as num).toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFDC2626)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 3. Status Badge & Net Amount
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5, color: badgeFg),
                ),
              ),
              Text(
                '₹${(record['net'] as num).toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF005F60)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
