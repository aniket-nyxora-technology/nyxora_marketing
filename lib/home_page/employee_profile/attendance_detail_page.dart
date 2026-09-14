import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AttendanceDetailPage extends StatefulWidget {
  const AttendanceDetailPage({super.key});

  @override
  State<AttendanceDetailPage> createState() => _AttendanceDetailPageState();
}

class _AttendanceDetailPageState extends State<AttendanceDetailPage> with TickerProviderStateMixin {
  late TabController _modeTabController;
  late AnimationController _syncAnimationController;

  // Filter controllers & states
  final TextEditingController _searchPersonnelController = TextEditingController();
  String _selectedReportType = 'DAILY REPORT';
  String _selectedStatusFilter = 'ALL STATUSES';
  String _selectedDivisionFilter = 'ALL';
  DateTime _selectedDate = DateTime.now();

  bool _isSyncing = false;
  final Set<String> _selectedPersonnelIds = {};

  // Attendance Records Data List
  final List<Map<String, dynamic>> _personnelRecords = [
    {
      'id': 'NYX-2026-001',
      'name': 'Harsh Vishwakarma',
      'designation': 'Marketing Specialist',
      'division': 'Marketing',
      'status': 'PRESENT',
      'records': '1/1',
      'attendanceType': 'Face Scan',
      'checkIn': '09:14 AM',
      'checkOut': '06:30 PM',
      'location': 'HQ - Sector 62, Noida',
      'avatarColor': const Color(0xFF0D9488),
    },
    {
      'id': 'EMP-1042',
      'name': 'Aarav Sharma',
      'designation': 'Sr. Growth Specialist',
      'division': 'Growth & Acquisition',
      'status': 'PRESENT',
      'records': '1/1',
      'attendanceType': 'Biometric',
      'checkIn': '09:28 AM',
      'checkOut': '06:15 PM',
      'location': 'HQ - Sector 62, Noida',
      'avatarColor': const Color(0xFF2563EB),
    },
    {
      'id': 'EMP-1088',
      'name': 'Priya Nair',
      'designation': 'PPC Campaign Specialist',
      'division': 'Performance Marketing',
      'status': 'PRESENT',
      'records': '1/1',
      'attendanceType': 'Mobile GPS',
      'checkIn': '09:42 AM',
      'checkOut': '06:45 PM',
      'location': 'Regional Office (Bangalore)',
      'avatarColor': const Color(0xFF8B5CF6),
    },
    {
      'id': 'EMP-1104',
      'name': 'Rohan Gupta',
      'designation': 'Attribution Data Analyst',
      'division': 'Analytics & BI',
      'status': 'ABSENT',
      'records': '0/1',
      'attendanceType': 'Geofence',
      'checkIn': '--:--',
      'checkOut': '--:--',
      'location': 'Remote (WFH)',
      'avatarColor': const Color(0xFFF97316),
    },
    {
      'id': 'NYX-2026-005',
      'name': 'Aniket Kumar Raj',
      'designation': 'Logistics & Tech Lead',
      'division': 'Logistics & Deployment',
      'status': 'PRESENT',
      'records': '1/1',
      'attendanceType': 'Face Scan',
      'checkIn': '09:10 AM',
      'checkOut': '07:05 PM',
      'location': 'HQ - Sector 62, Noida',
      'avatarColor': const Color(0xFF059669),
    },
  ];

  // Calendar & Leave Balance State
  int _selectedMonthIndex = 8;
  int _selectedYear = 2026;
  int clBalance = 3;
  int plBalance = 10;
  final Map<DateTime, String> _appliedLeaves = {};

