import 'package:flutter/material.dart';

import '../login_page/login_page.dart';
import 'notes_todo_screen.dart';
import 'employee_profile/employee_header_card.dart';
import 'employee_profile/employee_data_service.dart';
import 'employee_profile/start_of_day_page.dart';
import 'employee_profile/end_of_day_page.dart';
import 'employee_profile/attendance_detail_page.dart';
import 'employee_profile/payroll_page.dart';
import 'employee_profile/documents_detail_page.dart';
import 'employee_profile/assets_page.dart';
import 'employee_profile/projects_page.dart';
import 'employee_profile/tasks_detail_page.dart';
import 'employee_profile/news_announcements_detail_page.dart';
import 'employee_profile/contact_support_detail_page.dart';
import 'employee_profile/location_visit_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

typedef ProfileScreen = ProfilePage;

class _ProfilePageState extends State<ProfilePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initializePortal();
  }

  Future<void> _initializePortal() async {
    await EmployeeDataService.initialize();
    if (mounted && EmployeeDataService.apiErrorNotifier.value != null) {
      _showApiError(EmployeeDataService.apiErrorNotifier.value!);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    final refreshed = await EmployeeDataService.syncProfileFromApi();
    await EmployeeDataService.refreshEmployeePortalData();
    if (mounted) setState(() {});
    if (mounted &&
        (!refreshed || EmployeeDataService.apiErrorNotifier.value != null)) {
      _showApiError(
        EmployeeDataService.apiErrorNotifier.value ??
            'Profile could not be refreshed. Showing saved information.',
      );
    }
  }

  void _showApiError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _safeNavigateBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _safeNavigateBack();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0F3966),
          elevation: 0,
          centerTitle: false,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 18,
            ),
            onPressed: _safeNavigateBack,
          ),
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Employee Portal',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Workplace Operations & Credentials',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: RefreshIndicator(
            color: const Color(0xFF3B82F6),
            backgroundColor: Colors.white,
            onRefresh: _handleRefresh,
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Employee Profile Header Card ---
                  const EmployeeHeaderCard(),

                  // --- Section 1: Daily Field Operations ---
                  _buildSectionHeader('Daily Field Operations'),
                  _buildMenuCard([
                    _buildMenuTile(
                      Icons.wb_sunny_rounded,
                      'Start of Day (SOD) Plan',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StartOfDayPage(),
                        ),
                      ),
                      iconColor: const Color(0xFFFDE047),
                      badgeColor: const Color(0xFFFDE047),
                    ),
                    const Divider(color: Color(0xFFE2E8F0), height: 1),
                    _buildMenuTile(
                      Icons.nightlight_round,
                      'End of Day (EOD) Report',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const EndOfDayPage()),
                      ),
                      iconColor: const Color(0xFFA5B4FC),
                      badgeColor: const Color(0xFFA5B4FC),
                    ),
                    const Divider(color: Color(0xFFE2E8F0), height: 1),
                    _buildMenuTile(
                      Icons.calendar_month_rounded,
                      'Attendance & Leave Calendar',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AttendanceDetailPage(),
                        ),
                      ),
                      iconColor: const Color(0xFF93C5FD),
                      badgeColor: const Color(0xFF93C5FD),
                    ),
                  ]),

                  // --- Section: Field Marketing ---
                  _buildSectionHeader('Field Marketing'),
                  _buildMenuCard([
                    _buildMenuTile(
                      Icons.add_location_alt_rounded,
                      'Location Visit & Content Creation',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LocationVisitPage(),
                        ),
                      ),
                      iconColor: const Color(0xFF2DD4BF),
                      badgeColor: const Color(0xFF2DD4BF),
                    ),
                  ]),

                  // --- Section 2: Tasks & Deliverables ---
                  _buildSectionHeader('Deliverables & Equipment'),
                  _buildMenuCard([
                    _buildMenuTile(
                      Icons.task_alt_rounded,
                      'Tasks & Assignments',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TasksDetailPage(),
                        ),
                      ),
                      iconColor: const Color(0xFF67E8F9),
                      badgeColor: const Color(0xFF67E8F9),
                    ),
                    const Divider(color: Color(0xFFE2E8F0), height: 1),
                    _buildMenuTile(
                      Icons.work_outline_rounded,
                      'Projects & Goals',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProjectsPage()),
                      ),
                      iconColor: const Color(0xFFEC4899),
                      badgeColor: const Color(0xFFEC4899),
                    ),
                    const Divider(color: Color(0xFFE2E8F0), height: 1),
                    _buildMenuTile(
                      Icons.devices_rounded,
                      'Company Issued Assets',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AssetsPage()),
                      ),
                      iconColor: const Color(0xFFC084FC),
                      badgeColor: const Color(0xFFC084FC),
                    ),
                    const Divider(color: Color(0xFFE2E8F0), height: 1),
                    _buildMenuTile(
                      Icons.campaign_rounded,
                      'Company Announcements',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NewsAnnouncementsDetailPage(),
                        ),
                      ),
                      iconColor: const Color(0xFF6EE7B7),
                      badgeColor: const Color(0xFF6EE7B7),
                    ),
                  ]),

                  // --- Section 3: Notes & To-Do / Productivity ---
                  _buildSectionHeader('Productivity & Notes'),
                  _buildMenuCard([
                    _buildMenuTile(
                      Icons.assignment_outlined,
                      'Employee Notes & To-Do',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotesTodoScreen(),
                        ),
                      ),
                      iconColor: const Color(0xFFFDE047),
                      badgeColor: const Color(0xFFFDE047),
                    ),
                  ]),

                  // --- Section 4: Finance & Documents ---
                  _buildSectionHeader('Finance & Documents'),
                  _buildMenuCard([
                    _buildMenuTile(
                      Icons.request_quote_rounded,
                      'Payroll & Compensation',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PayrollPage()),
                      ),
                      iconColor: const Color(0xFFFDBA74),
                      badgeColor: const Color(0xFFFDBA74),
                    ),
                    const Divider(color: Color(0xFFE2E8F0), height: 1),
                    _buildMenuTile(
                      Icons.description_outlined,
                      'Official Documents & Contracts',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DocumentsDetailPage(),
                        ),
                      ),
                      iconColor: const Color(0xFF6EE7B7),
                      badgeColor: const Color(0xFF6EE7B7),
                    ),
                  ]),

                  // --- Section 5: Help & Support ---
                  _buildSectionHeader('Help & Support'),
                  _buildMenuCard([
                    _buildMenuTile(
                      Icons.support_agent_rounded,
                      'Help Desk & Support Tickets',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ContactSupportDetailPage(),
                        ),
                      ),
                      iconColor: const Color(0xFF7DD3FC),
                      badgeColor: const Color(0xFF7DD3FC),
                    ),
                  ]),

                  // --- Section 6: Account Session ---
                  _buildSectionHeader('Account Session'),
                  _buildMenuCard([
                    _buildMenuTile(
                      Icons.logout_rounded,
                      'Sign Out',
                      () => _showSignOutConfirmation(context),
                      isDestructive: true,
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 18),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
          color: Color(0xFF64748B),
        ),
      ),
    );
  }

  Widget _buildMenuCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }

  Widget _buildMenuTile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isDestructive = false,
    String? badgeText,
    Color? iconColor,
    Color? badgeColor,
  }) {
    final effectiveIconColor = isDestructive
        ? const Color(0xFFF87171)
        : (iconColor ?? const Color(0xFF64748B));
    final effectiveBadgeColor = badgeColor ?? const Color(0xFF2DD4BF);

    return Material(
      color: Colors.transparent,
      child: ListTile(
        splashColor: Colors.transparent,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: effectiveIconColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: effectiveIconColor, size: 19),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isDestructive
                      ? const Color(0xFFF87171)
                      : const Color(0xFF0F172A),
                  fontSize: 13.5,
                  fontWeight: isDestructive ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (badgeText != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: effectiveBadgeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: effectiveBadgeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        trailing: isDestructive
            ? null
            : const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF94A3B8),
                size: 20,
              ),
        onTap: onTap,
      ),
    );
  }

  void _showSignOutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Color(0xFFEF4444),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Sign Out',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to sign out of Nyxora Technology? You will need your employee credentials to log back into the portal.',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.4),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
