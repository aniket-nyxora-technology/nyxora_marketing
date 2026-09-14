import 'package:flutter/material.dart';
import '../services/user_profile_manager.dart';
import 'employee_profile/employee_header_card.dart';
import 'employee_profile/attendance_detail_page.dart';
import 'employee_profile/payroll_page.dart';
import 'employee_profile/assets_page.dart';
import 'employee_profile/news_announcements_detail_page.dart';
import 'employee_profile/tasks_detail_page.dart';
import 'employee_profile/start_of_day_page.dart';
import 'employee_profile/end_of_day_page.dart';
import 'employee_profile/projects_page.dart';
import 'employee_profile/contact_support_detail_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ScrollController _scrollController = ScrollController();
  bool _showBackToTopButton = false;

  @override
  void initState() {
    super.initState();
    UserProfileManager.syncWithApi();
    _scrollController.addListener(() {
      bool show = _scrollController.offset > 100;
      if (show != _showBackToTopButton) {
        setState(() {
          _showBackToTopButton = show;
        });
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    const navBarBgColor = Color(0xFF0F3966);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: navBarBgColor,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Employee Profile',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<Map<String, dynamic>>(
        valueListenable: UserProfileManager.profileNotifier,
        builder: (context, profileData, _) {
          return RefreshIndicator(
            onRefresh: () async {
              await UserProfileManager.syncWithApi();
            },
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Cleanly Separated Employee Header Card ---
                  EmployeeHeaderCard(profileData: profileData),
                  const SizedBox(height: 24),

                  // --- Navigation Cards ---
                  _buildNavigationCard(context, title: 'Attendance', icon: Icons.calendar_month_rounded, iconColor: const Color(0xFF3B82F6), destinationPage: const AttendanceDetailPage()),
                  const SizedBox(height: 10),
                  _buildNavigationCard(context, title: 'Payroll', icon: Icons.request_quote_rounded, iconColor: const Color(0xFFF97316), destinationPage: const PayrollPage()),
                  const SizedBox(height: 10),
                  _buildNavigationCard(context, title: 'Assets', icon: Icons.devices_rounded, iconColor: const Color(0xFF8B5CF6), destinationPage: const AssetsPage()),
                  const SizedBox(height: 10),
                  _buildNavigationCard(context, title: 'Announcement', icon: Icons.campaign_rounded, iconColor: const Color(0xFF10B981), destinationPage: const NewsAnnouncementsDetailPage()),
                  const SizedBox(height: 10),
                  _buildNavigationCard(context, title: 'Task', icon: Icons.task_alt_rounded, iconColor: const Color(0xFF06B6D4), destinationPage: const TasksDetailPage()),
                  const SizedBox(height: 10),
                  _buildNavigationCard(context, title: 'Start of Day', icon: Icons.wb_sunny_rounded, iconColor: const Color(0xFFEAB308), destinationPage: const StartOfDayPage()),
                  const SizedBox(height: 10),
                  _buildNavigationCard(context, title: 'End of Day', icon: Icons.nightlight_round, iconColor: const Color(0xFF6366F1), destinationPage: const EndOfDayPage()),
                  const SizedBox(height: 10),
                  _buildNavigationCard(context, title: 'Projects', icon: Icons.work_outline_rounded, iconColor: const Color(0xFFEC4899), destinationPage: const ProjectsPage()),
                  const SizedBox(height: 10),
                  _buildNavigationCard(context, title: 'Help Desk', icon: Icons.support_agent_rounded, iconColor: const Color(0xFF0F3966), destinationPage: const ContactSupportDetailPage()),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: _showBackToTopButton
          ? FloatingActionButton(
        mini: true,
        backgroundColor: navBarBgColor,
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: _scrollToTop,
        child: const Icon(Icons.arrow_upward_rounded, size: 20),
      )
          : null,
    );
  }

  Widget _buildNavigationCard(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Color iconColor,
        required Widget destinationPage,
      }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => destinationPage),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}