  final List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];
  final List<int> _years = [2024, 2025, 2026, 2027];

  @override
  void initState() {
    super.initState();
    _modeTabController = TabController(length: 2, vsync: this);
    _syncAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _loadLiveAttendanceRecord();
  }

  Future<void> _loadLiveAttendanceRecord() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final attLoc = prefs.getString('att_loc');
      final attTime = prefs.getString('att_time');
      final punchedIn = prefs.getBool('att_punched_in') ?? false;
      final punchedOut = prefs.getBool('att_punched_out') ?? false;
      final empName = prefs.getString('user_name');

      if (mounted && _personnelRecords.isNotEmpty) {
        setState(() {
          if (empName != null && empName.isNotEmpty) {
            _personnelRecords[0]['name'] = empName;
          }
          if (attLoc != null && attLoc.isNotEmpty) {
            _personnelRecords[0]['location'] = attLoc;
          }
          if (attTime != null && attTime.isNotEmpty) {
            if (punchedIn && !punchedOut) {
              _personnelRecords[0]['checkIn'] = attTime;
              _personnelRecords[0]['status'] = 'PRESENT';
            } else if (punchedOut) {
              _personnelRecords[0]['checkOut'] = attTime;
              _personnelRecords[0]['status'] = 'PRESENT';
            }
          }
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _modeTabController.dispose();
    _syncAnimationController.dispose();
    _searchPersonnelController.dispose();
    super.dispose();
  }

  // --- Live Sync Handler ---
  Future<void> _handleSync() async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    _syncAnimationController.repeat();

    try {
      await _loadLiveAttendanceRecord();
      final res = await ApiService.getAttendanceStatus();
      if (res != null && res['success'] == true) {
        // live status updated
      }
    } catch (_) {}

    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    _syncAnimationController.stop();
    _syncAnimationController.reset();

    setState(() {
      _isSyncing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Attendance oversight synchronized successfully!'),
        backgroundColor: Color(0xFF005F60),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  // --- Batch Entry Dialog ---
  void _openBatchEntryModal() {
    if (_selectedPersonnelIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select personnel via checkboxes to perform batch entry.'),
          backgroundColor: Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    String selectedAction = 'PRESENT';
    final remarksController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  const Icon(Icons.checklist_rounded, color: Color(0xFF005F60), size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Batch Entry (${_selectedPersonnelIds.length} Selected)',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Apply attendance status override or deployment notes to all selected personnel:',
                      style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 16),
                    const Text('Action Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedAction,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(value: 'PRESENT', child: Text('Mark as PRESENT')),
                            DropdownMenuItem(value: 'ABSENT', child: Text('Mark as ABSENT')),
                            DropdownMenuItem(value: 'ON LEAVE', child: Text('Mark as ON LEAVE')),
                            DropdownMenuItem(value: 'HALF DAY', child: Text('Mark as HALF DAY')),
                          ],
                          onChanged: (val) {
                            if (val != null) setModalState(() => selectedAction = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Supervisor Remarks', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: remarksController,
                      decoration: InputDecoration(
                        hintText: 'e.g. Approved shift adjustment, onsite visit...',
                        hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005F60),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    setState(() {
                      for (var item in _personnelRecords) {
                        if (_selectedPersonnelIds.contains(item['id'])) {
                          item['status'] = selectedAction;
                          if (selectedAction == 'PRESENT') {
                            item['records'] = '1/1';
                            item['checkIn'] = '09:30 AM';
                            item['checkOut'] = '06:30 PM';
                          } else if (selectedAction == 'ABSENT') {
                            item['records'] = '0/1';
                            item['checkIn'] = '--:--';
                            item['checkOut'] = '--:--';
                          }
                        }
                      }
                      _selectedPersonnelIds.clear();
                    });
                    Navigator.pop(dialogCtx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Batch attendance updated to $selectedAction!'),
                        backgroundColor: const Color(0xFF10B981),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: const Text('Apply Batch Entry', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- Deployment Map Modal ---
  void _openDeploymentMapModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.85,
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
                          Icon(Icons.location_on_rounded, color: Color(0xFF005F60), size: 22),
                          SizedBox(width: 8),
                          Text(
                            'Live Deployment & Geofence Map',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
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
                    'Real-time GPS deployment tracking and field attendance pins.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    height: 220,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                      image: const DecorationImage(
                        image: NetworkImage('https://images.unsplash.com/photo-1524661135-423995f22d0b?w=800'),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: Colors.black.withValues(alpha: 0.35),
                          ),
                        ),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 10),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.my_location_rounded, color: Color(0xFF005F60), size: 18),
                                SizedBox(width: 8),
                                Text(
                                  '4 Personnel Inside Geofence • 1 Remote',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Active Personnel Locations',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 10),
                  ..._personnelRecords.map((person) {
                    bool isPresent = person['status'] == 'PRESENT';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isPresent ? Icons.check_circle_rounded : Icons.cancel_rounded,
                            color: isPresent ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  person['name'],
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                ),
                                Text(
                                  '${person['id']} • ${person['location']}',
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            person['checkIn'],
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF005F60)),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- Date Picker Handler ---
  Future<void> _selectFilterDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  // --- Apply Leave Bottom Sheet (Preserving Personal Leave Feature) ---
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

              return ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: (MediaQuery.of(context).size.height - MediaQuery.of(context).viewInsets.bottom) * 0.85,
                ),
                child: SingleChildScrollView(
                  child: Column(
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
                                'Leave Policy: CL is strictly for 1-day emergencies before midnight. PL requires 14-15 days advance range.',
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
    const navy = Color(0xFF0F3966);
    const teal = Color(0xFF005F60);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: navy,
        elevation: 1,
        title: const Text('Attendance Oversight', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _modeTabController,
          indicatorColor: const Color(0xFF2DD4BF),
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: const Color(0xFF94A3B8),
          labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          tabs: const [
            Tab(icon: Icon(Icons.table_chart_outlined, size: 18), text: 'Attendance Oversight'),
            Tab(icon: Icon(Icons.calendar_month_outlined, size: 18), text: 'My Leave & Calendar'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _modeTabController,
        children: [
          _buildOversightTab(navy, teal),
          _buildCalendarTab(),
        ],
      ),
    );
  }

  // ==================== 1. ATTENDANCE OVERSIGHT TAB ====================
  Widget _buildOversightTab(Color navy, Color teal) {
    // Metrics calculation
    int totalStaff = _personnelRecords.length;
    int presentToday = _personnelRecords.where((p) => p['status'] == 'PRESENT').length;
    int absentToday = _personnelRecords.where((p) => p['status'] == 'ABSENT').length;

    // Filtered Records
    final filteredPersonnel = _personnelRecords.where((item) {
      final q = _searchPersonnelController.text.trim().toLowerCase();
      final name = item['name'].toString().toLowerCase();
      final id = item['id'].toString().toLowerCase();
      final desig = item['designation'].toString().toLowerCase();
      final matchesSearch = q.isEmpty || name.contains(q) || id.contains(q) || desig.contains(q);

      final matchesStatus = _selectedStatusFilter == 'ALL STATUSES' || item['status'] == _selectedStatusFilter;
      final matchesDivision = _selectedDivisionFilter == 'ALL' || item['division'] == _selectedDivisionFilter;

      return matchesSearch && matchesStatus && matchesDivision;
    }).toList();

    String formattedDateStr =
        '${_selectedDate.day.toString().padLeft(2, '0')}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.year}';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header & Command Bar (Matching screenshot)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Attendance Oversight',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'LOGISTICS & DEPLOYMENT CONTROL',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.1, color: Color(0xFF64748B)),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // BATCH ENTRY (N) Button (Black button matching screenshot)
                  ElevatedButton.icon(
                    onPressed: _openBatchEntryModal,
                    icon: const Icon(Icons.check_box_outlined, size: 15),
                    label: Text(
                      'BATCH ENTRY (${_selectedPersonnelIds.length})',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                  ),
                  // SYNC Button (White outlined matching screenshot)
                  OutlinedButton.icon(
                    onPressed: _isSyncing ? null : _handleSync,
                    icon: RotationTransition(
                      turns: _syncAnimationController,
                      child: const Icon(Icons.sync_rounded, size: 15, color: Color(0xFF334155)),
                    ),
                    label: const Text(
                      'SYNC',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                  ),
                  // MAP Button (Teal button matching screenshot)
                  ElevatedButton.icon(
                    onPressed: _openDeploymentMapModal,
                    icon: const Icon(Icons.map_outlined, size: 15),
                    label: const Text(
                      'MAP',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: teal,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 2. Metric Cards (Row of 3 cards matching screenshot)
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
                      'TOTAL STAFF',
                      '$totalStaff',
                      Icons.people_outline_rounded,
                      const Color(0xFF2563EB),
                      const Color(0xFFEFF6FF),
                      const Color(0xFFBFDBFE),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _buildMetricCard(
                      'PRESENT TODAY',
                      '$presentToday',
                      Icons.person_add_alt_1_outlined,
                      const Color(0xFF16A34A),
                      const Color(0xFFF0FDF4),
                      const Color(0xFFBBF7D0),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _buildMetricCard(
                      'ABSENT TODAY',
                      '$absentToday',
                      Icons.error_outline_rounded,
                      const Color(0xFFDC2626),
                      const Color(0xFFFEF2F2),
                      const Color(0xFFFECACA),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),

          // 3. Filter Row (Matching screenshot: Daily Report, Search, Statuses, Division, Date)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Dropdown 1: Daily Report
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedReportType,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Color(0xFF64748B)),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      items: ['DAILY REPORT', 'WEEKLY SUMMARY', 'MONTHLY REPORT', 'SHIFT WISE']
                          .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedReportType = val);
                      },
                    ),
                  ),
                ),
                // Search Input: FILTER PERSONNEL...
                SizedBox(
                  width: 240,
                  height: 40,
                  child: TextField(
                    controller: _searchPersonnelController,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontSize: 12.5),
                    decoration: InputDecoration(
                      hintText: 'FILTER PERSONNEL...',
                      hintStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
                      prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF94A3B8)),
                      contentPadding: EdgeInsets.zero,
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                    ),
                  ),
                ),
                // Dropdown 2: ALL STATUSES
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedStatusFilter,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Color(0xFF64748B)),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      items: ['ALL STATUSES', 'PRESENT', 'ABSENT', 'ON LEAVE', 'HALF DAY', 'LATE']
                          .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedStatusFilter = val);
                      },
                    ),
                  ),
                ),
                // Dropdown 3: ALL (Divisions)
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedDivisionFilter,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Color(0xFF64748B)),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      items: ['ALL', 'Marketing', 'Growth & Acquisition', 'Performance Marketing', 'Analytics & BI', 'Logistics & Deployment']
                          .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedDivisionFilter = val);
                      },
                    ),
                  ),
                ),
                // Date Picker: 13-09-2026
                InkWell(
                  onTap: _selectFilterDate,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formattedDateStr,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.calendar_today_outlined, size: 15, color: Color(0xFF64748B)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 4. Data Table with Horizontal Scroll (Matching screenshot table headers & content)
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 1000),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                    headingRowHeight: 46,
                    dataRowMinHeight: 56,
                    dataRowMaxHeight: 64,
                    columnSpacing: 24,
                    horizontalMargin: 16,
                    columns: [
                      DataColumn(
                        label: Row(
                          children: [
                            Checkbox(
                              value: filteredPersonnel.isNotEmpty && _selectedPersonnelIds.length == filteredPersonnel.length,
                              onChanged: (val) {
                                setState(() {
                                  if (val == true) {
                                    _selectedPersonnelIds.addAll(filteredPersonnel.map((e) => e['id'] as String));
                                  } else {
                                    _selectedPersonnelIds.clear();
                                  }
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      const DataColumn(label: Text('PERSONNEL', style: _tableHeaderStyle)),
                      const DataColumn(label: Text('DIVISION', style: _tableHeaderStyle)),
                      const DataColumn(label: Text('STATUS', style: _tableHeaderStyle)),
                      const DataColumn(label: Text('RECORDS', style: _tableHeaderStyle)),
                      const DataColumn(label: Text('ATTENDANCE TYPES', style: _tableHeaderStyle)),
                      const DataColumn(label: Text('CHECK-IN', style: _tableHeaderStyle)),
                      const DataColumn(label: Text('CHECK-OUT', style: _tableHeaderStyle)),
                      const DataColumn(label: Text('CHECKOUT LOCATION', style: _tableHeaderStyle)),
                    ],
                    rows: filteredPersonnel.map((person) {
                      final isSelected = _selectedPersonnelIds.contains(person['id']);
                      final status = person['status'] as String;

                      Color badgeBg;
                      Color badgeFg;
                      if (status == 'PRESENT') {
                        badgeBg = const Color(0xFFDCFCE7);
                        badgeFg = const Color(0xFF15803D);
                      } else if (status == 'ABSENT') {
                        badgeBg = const Color(0xFFFEE2E2);
                        badgeFg = const Color(0xFFB91C1C);
                      } else if (status == 'ON LEAVE') {
                        badgeBg = const Color(0xFFFFEDD5);
                        badgeFg = const Color(0xFFC2410C);
                      } else {
                        badgeBg = const Color(0xFFDBEAFE);
                        badgeFg = const Color(0xFF1D4ED8);
                      }

                      return DataRow(
                        selected: isSelected,
                        onSelectChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedPersonnelIds.add(person['id']);
                            } else {
                              _selectedPersonnelIds.remove(person['id']);
                            }
                          });
                        },
                        cells: [
                          DataCell(
                            Checkbox(
                              value: isSelected,
                              onChanged: (val) {
                                setState(() {
                                  if (val == true) {
                                    _selectedPersonnelIds.add(person['id']);
                                  } else {
                                    _selectedPersonnelIds.remove(person['id']);
                                  }
                                });
                              },
                            ),
                          ),
                          // Personnel Cell
                          DataCell(
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: (person['avatarColor'] as Color).withValues(alpha: 0.15),
                                  child: Text(
                                    person['name'][0],
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: person['avatarColor']),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(person['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                                    Text('${person['id']} • ${person['designation']}', style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Division
                          DataCell(
                            Text(person['division'], style: const TextStyle(fontSize: 12, color: Color(0xFF334155), fontWeight: FontWeight.w500)),
                          ),
                          // Status
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: badgeFg),
                              ),
                            ),
                          ),
                          // Records
                          DataCell(
                            Text(person['records'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                          ),
                          // Attendance Types
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.sensors_rounded, size: 14, color: Color(0xFF0D9488)),
                                const SizedBox(width: 6),
                                Text(person['attendanceType'], style: const TextStyle(fontSize: 12, color: Color(0xFF334155))),
                              ],
                            ),
                          ),
                          // Check-In
                          DataCell(
                            Text(person['checkIn'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
                          ),
                          // Check-Out
                          DataCell(
                            Text(person['checkOut'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
                          ),
                          // Checkout Location
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                                const SizedBox(width: 4),
                                Text(person['location'], style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  static const TextStyle _tableHeaderStyle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.8,
    color: Color(0xFF64748B),
  );

  Widget _buildMetricCard(String label, String value, IconData icon, Color color, Color bgColor, Color borderColor) {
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
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
        ],
      ),
    );
  }

  // ==================== 2. MY LEAVE & CALENDAR TAB ====================
  Widget _buildCalendarTab() {
    int daysInMonth = DateUtils.getDaysInMonth(_selectedYear, _selectedMonthIndex + 1);
    DateTime firstDayOfMonth = DateTime(_selectedYear, _selectedMonthIndex + 1, 1);
    int startingWeekdayOffset = firstDayOfMonth.weekday - 1;

    return SingleChildScrollView(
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
          const SizedBox(height: 18),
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
          const SizedBox(height: 22),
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
                        if (newIndex != null) setState(() => _selectedMonthIndex = newIndex);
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
                        if (newYear != null) setState(() => _selectedYear = newYear);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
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

                    Color statusColor = const Color(0xFF10B981);
                    String labelText = '$day';

                    if (leaveType != null) {
                      statusColor = const Color(0xFFF97316);
                      labelText = '$day\n$leaveType';
                    } else if (currentDate.weekday == DateTime.saturday || currentDate.weekday == DateTime.sunday) {
                      statusColor = const Color(0xFF94A3B8);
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
          const SizedBox(height: 24),
        ],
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