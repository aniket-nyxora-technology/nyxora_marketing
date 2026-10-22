import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../attendance_service.dart';
import '../attendance_widget.dart';

class AttendanceDetailPage extends StatefulWidget {
  const AttendanceDetailPage({super.key});

  @override
  State<AttendanceDetailPage> createState() => _AttendanceDetailPageState();
}

class _AttendanceDetailPageState extends State<AttendanceDetailPage> {
  final AttendanceService _attendanceService = AttendanceService();

  // Calendar & Leave Balance State
  int _selectedMonthIndex = DateTime.now().month - 1; // 0-indexed
  int _selectedYear = DateTime.now().year;
  DateTime _selectedCalendarDate = DateTime.now();
  int clBalance = 12;
  int slBalance = 10;
  int elBalance = 15;
  int plBalance = 0;
  int lwpBalance = 0;
  int maxCarryLimit = 2;
  final Map<DateTime, String> _appliedLeaves = {};
  final List<Map<String, dynamic>> _leaveApplicationsHistory = [];

  // Historical Daily Attendance Logs Map: Key = "YYYY-MM-DD"
  final Map<String, Map<String, dynamic>> _dailyAttendanceLogs = {};

  final List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  final List<int> _years = [2024, 2025, 2026, 2027];

  @override
  void initState() {
    super.initState();
    _attendanceService.addListener(_onAttendanceServiceUpdated);
    _loadSavedData();
    _attendanceService.syncAttendanceWithServer();
  }

  void _onAttendanceServiceUpdated() {
    if (!mounted) return;
    _syncTodayAttendanceLog();
    _saveLeaveData();
    setState(() {});
  }

  void _syncTodayAttendanceLog() {
    // Sync all attendance records from AttendanceService
    _dailyAttendanceLogs.clear();
    _dailyAttendanceLogs.addAll(_attendanceService.dailyLogs);

    final todayKey = AttendanceService.getTodayDateStr();
    final isPunchedIn = _attendanceService.isPunchedIn;
    final isCompleted = _attendanceService.isShiftCompletedLocked;
    final serviceTodayLog = _attendanceService.dailyLogs[todayKey];

    if (isCompleted) {
      final existing = _dailyAttendanceLogs[todayKey] ?? {};
      final serviceStatus =
          serviceTodayLog?['status'] ?? existing['status'] ?? 'HALF-DAY';
      final servicePunchIn =
          serviceTodayLog?['punchIn'] ??
          existing['punchIn'] ??
          _attendanceService.punchInFormattedTime;
      final servicePunchOut =
          serviceTodayLog?['punchOut'] ??
          existing['punchOut'] ??
          '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}';
      final serviceDuration =
          serviceTodayLog?['duration'] ?? existing['duration'] ?? '--';
      final serviceRemarks =
          serviceTodayLog?['remarks'] ??
          existing['remarks'] ??
          (serviceStatus == 'HALF-DAY'
              ? 'Half-day shift (Under 9 hours working duration)'
              : 'Full-day shift completed (9+ hours)');

      _dailyAttendanceLogs[todayKey] = {
        'date': todayKey,
        'status': serviceStatus,
        'punchIn': servicePunchIn,
        'punchOut': servicePunchOut,
        'duration': serviceDuration,
        'location':
            serviceTodayLog?['location'] ?? _attendanceService.currentAddress,
        'attendanceType': 'Face Scan • Biometric',
        'geofence': 'Inside HQ Geofence (120m)',
        'remarks': serviceRemarks,
      };
    } else if (isPunchedIn) {
      _dailyAttendanceLogs[todayKey] = {
        'date': todayKey,
        'status': 'PUNCHED-IN',
        'punchIn': _attendanceService.punchInFormattedTime,
        'punchOut': '--:--',
        'duration': _attendanceService.currentShiftDuration,
        'location': _attendanceService.currentAddress,
        'attendanceType': 'Face Scan • Biometric',
        'geofence': 'Inside HQ Geofence (120m)',
        'remarks': 'Shift in progress (Clock Running)',
      };
    }
  }

  // --- Persistent Storage (100% Offline-First) ---
  Future<void> _loadSavedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Leave Balances
      final savedCl = prefs.getInt('sales_flow_cl_balance');
      final savedPl = prefs.getInt('sales_flow_pl_balance');
      final savedSl = prefs.getInt('sales_flow_sl_balance');
      final savedEl = prefs.getInt('sales_flow_el_balance');
      final savedLwp = prefs.getInt('sales_flow_lwp_balance');
      final savedMaxCarry = prefs.getInt('sales_flow_max_carry_limit');

      // Applied Leaves Map
      final savedLeavesJson = prefs.getString('sales_flow_applied_leaves_map');
      if (savedLeavesJson != null && savedLeavesJson.isNotEmpty) {
        final decoded = jsonDecode(savedLeavesJson) as Map<String, dynamic>;
        _appliedLeaves.clear();
        decoded.forEach((key, val) {
          final parts = key.split('-');
          if (parts.length == 3) {
            final y = int.tryParse(parts[0]);
            final m = int.tryParse(parts[1]);
            final d = int.tryParse(parts[2]);
            if (y != null && m != null && d != null) {
              _appliedLeaves[DateTime(y, m, d)] = val.toString();
            }
          }
        });
      }

      // Applied Leaves History
      final savedHistoryJson = prefs.getString(
        'sales_flow_applied_leaves_history',
      );
      if (savedHistoryJson != null && savedHistoryJson.isNotEmpty) {
        final decodedHistory = jsonDecode(savedHistoryJson) as List;
        _leaveApplicationsHistory.clear();
        for (var item in decodedHistory) {
          _leaveApplicationsHistory.add(Map<String, dynamic>.from(item as Map));
        }
      }

      // Daily Attendance Logs - Use only live API data from AttendanceService
      _dailyAttendanceLogs.clear();
      _attendanceService.dailyLogs.forEach((key, val) {
        _dailyAttendanceLogs[key] = Map<String, dynamic>.from(val);
      });

      _syncTodayAttendanceLog();

