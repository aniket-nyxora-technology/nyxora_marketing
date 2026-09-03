import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../login_page/login_page.dart';
import 'dashboard.dart';
import 'profile.dart';
import 'analytics.dart';
import 'UTM.dart';
import 'account.dart';
import 'campaign.dart';
import 'three_line_drawer/marketing_users.dart';
import 'three_line_drawer/email_marketing.dart';
import 'three_line_drawer/whatsapp_marketing.dart';
import 'three_line_drawer/sms_marketing.dart';
import 'three_line_drawer/platforms.dart';
import 'three_line_drawer/channels.dart';
import 'three_line_drawer/lead_sources.dart';
import 'three_line_drawer/campaign_objectives.dart';
import 'three_line_drawer/campaign_types.dart';
import 'three_line_drawer/lead_capture.dart';
import 'three_line_drawer/capture_form_builder.dart';
import 'three_line_drawer/landing_pages.dart';
import 'three_line_drawer/log_out_view.dart'; // Import the logout dialog file
import 'package:bazaar_flow/attendance/face_scanner_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentBottomNavIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Attendance State & Daily Lock flags
  bool _hasPunchedInToday = false;
  bool _hasPunchedOutToday = false;
  String? _lastAction;
  String? _attendanceTime;
  String? _attendanceDate;
  String? _attendanceLocation;

  // Dynamic Notification List
  final List<Map<String, dynamic>> _notifications = [
    {
      'id': '1',
      'title': 'Task Incomplete',
      'desc': 'Review Google Ads ROAS attribution is pending review.',
      'time': '10 mins ago',
      'icon': Icons.pending_actions_rounded,
      'color': const Color(0xFFF97316),
    },
  ];

  String _formatTime(DateTime dt) {
    int hour = dt.hour;
    String period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    String h = hour.toString().padLeft(2, '0');
    String m = dt.minute.toString().padLeft(2, '0');
    String s = dt.second.toString().padLeft(2, '0');
    return '$h:$m:$s $period';
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    String day = dt.day.toString().padLeft(2, '0');
    String month = months[dt.month - 1];
    return '$day $month ${dt.year}';
  }

  // Attendance Toggle triggering the live camera face verification
  void _handleAttendanceToggle() async {
    if (_hasPunchedOutToday) return;

    final actionName = !_hasPunchedInToday ? 'Punch In' : 'Punch Out';

    final bool? isVerified = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => FaceScannerScreen(actionTitle: actionName),
      ),
    );

    if (isVerified != true) return;

    final now = DateTime.now();
    final timeStr = _formatTime(now);
    final dateStr = _formatDate(now);
    const locationStr = 'Nyxora HQ, Sector 62, Noida';

    setState(() {
      if (!_hasPunchedInToday) {
        _hasPunchedInToday = true;
        _lastAction = 'Punch In';
        _attendanceTime = timeStr;
        _attendanceDate = dateStr;
        _attendanceLocation = locationStr;

        if (now.hour > 9 || (now.hour == 9 && now.minute > 30)) {
          _notifications.insert(0, {
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'title': 'Late Arrival Alert',
            'desc': 'Punched in at $timeStr (after 9:30 AM shift start).',
            'time': 'Just now',
            'icon': Icons.warning_amber_rounded,
            'color': const Color(0xFFEF4444),
          });
        } else {
          _notifications.insert(0, {
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'title': 'Attendance Punch In',
            'desc': 'Marked at $timeStr ($locationStr)',
            'time': 'Just now',
            'icon': Icons.login_rounded,
            'color': const Color(0xFF0D9488),
          });
        }
      } else if (_hasPunchedInToday && !_hasPunchedOutToday) {
        _hasPunchedOutToday = true;
        _lastAction = 'Punch Out';
        _attendanceTime = timeStr;
        _attendanceDate = dateStr;
        _attendanceLocation = locationStr;

        if (now.hour < 18 || (now.hour == 18 && now.minute < 30)) {
          _notifications.insert(0, {
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'title': 'Early Departure Alert',
            'desc': 'Punched out at $timeStr (before 6:30 PM shift end).',
            'time': 'Just now',
            'icon': Icons.warning_amber_rounded,
            'color': const Color(0xFFF97316),
          });
        } else {
          _notifications.insert(0, {
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'title': 'Attendance Punch Out',
            'desc': 'Marked at $timeStr ($locationStr)',
            'time': 'Just now',
            'icon': Icons.logout_rounded,
            'color': const Color(0xFFDC2626),
          });
        }
      }
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully recorded $_lastAction with face scan'),
          backgroundColor: const Color(0xFF065F46),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openNotificationsModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.70,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 10, bottom: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 6.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Notifications',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_notifications.length}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2563EB),
                                ),
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF64748B)),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: Color(0xFFE2E8F0), height: 1),
                  Expanded(
                    child: _notifications.isEmpty
                        ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_off_outlined, size: 48, color: Color(0xFFCBD5E1)),
                          SizedBox(height: 10),
                          Text(
                            'All caught up!',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'No new notifications to display.',
                            style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                          ),
                        ],
                      ),
                    )
                        : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _notifications.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = _notifications[index];
                        return Dismissible(
                          key: Key(item['id'].toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC2626), size: 22),
                          ),
                          onDismissed: (direction) {
                            setModalState(() {
                              _notifications.removeAt(index);
                            });
                            setState(() {});
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: (item['color'] as Color).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(item['icon'] as IconData, size: 18, color: item['color'] as Color),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            item['title'] as String,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                          Text(
                                            item['time'] as String,
                                            style: const TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8)),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        item['desc'] as String,
                                        style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B), height: 1.3),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (_notifications.isNotEmpty) ...[
                    const Divider(color: Color(0xFFE2E8F0), height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setModalState(() {
                              _notifications.clear();
                            });
                            setState(() {});
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.clear_all_rounded, size: 18, color: Color(0xFFDC2626)),
                          label: const Text(
                            'Clear All Notifications',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: const BorderSide(color: Color(0xFFFCA5A5)),
                            backgroundColor: const Color(0xFFFEF2F2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const navBarBgColor = Color(0xFF0F3966);
    const activeTealColor = Color(0xFF2DD4BF);
    const inactiveIconColor = Color(0xFF8BA6C8);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: navBarBgColor,
        elevation: 1,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 28),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Nyxora Technology',
              style: GoogleFonts.dancingScript(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _openNotificationsModal,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications_outlined,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                  if (_notifications.isNotEmpty)
                    Positioned(
                      top: 1,
                      right: 1,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          shape: BoxShape.circle,
                          border: Border.all(color: navBarBgColor, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              },
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: activeTealColor, width: 2),
                    ),
                    child: const CircleAvatar(
                      radius: 17,
                      backgroundImage: NetworkImage(
                        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
                      ),
                    ),
                  ),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _hasPunchedInToday && !_hasPunchedOutToday
                          ? const Color(0xFF10B981)
                          : const Color(0xFF94A3B8),
                      shape: BoxShape.circle,
                      border: Border.all(color: navBarBgColor, width: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: navBarBgColor,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.dashboard_customize_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Marketing Suite', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        Text('Additional Workspaces', style: TextStyle(color: Color(0xFF8BA6C8), fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(color: Color(0xFF1E4B7A), height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  children: [
                    _drawerItem(
                      Icons.link_rounded,
                      'Marketing Users',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const MarketingUsersView()),
                        );
                      },
                    ),
                    _drawerItem(
                      Icons.mark_email_read_outlined,
                      'Email Marketing',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const EmailMarketingView()),
                        );
                      },
                    ),
                    _drawerItem(
                      Icons.chat_bubble_outline,
                      'WhatsApp Marketing',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const WhatsAppMarketingView()),
                        );
                      },
                    ),
                    _drawerItem(
                      Icons.sms_outlined,
                      'SMS Marketing',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SMSMarketingView()),
                        );
                      },
                    ),
                    _drawerItem(
                      Icons.hub_outlined,
                      'Platforms',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const PlatformsView()),
                        );
                      },
                    ),
                    _drawerItem(
                      Icons.alt_route_outlined,
                      'Channels',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ChannelsView()),
                        );
                      },
                    ),
                    const Divider(color: Color(0xFF1E4B7A), height: 20),
                    _drawerItem(
                      Icons.adjust_rounded,
                      'Lead Sources',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LeadSourcesView()),
                        );
                      },
                    ),
                    _drawerItem(
                      Icons.track_changes_rounded,
                      'Campaign Objectives',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const CampaignObjectivesView()),
                        );
                      },
                    ),
                    _drawerItem(
                      Icons.layers_outlined,
                      'Campaign Types',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const CampaignTypesView()),
                        );
                      },
                    ),
                    _drawerItem(
                      Icons.podcasts_outlined,
                      'Lead Capture',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LeadCaptureView()),
                        );
                      },
                    ),
                    _drawerItem(
                      Icons.dynamic_form_outlined,
                      'Capture Form Builder',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const CaptureFormBuilderView()),
                        );
                      },
                    ),
                    _drawerItem(
                      Icons.web_stories_outlined,
                      'Landing Pages',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LandingPagesView()),
                        );
                      },
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.exit_to_app, color: Colors.redAccent),
                title: const Text('Log Out', style: TextStyle(color: Colors.redAccent, fontSize: 14)),
                onTap: () {
                  Navigator.pop(context); // Close the drawer first
                  LogoutDialog.show(
                    context,
                    onConfirmLogout: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginPage()),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          _buildAttendanceHeaderBar(),
          Expanded(
            child: IndexedStack(
              index: _currentBottomNavIndex,
              children: const [
                DashboardView(),
                AnalyticsView(),
                UTMView(),
                AccountView(),
                CampaignView(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBarBgColor,
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 10, offset: const Offset(0, -3)),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentBottomNavIndex,
          onTap: (index) => setState(() => _currentBottomNavIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: navBarBgColor,
          selectedItemColor: activeTealColor,
          unselectedItemColor: inactiveIconColor,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), activeIcon: Icon(Icons.analytics_rounded), label: 'Analytics'),
            BottomNavigationBarItem(icon: Icon(Icons.link_rounded), activeIcon: Icon(Icons.link_rounded), label: 'UTM'),
            BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), activeIcon: Icon(Icons.account_balance_wallet_rounded), label: 'Accounts'),
            BottomNavigationBarItem(icon: Icon(Icons.campaign_outlined), activeIcon: Icon(Icons.campaign_rounded), label: 'Campaign'),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceHeaderBar() {
    String buttonText = 'Punch In';
    Color buttonColor = const Color(0xFF0D9488);
    bool isButtonEnabled = true;

    if (_hasPunchedInToday && !_hasPunchedOutToday) {
      buttonText = 'Punch Out';
      buttonColor = const Color(0xFFDC2626);
    } else if (_hasPunchedInToday && _hasPunchedOutToday) {
      buttonText = 'Completed Today';
      buttonColor = const Color(0xFF64748B);
      isButtonEnabled = false;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFF1F6FE),
        border: Border(bottom: BorderSide(color: Color(0xFFD4E4FC))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: _lastAction != null
                ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      _lastAction == 'Punch In' ? Icons.login_rounded : Icons.logout_rounded,
                      size: 14,
                      color: _lastAction == 'Punch In' ? const Color(0xFF0D9488) : const Color(0xFFEF4444),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$_lastAction: $_attendanceTime',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _lastAction == 'Punch In' ? const Color(0xFF065F46) : const Color(0xFF991B1B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '$_attendanceDate • $_attendanceLocation',
                  style: const TextStyle(fontSize: 10.5, color: Color(0xFF475569)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            )
                : const Text(
              'No attendance marked today',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontStyle: FontStyle.italic),
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: isButtonEnabled ? _handleAttendanceToggle : null,
            icon: Icon(
              _hasPunchedInToday ? Icons.fingerprint_rounded : Icons.camera_alt_rounded,
              size: 16,
            ),
            label: Text(
              buttonText,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor,
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFCBD5E1),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, {VoidCallback? onTap}) {
    return ListTile(
      dense: true,
      horizontalTitleGap: 12,
      leading: Icon(icon, color: const Color(0xFF8BA6C8), size: 20),
      title: Text(title, style: const TextStyle(color: Color(0xFFBDD2ED), fontSize: 13, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, color: Color(0xFF8BA6C8), size: 16),
      onTap: onTap ?? () => Navigator.pop(context),
    );
  }
}