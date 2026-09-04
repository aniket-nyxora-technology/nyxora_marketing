import 'package:flutter/material.dart';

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