      if (mounted) {
        setState(() {
          if (savedCl != null) clBalance = savedCl;
          if (savedPl != null) plBalance = savedPl;
          if (savedSl != null) slBalance = savedSl;
          if (savedEl != null) elBalance = savedEl;
          if (savedLwp != null) lwpBalance = savedLwp;
          if (savedMaxCarry != null) maxCarryLimit = savedMaxCarry;
        });
      }
    } catch (e) {
      debugPrint('Error loading attendance saved data: $e');
    }
  }

  Future<void> _saveLeaveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('sales_flow_cl_balance', clBalance);
      await prefs.setInt('sales_flow_pl_balance', plBalance);
      await prefs.setInt('sales_flow_sl_balance', slBalance);
      await prefs.setInt('sales_flow_el_balance', elBalance);
      await prefs.setInt('sales_flow_lwp_balance', lwpBalance);
      await prefs.setInt('sales_flow_max_carry_limit', maxCarryLimit);

      // Serialize _appliedLeaves map
      final Map<String, String> leavesMap = {};
      _appliedLeaves.forEach((dt, leaveType) {
        final key =
            '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
        leavesMap[key] = leaveType;
      });
      await prefs.setString(
        'sales_flow_applied_leaves_map',
        jsonEncode(leavesMap),
      );

      // Serialize history
      await prefs.setString(
        'sales_flow_applied_leaves_history',
        jsonEncode(_leaveApplicationsHistory),
      );

      // Not saving daily logs to SharedPreferences - always use live API data
    } catch (e) {
      debugPrint('Error saving leave data: $e');
    }
  }

  @override
  void dispose() {
    _attendanceService.removeListener(_onAttendanceServiceUpdated);
    super.dispose();
  }

  // --- Apply Leave Bottom Sheet (with CL / PL / SL & Quotas) ---
  void _showApplyLeaveBottomSheet(BuildContext context) {
    String selectedLeaveType = 'Casual Leave (CL)';
    final TextEditingController reasonController = TextEditingController();
    DateTime? singleDate = DateTime.now();
    DateTime? fromDate;
    DateTime? toDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: Color(0xFFE2E8F0)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              bool isPaidLeave = selectedLeaveType == 'Paid Leave (PL)';
              bool isSickLeave = selectedLeaveType == 'Sick Leave (SL)';
              bool isEarnedLeave = selectedLeaveType == 'Earned Leave (EL)';
              bool isUnpaidLeave = selectedLeaveType == 'Unpaid Leave (LWP)';

              int daysCalculated = 1;
              if (isPaidLeave && fromDate != null && toDate != null) {
                daysCalculated = toDate!.difference(fromDate!).inDays + 1;
                if (daysCalculated < 1) daysCalculated = 1;
              }

              return ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight:
                      (MediaQuery.of(context).size.height -
                          MediaQuery.of(sheetContext).viewInsets.bottom) *
                      0.88,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handle bar
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFF374151),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Flexible(
                            child: Text(
                              'Apply for Leave',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Color(0xFF64748B),
                              size: 20,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => Navigator.pop(sheetContext),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Policy Notice Banner
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFF59E0B)
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Color(0xFFD97706),
                              size: 18,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Leave Policy: CL is strictly for 1-day emergencies before midnight. PL requires advance notice. Max carry limit is 2 days.',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF92400E),
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Your Leave Balances Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Your Leave Balances (In Days)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Upper Row: 3 Cards (Casual, Sick, Earned)
                      Row(
                        children: [
                          Expanded(
                            child: _leaveQuotaCard(
                              title: 'Casual (CL)',
                              count: '$clBalance',
                              countColor: const Color(0xFF2DD4BF),
                              isSelected:
                                  selectedLeaveType == 'Casual Leave (CL)',
                              onTap: () {
                                setModalState(() {
                                  selectedLeaveType = 'Casual Leave (CL)';
                                  singleDate = DateTime.now();
                                  fromDate = null;
                                  toDate = null;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _leaveQuotaCard(
                              title: 'Sick (SL)',
                              count: '$slBalance',
                              countColor: const Color(0xFFA855F7),
                              isSelected:
                                  selectedLeaveType == 'Sick Leave (SL)',
                              onTap: () {
                                setModalState(() {
                                  selectedLeaveType = 'Sick Leave (SL)';
                                  singleDate = DateTime.now();
                                  fromDate = null;
                                  toDate = null;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _leaveQuotaCard(
                              title: 'Earned (EL)',
                              count: '$elBalance',
                              countColor: const Color(0xFF10B981),
                              isSelected:
                                  selectedLeaveType == 'Earned Leave (EL)',
                              onTap: () {
                                setModalState(() {
                                  selectedLeaveType = 'Earned Leave (EL)';
                                  singleDate = DateTime.now();
                                  fromDate = null;
                                  toDate = null;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Lower Row: 2 Leaves (Paid, Unpaid) + 1 Max Carry Limit Card
                      Row(
                        children: [
                          Expanded(
                            child: _leaveQuotaCard(
                              title: 'Paid (PL)',
                              count: '$plBalance',
                              countColor: const Color(0xFFF59E0B),
                              isSelected:
                                  selectedLeaveType == 'Paid Leave (PL)',
                              onTap: () {
                                setModalState(() {
                                  selectedLeaveType = 'Paid Leave (PL)';
                                  fromDate = DateTime.now().add(
                                    const Duration(days: 14),
                                  );
                                  toDate = DateTime.now().add(
                                    const Duration(days: 15),
                                  );
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _leaveQuotaCard(
                              title: 'Unpaid (LWP)',
                              count: '$lwpBalance',
                              countColor: const Color(0xFFFB7185),
                              isSelected:
                                  selectedLeaveType == 'Unpaid Leave (LWP)',
                              onTap: () {
                                setModalState(() {
                                  selectedLeaveType = 'Unpaid Leave (LWP)';
                                  singleDate = DateTime.now();
                                  fromDate = null;
                                  toDate = null;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _leaveQuotaCard(
                              title: 'Max Carry Limit',
                              count: '$maxCarryLimit',
                              countColor: const Color(0xFF06B6D4),
                              isLimit: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      const Text(
                        'Select Leave Type',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedLeaveType,
                            isExpanded: true,
                            dropdownColor: Colors.white,
                            style: const TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            items:
                                [
                                      'Casual Leave (CL)',
                                      'Sick Leave (SL)',
                                      'Earned Leave (EL)',
                                      'Paid Leave (PL)',
                                      'Unpaid Leave (LWP)',
                                    ]
                                    .map(
                                      (type) => DropdownMenuItem(
                                        value: type,
                                        child: Text(type),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() {
                                  selectedLeaveType = val;
                                  singleDate = DateTime.now();
                                  fromDate = null;
                                  toDate = null;
                                });
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Single Date Picker for CL / SL
                      if (!isPaidLeave) ...[
                        Text(
                          isSickLeave
                              ? 'Select Date for Sick Leave'
                              : (isEarnedLeave
                                    ? 'Select Date for Earned Leave (EL)'
                                    : (isUnpaidLeave
                                          ? 'Select Date for Unpaid Leave (LWP)'
                                          : 'Select Date (1-Day Emergency CL before midnight)')),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFE2E8F0)),
                              padding: const EdgeInsets.symmetric(
                                vertical: 13,
                                horizontal: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () async {
                              DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: singleDate ?? DateTime.now(),
                                firstDate: DateTime.now().subtract(
                                  const Duration(days: 1),
                                ),
                                lastDate: DateTime(2027),
                                builder: (ctx, child) => Theme(
                                  data: Theme.of(ctx).copyWith(
                                    colorScheme: const ColorScheme.light(
                                      primary: Color(0xFF3B82F6),
                                      onPrimary: Colors.white,
                                      surface: Colors.white,
                                      onSurface: Color(0xFF0F172A),
                                    ),
                                  ),
                                  child: child!,
                                ),
                              );
                              if (picked != null) {
                                setModalState(() => singleDate = picked);
                              }
                            },
                            icon: const Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                              color: Color(0xFF2DD4BF),
                            ),
                            label: Text(
                              singleDate == null
                                  ? 'Select Single Date'
                                  : '${singleDate!.day.toString().padLeft(2, '0')}/${singleDate!.month.toString().padLeft(2, '0')}/${singleDate!.year}',
                              style: const TextStyle(
                                color: Color(0xFF0F172A),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ] else ...[
                        // Range Pickers for PL
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'From Date (PL)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Color(0xFFE2E8F0),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onPressed: () async {
                                      DateTime? picked = await showDatePicker(
                                        context: context,
                                        initialDate:
                                            fromDate ??
                                            DateTime.now().add(
                                              const Duration(days: 14),
                                            ),
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime(2027),
                                        builder: (ctx, child) => Theme(
                                          data: Theme.of(ctx).copyWith(
                                            colorScheme:
                                                const ColorScheme.light(
                                                  primary: Color(0xFF3B82F6),
                                                  onPrimary: Colors.white,
                                                  surface: Colors.white,
                                                  onSurface: Color(0xFF0F172A),
                                                ),
                                          ),
                                          child: child!,
                                        ),
                                      );
                                      if (picked != null) {
                                        setModalState(() {
                                          fromDate = picked;
                                          if (toDate != null &&
                                              toDate!.isBefore(fromDate!)) {
                                            toDate = fromDate;
                                          }
                                        });
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.calendar_today_rounded,
                                      size: 14,
                                      color: Color(0xFF10B981),
                                    ),
                                    label: Text(
                                      fromDate == null
                                          ? 'Start Date'
                                          : '${fromDate!.day.toString().padLeft(2, '0')}/${fromDate!.month.toString().padLeft(2, '0')}/${fromDate!.year}',
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'To Date (PL)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Color(0xFFE2E8F0),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onPressed: () async {
                                      DateTime? picked = await showDatePicker(
                                        context: context,
                                        initialDate:
                                            toDate ??
                                            (fromDate ??
                                                DateTime.now().add(
                                                  const Duration(days: 15),
                                                )),
                                        firstDate: fromDate ?? DateTime.now(),
                                        lastDate: DateTime(2027),
                                        builder: (ctx, child) => Theme(
                                          data: Theme.of(ctx).copyWith(
                                            colorScheme:
                                                const ColorScheme.light(
                                                  primary: Color(0xFF3B82F6),
                                                  onPrimary: Colors.white,
                                                  surface: Colors.white,
                                                  onSurface: Color(0xFF0F172A),
                                                ),
                                          ),
                                          child: child!,
                                        ),
                                      );
                                      if (picked != null) {
                                        setModalState(() => toDate = picked);
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.calendar_today_rounded,
                                      size: 14,
                                      color: Color(0xFF10B981),
                                    ),
                                    label: Text(
                                      toDate == null
                                          ? 'End Date'
                                          : '${toDate!.day.toString().padLeft(2, '0')}/${toDate!.month.toString().padLeft(2, '0')}/${toDate!.year}',
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (fromDate != null && toDate != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Total Duration: $daysCalculated Days (Requires $daysCalculated PL)',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF10B981),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],

                      const SizedBox(height: 18),
                      const Text.rich(
                        TextSpan(
                          text: 'Reason / Description ',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                          children: [
                            TextSpan(
                              text: '*',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: reasonController,
                        maxLines: 2,
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 13,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Enter reason for leave...',
                          hintStyle: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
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
                              color: Color(0xFF3B82F6),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () {
                            if (reasonController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please enter a reason for your leave.',
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            if (!isPaidLeave && singleDate == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please select the leave date!',
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            if (isPaidLeave &&
                                (fromDate == null || toDate == null)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please select both From and To dates for PL!',
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }

                            String dateRangeStr = '';
                            int daysDeducted = 1;

                            if (selectedLeaveType.contains('Casual')) {
                              if (clBalance <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Insufficient CL balance!'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }
                              clBalance -= 1;
                              DateTime d = DateTime(
                                singleDate!.year,
                                singleDate!.month,
                                singleDate!.day,
                              );
                              _appliedLeaves[d] = 'CL';
                              final dateKey =
                                  '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                              dateRangeStr =
                                  '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
                              _dailyAttendanceLogs[dateKey] = {
                                'status': 'ON LEAVE (CL)',
                                'punchIn': '--:--',
                                'punchOut': '--:--',
                                'duration': 'Casual Leave',
                                'location': 'Home / Personal',
                                'attendanceType': 'Leave Portal â€¢ Approved',
                                'geofence': 'Not Applicable',
                                'remarks': reasonController.text.trim().isEmpty
                                    ? 'Personal Emergency'
                                    : reasonController.text.trim(),
                              };
                            } else if (selectedLeaveType.contains('Sick')) {
                              if (slBalance <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Insufficient Sick Leave balance!',
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }
                              slBalance -= 1;
                              DateTime d = DateTime(
                                singleDate!.year,
                                singleDate!.month,
                                singleDate!.day,
                              );
                              _appliedLeaves[d] = 'SL';
                              final dateKey =
                                  '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                              dateRangeStr =
                                  '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
                              _dailyAttendanceLogs[dateKey] = {
                                'status': 'ON LEAVE (SL)',
                                'punchIn': '--:--',
                                'punchOut': '--:--',
                                'duration': 'Sick Leave',
                                'location': 'Medical Recovery',
                                'attendanceType': 'Leave Portal â€¢ Approved',
                                'geofence': 'Not Applicable',
                                'remarks': reasonController.text.trim().isEmpty
                                    ? 'Medical Leave'
                                    : reasonController.text.trim(),
                              };
                            } else if (selectedLeaveType.contains('Earned')) {
                              if (elBalance <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Insufficient Earned Leave balance!',
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }
                              elBalance -= 1;
                              DateTime d = DateTime(
                                singleDate!.year,
                                singleDate!.month,
                                singleDate!.day,
                              );
                              _appliedLeaves[d] = 'EL';
                              final dateKey =
                                  '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                              dateRangeStr =
                                  '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
                              _dailyAttendanceLogs[dateKey] = {
                                'status': 'ON LEAVE (EL)',
                                'punchIn': '--:--',
                                'punchOut': '--:--',
                                'duration': 'Earned Leave',
                                'location': 'Home / Planned',
                                'attendanceType': 'Leave Portal • Approved',
                                'geofence': 'Not Applicable',
                                'remarks': reasonController.text.trim().isEmpty
                                    ? 'Earned Leave'
                                    : reasonController.text.trim(),
                              };
                            } else if (selectedLeaveType.contains('Paid')) {
                              int diffDays =
                                  toDate!.difference(fromDate!).inDays + 1;
                              if (diffDays < 1) diffDays = 1;
                              if (plBalance < diffDays) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Insufficient PL balance! Required: $diffDays, Left: $plBalance',
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }
                              plBalance -= diffDays;
                              daysDeducted = diffDays;
                              for (int i = 0; i < diffDays; i++) {
                                DateTime d = fromDate!.add(Duration(days: i));
                                DateTime normalized = DateTime(
                                  d.year,
                                  d.month,
                                  d.day,
                                );
                                _appliedLeaves[normalized] = 'PL';
                                final dateKey =
                                    '${normalized.year}-${normalized.month.toString().padLeft(2, '0')}-${normalized.day.toString().padLeft(2, '0')}';
                                _dailyAttendanceLogs[dateKey] = {
                                  'status': 'ON LEAVE (PL)',
                                  'punchIn': '--:--',
                                  'punchOut': '--:--',
                                  'duration':
                                      'Paid Leave ($diffDays Days Range)',
                                  'location': 'Annual Vacation / Planned',
                                  'attendanceType': 'Leave Portal • Approved',
                                  'geofence': 'Not Applicable',
                                  'remarks':
                                      reasonController.text.trim().isEmpty
                                      ? 'Planned Annual Leave'
                                      : reasonController.text.trim(),
                                };
                              }
                              dateRangeStr =
                                  '${fromDate!.day}/${fromDate!.month} - ${toDate!.day}/${toDate!.month}/${toDate!.year}';
                            } else if (selectedLeaveType.contains('Unpaid')) {
                              lwpBalance += 1;
                              DateTime d = DateTime(
                                singleDate!.year,
                                singleDate!.month,
                                singleDate!.day,
                              );
                              _appliedLeaves[d] = 'LWP';
                              final dateKey =
                                  '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                              dateRangeStr =
                                  '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
                              _dailyAttendanceLogs[dateKey] = {
                                'status': 'ON LEAVE (LWP)',
                                'punchIn': '--:--',
                                'punchOut': '--:--',
                                'duration': 'Unpaid Leave (LWP)',
                                'location': 'Excused Leave',
                                'attendanceType': 'Leave Portal • Approved',
                                'geofence': 'Not Applicable',
                                'remarks': reasonController.text.trim().isEmpty
                                    ? 'Unpaid Leave (LWP)'
                                    : reasonController.text.trim(),
                              };
                            }

                            // Add to history
                            final reasonText = reasonController.text.trim();
                            _leaveApplicationsHistory.insert(0, {
                              'type': selectedLeaveType,
                              'dateRange': dateRangeStr,
                              'days': daysDeducted,
                              'reason': reasonText.isEmpty
                                  ? 'Personal emergency'
                                  : reasonText,
                              'status': 'Approved by Manager',
                              'appliedOn':
                                  '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                            });

                            _saveLeaveData();
                            setState(() {});

                            Navigator.pop(sheetContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: Color(0xFF10B981),
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '$selectedLeaveType marked on calendar & sent to Manager!',
                                      ),
                                    ),
                                  ],
                                ),
                                backgroundColor: Colors.white,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: const BorderSide(
                                    color: Color(0xFFE2E8F0),
                                  ),
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'Submit to Manager',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Attendance & Leave Calendar',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Monthly Calendar, Shift Logs & Leave Requests',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
            ),
          ],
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
      body: _buildCalendarTab(),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: const Color(0xFF3B82F6).withValues(alpha: 0.5),
          ),
        ),
        icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
        label: const Text(
          'Apply for Leave',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13.5,
            letterSpacing: 0.3,
          ),
        ),
        onPressed: () => _showApplyLeaveBottomSheet(context),
      ),
    );
  }

  // ==================== 2. MY LEAVE & CALENDAR TAB ====================
  Widget _buildCalendarTab() {
    int daysInMonth = DateUtils.getDaysInMonth(
      _selectedYear,
      _selectedMonthIndex + 1,
    );
    DateTime firstDayOfMonth = DateTime(
      _selectedYear,
      _selectedMonthIndex + 1,
      1,
    );
    int startingWeekdayOffset =
        firstDayOfMonth.weekday - 1; // 1 = Monday -> offset 0

    final now = DateTime.now();
    final isSelectedDateToday =
        _selectedCalendarDate.year == now.year &&
        _selectedCalendarDate.month == now.month &&
        _selectedCalendarDate.day == now.day;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. SABSE TOP: Today's Live Shift Wala Card
          _buildTodayLiveShiftCard(),
          const SizedBox(height: 22),

          // 2. FIR: Attendance Calendar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Attendance Calendar',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _selectedMonthIndex,
                        dropdownColor: Colors.white,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: Color(0xFF64748B),
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                        items: List.generate(12, (index) {
                          return DropdownMenuItem<int>(
                            value: index,
                            child: Text(_months[index]),
                          );
                        }),
                        onChanged: (int? newIndex) {
                          if (newIndex != null) {
                            setState(() {
                              _selectedMonthIndex = newIndex;
                              _selectedCalendarDate = DateTime(
                                _selectedYear,
                                newIndex + 1,
                                1,
                              );
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _selectedYear,
                        dropdownColor: Colors.white,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: Color(0xFF64748B),
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                        items: _years.map((int year) {
                          return DropdownMenuItem<int>(
                            value: year,
                            child: Text('$year'),
                          );
                        }).toList(),
                        onChanged: (int? newYear) {
                          if (newYear != null) {
                            setState(() {
                              _selectedYear = newYear;
                              _selectedCalendarDate = DateTime(
                                newYear,
                                _selectedMonthIndex + 1,
                                1,
                              );
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 4. 7-Column Calendar Grid (Interactive Tappable Days)
          Container(
            padding: const EdgeInsets.all(14),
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
                      .map(
                        (day) => Text(
                          day,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                const Divider(color: Color(0xFFE2E8F0), height: 1),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: daysInMonth + startingWeekdayOffset,
                  itemBuilder: (context, index) {
                    if (index < startingWeekdayOffset) {
                      return const SizedBox.shrink();
                    }

                    int day = index - startingWeekdayOffset + 1;
                    DateTime currentDate = DateTime(
                      _selectedYear,
                      _selectedMonthIndex + 1,
                      day,
                    );
                    final dateKey =
                        '${currentDate.year}-${currentDate.month.toString().padLeft(2, '0')}-${currentDate.day.toString().padLeft(2, '0')}';

                    final isSelected =
                        currentDate.year == _selectedCalendarDate.year &&
                        currentDate.month == _selectedCalendarDate.month &&
                        currentDate.day == _selectedCalendarDate.day;

                    final now = DateTime.now();
                    final isToday =
                        currentDate.year == now.year &&
                        currentDate.month == now.month &&
                        currentDate.day == now.day;

                    String? leaveType = _appliedLeaves[currentDate];
                    final dateLog = _dailyAttendanceLogs[dateKey];

                    Color statusColor = const Color(0xFF10B981);
                    String labelText = '$day';

                    if (isToday &&
                        (_attendanceService.isPunchedIn ||
                            _attendanceService.isShiftCompletedLocked)) {
                      if (_attendanceService.isPunchedIn) {
                        statusColor = const Color(0xFF2DD4BF);
                        labelText = '$day\nIN';
                      } else {
                        final todayStatus =
                            dateLog?['status'] ??
                            _attendanceService.dailyLogs[dateKey]?['status'] ??
                            'HALF-DAY';
                        if (todayStatus == 'HALF-DAY') {
                          statusColor = const Color(0xFFF59E0B);
                          labelText = '$day\nHD';
                        } else {
                          statusColor = const Color(0xFF10B981);
                          labelText = '$day\nP';
                        }
                      }
                    } else if (leaveType != null) {
                      statusColor = const Color(0xFFF97316);
                      labelText = '$day\n$leaveType';
                    } else if (isToday) {
                      statusColor = const Color(0xFFF59E0B);
                      labelText = '$day\nTD';
                    } else if (dateLog != null) {
                      final s = dateLog['status'] ?? '';
                      if (s == 'PRESENT') {
                        statusColor = const Color(0xFF10B981);
                        labelText = '$day\nP';
                      } else if (s == 'HALF-DAY') {
                        statusColor = const Color(0xFFF59E0B);
                        labelText = '$day\nHD';
                      } else if (s == 'WEEKEND') {
                        statusColor = const Color(0xFF64748B);
                        labelText = '$day';
                      }
                    } else if (currentDate.weekday == DateTime.saturday ||
                        currentDate.weekday == DateTime.sunday) {
                      statusColor = const Color(0xFF64748B);
                    }

                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedCalendarDate = currentDate;
                        });
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF3B82F6).withValues(alpha: 0.28)
                              : statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF2DD4BF)
                                : statusColor.withValues(alpha: 0.35),
                            width: isSelected ? 2.0 : 1.0,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF3B82F6)
                                        .withValues(alpha: 0.35),
                                    blurRadius: 6,
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.all(2.0),
                            child: Text(
                              labelText,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: (labelText.contains('\n'))
                                    ? 9.5
                                    : 11.0,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : (leaveType != null
                                          ? const Color(0xFFF97316)
                                          : statusColor),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 5. Calendar Legends
          Wrap(
            spacing: 5,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _legendItem('Present (P)', const Color(0xFF10B981)),
              _legendItem('Half-Day (HD)', const Color(0xFFF59E0B)),
              _legendItem('Leave', const Color(0xFFF97316)),
              _legendItem('Selected Day', const Color(0xFF2DD4BF)),
              _legendItem('Weekend', const Color(0xFF64748B)),
            ],
          ),
          const SizedBox(height: 16),

          // Selected Date Detail Card (If user taps a non-today date to inspect historical shift)
          if (!isSelectedDateToday) ...[
            _buildSelectedDateDetailCard(),
            const SizedBox(height: 22),
          ] else ...[
            const SizedBox(height: 10),
          ],

          // Recent Leave Applications
          const Text(
            'Recent Leave Applications',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),

          if (_leaveApplicationsHistory.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.event_available_rounded,
                    color: Color(0xFF2DD4BF),
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No leaves applied for this cycle yet. Tap "+ Apply for Leave" button below to apply.',
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                    ),
                  ),
                ],
              ),
            )
          else
            ..._leaveApplicationsHistory.map((leave) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF97316).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.beach_access_rounded,
                        color: Color(0xFFF97316),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  leave['type'] ?? 'Leave',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981)
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  leave['status'] ?? 'Approved',
                                  style: const TextStyle(
                                    color: Color(0xFF10B981),
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Dates: ${leave['dateRange']} • (${leave['days']} Days)',
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 11,
                            ),
                          ),
                          if (leave['reason'] != null &&
                              leave['reason'].toString().isNotEmpty)
                            Text(
                              'Reason: ${leave['reason']}',
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 10.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  // ==================== 1. TODAY'S LIVE SHIFT CARD (SABSE TOP) ====================
  Widget _buildTodayLiveShiftCard() {
    final now = DateTime.now();
    final todayKey = AttendanceService.getTodayDateStr();
    final log = _dailyAttendanceLogs[todayKey];

    String punchInTime = '--:--';
    String punchOutTime = '--:--';
    String duration = 'Shift Pending';
    String location = _attendanceService.currentAddress;

    if (_attendanceService.isShiftCompletedLocked) {
      punchInTime = log?['punchIn'] ?? _attendanceService.punchInFormattedTime;
      punchOutTime =
          log?['punchOut'] ??
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      duration = log?['duration'] ?? _attendanceService.currentShiftDuration;
      location = log?['location'] ?? _attendanceService.currentAddress;
    } else if (_attendanceService.isPunchedIn) {
      punchInTime = _attendanceService.punchInFormattedTime;
      punchOutTime = 'In Progress';
      duration = _attendanceService.currentShiftDuration;
      location = _attendanceService.currentAddress;
    } else if (log != null) {
      punchInTime = log['punchIn'] ?? '--:--';
      punchOutTime = log['punchOut'] ?? '--:--';
      duration = log['duration'] ?? '--';
      location = log['location'] ?? _attendanceService.currentAddress;
    }

    const weekdaysFull = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final weekdayName = weekdaysFull[now.weekday - 1];
    final monthName = _months[now.month - 1];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _attendanceService.isPunchedIn
              ? const Color(0xFF2DD4BF).withValues(alpha: 0.7)
              : const Color(0xFFE2E8F0),
          width: _attendanceService.isPunchedIn ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Date & Live Shift Indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: _attendanceService.isPunchedIn
                            ? const Color(0xFF2DD4BF).withValues(alpha: 0.15)
                            : const Color(0xFF10B981).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _attendanceService.isPunchedIn
                            ? Icons.timer_rounded
                            : Icons.schedule_rounded,
                        color: _attendanceService.isPunchedIn
                            ? const Color(0xFF2DD4BF)
                            : const Color(0xFF10B981),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '$weekdayName, ${now.day} $monthName ${now.year}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F172A),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (_attendanceService.isPunchedIn) ...[
                                const SizedBox(width: 6),
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF22C55E),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            "Today's Live Shift",
                            style: TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF2DD4BF),
                              fontWeight: FontWeight.bold,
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
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFE2E8F0), height: 1),
          const SizedBox(height: 16),

          // Attendance Status Indicators (Late, Overtime)
          if (log != null) ...[
            Row(
              children: [
                if ((log['isLate'] == true) || (log['lateMinutes'] != null && log['lateMinutes'] > 0))
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time_rounded, color: Color(0xFFEF4444), size: 14),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Late by ${log['lateMinutes'] ?? 0} min',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFEF4444),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if ((log['isLate'] == true) || (log['lateMinutes'] != null && log['lateMinutes'] > 0))
                  const SizedBox(width: 8),
                if (log['overtimeHours'] != null && log['overtimeHours'] > 0)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.add_circle_outline, color: Color(0xFF10B981), size: 14),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '+${log['overtimeHours']}h OT',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          // Two Large Punch Timing Cards (Punch In & Punch Out)
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF10B981).withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.login_rounded,
                            color: Color(0xFF10B981),
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'PUNCH IN',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          punchInTime,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Shift Arrival',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Color(0xFF10B981),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFEF4444).withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.logout_rounded,
                            color: Color(0xFFEF4444),
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'PUNCH OUT',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          punchOutTime,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: punchOutTime == 'In Progress'
                                ? const Color(0xFF0D9488)
                                : const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        punchOutTime == 'In Progress'
                            ? 'Shift Active'
                            : 'Shift Departure',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: punchOutTime == 'In Progress'
                              ? const Color(0xFF2DD4BF)
                              : const Color(0xFFEF4444),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Additional Log Metrics (Duration, Location, Verification Mode)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                _buildDetailMetricRow(
                  Icons.timer_outlined,
                  'Total Working Duration',
                  duration,
                  const Color(0xFF2DD4BF),
                ),
                const SizedBox(height: 8),
                _buildDetailMetricRow(
                  Icons.location_on_outlined,
                  'Location',
                  location,
                  const Color(0xFF3B82F6),
                ),
                if (log != null && log['clockInIp'] != null && log['clockInIp'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildDetailMetricRow(
                    Icons.router_outlined,
                    'Punch In IP',
                    log['clockInIp'].toString(),
                    const Color(0xFF8B5CF6),
                  ),
                ],
                if (log != null && log['clockOutIp'] != null && log['clockOutIp'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildDetailMetricRow(
                    Icons.router_outlined,
                    'Punch Out IP',
                    log['clockOutIp'].toString(),
                    const Color(0xFF8B5CF6),
                  ),
                ],
                if (log != null && log['deviceInfo'] != null && log['deviceInfo'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildDetailMetricRow(
                    Icons.verified_user_outlined,
                    'Device Info',
                    log['deviceInfo'].toString().length > 40
                        ? '${log['deviceInfo'].toString().substring(0, 40)}...'
                        : log['deviceInfo'].toString(),
                    const Color(0xFF10B981),
                  ),
                ],
                if (log != null && log['remarks'] != null && log['remarks'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildDetailMetricRow(
                    Icons.note_outlined,
                    'Remarks',
                    log['remarks'].toString().length > 40
                        ? '${log['remarks'].toString().substring(0, 40)}...'
                        : log['remarks'].toString(),
                    const Color(0xFFF59E0B),
                  ),
                ],
              ],
            ),
          ),

          if (_attendanceService.isShiftCompletedLocked) ...[
            const SizedBox(height: 12),
            Builder(
              builder: (context) {
                final isHalfDay = log?['isHalfDay'] == true ||
                    _attendanceService.dailyLogs[todayKey]?['isHalfDay'] == true;
                final bannerColor = isHalfDay
                    ? const Color(0xFFF59E0B)
                    : const Color(0xFF10B981);
                final bannerText = isHalfDay
                    ? 'Shift Completed: Marked as HALF-DAY (Working duration is under 9 hours)'
                    : 'Shift Completed: Marked as PRESENT (Full 9+ hours shift completed)';
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: bannerColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: bannerColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isHalfDay
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle_rounded,
                        color: bannerColor,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          bannerText,
                          style: TextStyle(
                            color: bannerColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  // ==================== SELECTED DATE PUNCH TIMING CARD ====================
  Widget _buildSelectedDateDetailCard() {
    final now = DateTime.now();
    final dt = _selectedCalendarDate;
    final dateKey =
        '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    final isToday =
        dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final isWeekend =
        dt.weekday == DateTime.saturday || dt.weekday == DateTime.sunday;
    final leaveType = _appliedLeaves[dt];
    final log = _dailyAttendanceLogs[dateKey];

    // Status resolution
    String status = 'NO PUNCH RECORDED';
    Color statusColor = const Color(0xFF64748B);
    String punchInTime = '--:--';
    String punchOutTime = '--:--';
    String duration = '--';
    String location = 'Sector 62, Noida HQ';
    String authType = 'Face Scan â€¢ Biometric';

    if (isToday &&
        (_attendanceService.isShiftCompletedLocked ||
            _attendanceService.isPunchedIn)) {
      if (_attendanceService.isShiftCompletedLocked) {
        final isHalfDay = log?['isHalfDay'] == true ||
            _attendanceService.dailyLogs[dateKey]?['isHalfDay'] == true;
        status = isHalfDay
            ? 'HALF-DAY (< 9h Shift)'
            : 'PRESENT (Full 9h+ Shift)';
        statusColor = isHalfDay
            ? const Color(0xFFF59E0B)
            : const Color(0xFF10B981);
        punchInTime =
            log?['punchIn'] ?? _attendanceService.punchInFormattedTime;
        punchOutTime =
            log?['punchOut'] ??
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
        duration = log?['duration'] ?? _attendanceService.currentShiftDuration;
        location = log?['location'] ?? _attendanceService.currentAddress;
        authType = log?['attendanceType'] ?? 'Face Scan • Biometric';
      } else {
        status = 'PUNCHED IN (Active)';
        statusColor = const Color(0xFF2DD4BF);
        punchInTime = _attendanceService.punchInFormattedTime;
        punchOutTime = 'In Progress';
        duration = _attendanceService.currentShiftDuration;
        location = _attendanceService.currentAddress;
      }
    } else if (leaveType != null) {
      status = 'ON LEAVE ($leaveType)';
      statusColor = const Color(0xFFF97316);
      punchInTime = 'Leave';
      punchOutTime = 'Leave';
      duration = 'Official Leave';
      location = 'Home / Excused';
      authType = 'Leave Portal Approved';
    } else if (isToday) {
      status = 'NOT PUNCHED YET';
      statusColor = const Color(0xFFF59E0B);
      punchInTime = '--:--';
      punchOutTime = '--:--';
      duration = 'Shift Pending';
    } else if (log != null) {
      status = log['status'] ?? 'PRESENT';
      punchInTime = log['punchIn'] ?? '09:15 AM';
      punchOutTime = log['punchOut'] ?? '06:30 PM';
      duration = log['duration'] ?? '9h 15m';
      location = log['location'] ?? 'HQ - Sector 62, Noida';
      authType = log['attendanceType'] ?? 'Face Scan â€¢ Biometric';
      if (status == 'PRESENT') {
        statusColor = const Color(0xFF10B981);
      } else if (status == 'HALF-DAY') {
        statusColor = const Color(0xFFF59E0B);
      } else if (status == 'WEEKEND') {
        statusColor = const Color(0xFF64748B);
      }
    } else if (isWeekend) {
      status = 'WEEKEND OFF';
      statusColor = const Color(0xFF64748B);
      punchInTime = 'Off';
      punchOutTime = 'Off';
      duration = '0h 0m';
      location = 'Non-working day';
      authType = 'Standard Weekend';
    }

    const weekdaysFull = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final weekdayName = weekdaysFull[dt.weekday - 1];
    final monthName = _months[dt.month - 1];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isToday
              ? const Color(0xFF2DD4BF).withValues(alpha: 0.6)
              : const Color(0xFFE2E8F0),
          width: isToday ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Date & Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.schedule_rounded,
                        color: Color(0xFF2DD4BF),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$weekdayName, ${dt.day} $monthName ${dt.year}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isToday
                                ? 'Today\'s Live Shift'
                                : 'Historical Attendance Track',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: isToday
                                  ? const Color(0xFF2DD4BF)
                                  : const Color(0xFF64748B),
                              fontWeight: isToday
                                  ? FontWeight.bold
                                  : FontWeight.normal,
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
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFE2E8F0), height: 1),
          const SizedBox(height: 16),

          // Attendance Status Indicators (Late, Overtime) for Selected Date
          if (log != null) ...[
            Row(
              children: [
                if ((log['isLate'] == true) || (log['lateMinutes'] != null && log['lateMinutes'] > 0))
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time_rounded, color: Color(0xFFEF4444), size: 14),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Late by ${log['lateMinutes'] ?? 0} min',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFEF4444),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if ((log['isLate'] == true) || (log['lateMinutes'] != null && log['lateMinutes'] > 0))
                  const SizedBox(width: 8),
                if (log['overtimeHours'] != null && log['overtimeHours'] > 0)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.add_circle_outline, color: Color(0xFF10B981), size: 14),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '+${log['overtimeHours']}h OT',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          // Two Large Punch Timing Cards (Punch In & Punch Out)
          Row(
            children: [
              // Punch In Card
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF10B981).withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.login_rounded,
                            color: Color(0xFF10B981),
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'PUNCH IN',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          punchInTime,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Shift Arrival',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Color(0xFF10B981),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Punch Out Card
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFEF4444).withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.logout_rounded,
                            color: Color(0xFFEF4444),
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'PUNCH OUT',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          punchOutTime,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: punchOutTime == 'In Progress'
                                ? const Color(0xFF0D9488)
                                : const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        punchOutTime == 'In Progress'
                            ? 'Shift Active'
                            : 'Shift Departure',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: punchOutTime == 'In Progress'
                              ? const Color(0xFF2DD4BF)
                              : const Color(0xFFEF4444),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Additional Log Metrics (Duration, Location, Verification Mode)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                _buildDetailMetricRow(
                  Icons.timer_outlined,
                  'Total Working Duration',
                  duration,
                  const Color(0xFF2DD4BF),
                ),
                const SizedBox(height: 8),
                _buildDetailMetricRow(
                  Icons.location_on_outlined,
                  'Recorded Location',
                  location,
                  const Color(0xFF10B981),
                ),
                if (log != null && log['clockInIp'] != null && log['clockInIp'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildDetailMetricRow(
                    Icons.router_outlined,
                    'Punch In IP',
                    log['clockInIp'].toString(),
                    const Color(0xFF8B5CF6),
                  ),
                ],
                if (log != null && log['clockOutIp'] != null && log['clockOutIp'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildDetailMetricRow(
                    Icons.router_outlined,
                    'Punch Out IP',
                    log['clockOutIp'].toString(),
                    const Color(0xFF8B5CF6),
                  ),
                ],
                if (log != null && log['deviceInfo'] != null && log['deviceInfo'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildDetailMetricRow(
                    Icons.verified_user_outlined,
                    'Device Info',
                    log['deviceInfo'].toString().length > 40
                        ? '${log['deviceInfo'].toString().substring(0, 40)}...'
                        : log['deviceInfo'].toString(),
                    const Color(0xFFA855F7),
                  ),
                ],
                if (log != null && log['remarks'] != null && log['remarks'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildDetailMetricRow(
                    Icons.note_outlined,
                    'Remarks',
                    log['remarks'].toString().length > 40
                        ? '${log['remarks'].toString().substring(0, 40)}...'
                        : log['remarks'].toString(),
                    const Color(0xFFF59E0B),
                  ),
                ],
              ],
            ),
          ),

          // If Selected Date is Today: Direct Punch In / Punch Out Action Button
          if (isToday) ...[
            const SizedBox(height: 16),
            if (!_attendanceService.isPunchedIn &&
                !_attendanceService.isShiftCompletedLocked)
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.fingerprint_rounded, size: 20),
                  label: const Text(
                    'Punch In For Today (Face Scan)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                    ),
                  ),
                  onPressed: () =>
                      AttendanceHeaderPill.handleAttendanceAction(context),
                ),
              )
            else if (_attendanceService.isPunchedIn)
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F3966),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFF2DD4BF).withValues(alpha: 0.4),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Shift Clock: ${_attendanceService.currentShiftDuration}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2DD4BF),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEF4444),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.logout_rounded, size: 18),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Punch Out Now',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        onPressed: () =>
                            AttendanceHeaderPill.handleAttendanceAction(
                              context,
                            ),
                      ),
                    ),
                  ),
                ],
              )
            else if (_attendanceService.isShiftCompletedLocked)
              Builder(
                builder: (context) {
                  final todayStatus =
                      log?['status'] ??
                      _attendanceService.dailyLogs[dateKey]?['status'] ??
                      'HALF-DAY';
                  final isHalfDay = todayStatus == 'HALF-DAY';
                  final bannerColor = isHalfDay
                      ? const Color(0xFFF59E0B)
                      : const Color(0xFF10B981);
                  final bannerText = isHalfDay
                      ? 'Shift Completed: Marked as HALF-DAY (Working duration is under 9 hours)'
                      : 'Shift Completed: Marked as PRESENT (Full 9+ hours shift completed)';
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: bannerColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: bannerColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isHalfDay
                              ? Icons.warning_amber_rounded
                              : Icons.check_circle_rounded,
                          color: bannerColor,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            bannerText,
                            style: TextStyle(
                              color: bannerColor,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailMetricRow(
    IconData icon,
    String label,
    String value,
    Color accentColor,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: accentColor),
        const SizedBox(width: 8),
        Flexible(
          flex: 4,
          child: Text(
            '$label: ',
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          flex: 5,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _leaveQuotaCard({
    required String title,
    required String count,
    required Color countColor,
    bool isLimit = false,
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? countColor.withValues(alpha: 0.12) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? countColor
                : (isLimit
                      ? const Color(0xFF06B6D4).withValues(alpha: 0.5)
                      : const Color(0xFFE2E8F0)),
            width: isSelected ? 1.8 : (isLimit ? 1.4 : 1.0),
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? countColor.withValues(alpha: 0.15)
                  : Colors.black.withValues(alpha: 0.05),
              blurRadius: isSelected ? 8 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isSelected) ...[
                  Icon(Icons.check_circle_rounded, color: countColor, size: 11),
                  const SizedBox(width: 3),
                ],
                Flexible(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: (isLimit || isSelected)
                          ? FontWeight.bold
                          : FontWeight.w600,
                      color: isSelected
                          ? const Color(0xFF0F172A)
                          : (isLimit
                                ? const Color(0xFF0891B2)
                                : const Color(0xFF475569)),
                      letterSpacing: 0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                count,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: countColor,
                ),
              ),
            ),
            const SizedBox(height: 2),
          ],
        ),
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
        ),
      ],
    );
  }
}
