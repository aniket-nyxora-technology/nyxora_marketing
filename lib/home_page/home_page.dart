import 'package:flutter/material.dart';

import '../login_page/login_page.dart';
import '../services/user_profile_manager.dart';
import 'dashboard.dart';
import 'profile.dart';
import 'analytics.dart';
import 'utm.dart';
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
import 'three_line_drawer/log_out_view.dart';
import 'employee_profile/attendance_detail_page.dart';
import 'employee_profile/payroll_page.dart';
import 'attendance_service.dart';
import 'notification_service.dart';
import '../services/api_service.dart';
import 'leads/utils/lead_feature_flags.dart';
import 'leads/screens/leads_home_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentBottomNavIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final NotificationService _notificationService = NotificationService();
  bool _showUnreadNotificationsOnly = false;

  @override
  void initState() {
    super.initState();
    UserProfileManager.initialize();
    _refreshNotifications();
  }

  Future<void> _refreshNotifications({bool? unreadOnly}) async {
    try {
      await _notificationService.fetchNotifications(
        unreadOnly: unreadOnly ?? _showUnreadNotificationsOnly,
      );
    } catch (error) {
      debugPrint('Could not load notifications: $error');
    }
  }

  Future<bool> _deleteNotification(AppNotification notification) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete notification?'),
        content: Text('Delete "${notification.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;
    try {
      await _notificationService.deleteNotification(notification.id);
      return true;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not delete notification: $error'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return false;
    }
  }

  String _timeAgo(DateTime timestamp) {
    final difference = DateTime.now().difference(timestamp);
    if (difference.isNegative || difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return '${timestamp.day.toString().padLeft(2, '0')}/'
        '${timestamp.month.toString().padLeft(2, '0')}/'
        '${timestamp.year}';
  }

  (IconData, Color) _categoryStyle(NotificationCategory category) {
    return switch (category) {
      NotificationCategory.attendance => (
        Icons.fact_check_outlined,
        const Color(0xFF2563EB),
      ),
      NotificationCategory.leads => (
        Icons.person_search_outlined,
        const Color(0xFF7C3AED),
      ),
      NotificationCategory.clients => (
        Icons.business_outlined,
        const Color(0xFF0891B2),
      ),
      NotificationCategory.announcement => (
        Icons.campaign_outlined,
        const Color(0xFF2563EB),
      ),
      NotificationCategory.warning => (
        Icons.warning_amber_rounded,
        const Color(0xFFF97316),
      ),
      NotificationCategory.success => (
        Icons.check_circle_outline_rounded,
        const Color(0xFF059669),
      ),
      NotificationCategory.info => (
        Icons.info_outline_rounded,
        const Color(0xFF0D9488),
      ),
      NotificationCategory.employee => (
        Icons.notifications_active_outlined,
        const Color(0xFF64748B),
      ),
    };
  }

  Widget _buildNotificationSheet() {
    return SafeArea(
      top: false,
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.72,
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
            AnimatedBuilder(
              animation: _notificationService,
              builder: (context, _) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Notifications',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_notificationService.unreadCount} unread',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh notifications',
                      onPressed: _notificationService.isLoading
                          ? null
                          : _refreshNotifications,
                      icon: _notificationService.isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF0D9488),
                              ),
                            )
                          : const Icon(Icons.refresh_rounded),
                    ),
                    if (_notificationService.unreadCount > 0)
                      TextButton(
                        onPressed: _markAllNotificationsRead,
                        child: const Text('Mark all read'),
                      ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: Color(0xFF64748B),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: !_showUnreadNotificationsOnly,
                    onSelected: _notificationService.isLoading
                        ? null
                        : (selected) {
                            if (!selected) return;
                            setState(
                              () => _showUnreadNotificationsOnly = false,
                            );
                            _refreshNotifications(unreadOnly: false);
                          },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Unread'),
                    selected: _showUnreadNotificationsOnly,
                    onSelected: _notificationService.isLoading
                        ? null
                        : (selected) {
                            if (!selected) return;
                            setState(() => _showUnreadNotificationsOnly = true);
                            _refreshNotifications(unreadOnly: true);
                          },
                  ),
                ],
              ),
            ),
            AnimatedBuilder(
              animation: _notificationService,
              builder: (context, _) {
                if (_notificationService.errorMessage == null ||
                    _notificationService.notifications.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Refresh failed: ${_notificationService.errorMessage}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFFB91C1C),
                      ),
                    ),
                  ),
                );
              },
            ),
            const Divider(color: Color(0xFFE2E8F0), height: 1),
            Expanded(
              child: AnimatedBuilder(
                animation: _notificationService,
                builder: (context, _) {
                  if (_notificationService.isLoading &&
                      _notificationService.notifications.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF0D9488),
                      ),
                    );
                  }
                  if (_notificationService.errorMessage != null &&
                      _notificationService.notifications.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.notifications_off_outlined,
                              size: 42,
                              color: Color(0xFF94A3B8),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _notificationService.errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: _refreshNotifications,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  if (_notificationService.notifications.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.notifications_off_outlined,
                            size: 48,
                            color: Color(0xFFCBD5E1),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'All caught up!',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'No notifications to display.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: _refreshNotifications,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _notificationService.notifications.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final notification =
                            _notificationService.notifications[index];
                        final (icon, color) = _categoryStyle(
                          notification.category,
                        );
                        final card = Material(
                          color: notification.isRead
                              ? const Color(0xFFF8FAFC)
                              : const Color(0xFFF0FDFA),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: notification.isRead
                                ? null
                                : () => _markNotificationRead(notification),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: notification.isRead
                                      ? const Color(0xFFE2E8F0)
                                      : const Color(0xFF99F6E4),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(icon, size: 18, color: color),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                notification.title,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF0F172A),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              _timeAgo(notification.timestamp),
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                color: Color(0xFF94A3B8),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (notification
                                            .message
                                            .isNotEmpty) ...[
                                          const SizedBox(height: 3),
                                          Text(
                                            notification.message,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: Color(0xFF64748B),
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                        if (!notification.isRead) ...[
                                          const SizedBox(height: 5),
                                          const Text(
                                            'Tap to mark as read',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Color(0xFF0F766E),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (!notification.isRead)
                                    const Padding(
                                      padding: EdgeInsets.only(left: 8, top: 5),
                                      child: Icon(
                                        Icons.circle,
                                        size: 8,
                                        color: Color(0xFF0D9488),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                        if (!notification.isServerBacked) return card;
                        return Dismissible(
                          key: ValueKey('notification-${notification.id}'),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (_) =>
                              _deleteNotification(notification),
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                          child: card,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _markNotificationRead(AppNotification notification) async {
    try {
      await _notificationService.markAsRead(notification.id);
      if (_showUnreadNotificationsOnly) {
        await _notificationService.fetchNotifications(unreadOnly: true);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not mark notification as read: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _markAllNotificationsRead() async {
    try {
      await _notificationService.markAllAsRead();
      if (_showUnreadNotificationsOnly) {
        await _notificationService.fetchNotifications(unreadOnly: true);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not mark all notifications as read: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String get _dayWish {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'Good Morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Good Afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'Good Evening';
    } else {
      return 'Good Night';
    }
  }

  // String get _dayWishEmoji {
  //   final hour = DateTime.now().hour;
  //   if (hour >= 5 && hour < 12) {
  //     return '☀️';
  //   } else if (hour >= 12 && hour < 17) {
  //     return '🌤️';
  //   } else if (hour >= 17 && hour < 21) {
  //     return '🌆';
  //   } else {
  //     return '🌙';
  //   }
  // }

  void _openNotificationsModal() {
    _refreshNotifications();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildNotificationSheet(),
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
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 28),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: ValueListenableBuilder<Map<String, dynamic>>(
          valueListenable: UserProfileManager.profileNotifier,
          builder: (context, profile, _) {
            final employeeName = profile['name']?.toString().trim();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _dayWish,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFFBDD2ED),
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  employeeName == null || employeeName.isEmpty
                      ? 'Employee'
                      : employeeName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          AnimatedBuilder(
            animation: _notificationService,
            builder: (context, _) => InkWell(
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
                  if (_notificationService.unreadCount > 0)
                    Positioned(
                      top: -2,
                      right: -3,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 16),
                        height: 16,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: navBarBgColor, width: 1.5),
                        ),
                        child: Text(
                          _notificationService.unreadCount > 99
                              ? '99+'
                              : '${_notificationService.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ValueListenableBuilder<Map<String, dynamic>>(
              valueListenable: UserProfileManager.profileNotifier,
              builder: (context, profile, _) {
                final avatarUrl = UserProfileManager.resolveAvatarUrl(
                  profile['avatar_url'],
                );
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfilePage(),
                      ),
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
                        child: CircleAvatar(
                          radius: 17,
                          child: avatarUrl == null
                              ? const Icon(
                                  Icons.person_outline_rounded,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : Image.network(
                                  avatarUrl,
                                  width: 30,
                                  height: 30,
                                  fit: BoxFit.cover,
                                  frameBuilder: (context, child, frame, sync) =>
                                      ClipOval(child: child),
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.person_outline_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                        ),
                      ),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          shape: BoxShape.circle,
                          border: Border.all(color: navBarBgColor, width: 1.5),
                        ),
                      ),
                    ],
                  ),
                );
              },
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
                      child: const Icon(
                        Icons.dashboard_customize_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Marketing Suite',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Additional Workspaces',
                          style: TextStyle(
                            color: Color(0xFF8BA6C8),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(color: Color(0xFF1E4B7A), height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  children: [
                    _drawerItem(
                      Icons.link_rounded,
                      'Marketing Users',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MarketingUsersView(),
                          ),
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
                          MaterialPageRoute(
                            builder: (context) => const EmailMarketingView(),
                          ),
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
                          MaterialPageRoute(
                            builder: (context) => const WhatsAppMarketingView(),
                          ),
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
                          MaterialPageRoute(
                            builder: (context) => const SMSMarketingView(),
                          ),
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
                          MaterialPageRoute(
                            builder: (context) => const PlatformsView(),
                          ),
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
                          MaterialPageRoute(
                            builder: (context) => const ChannelsView(),
                          ),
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
                          MaterialPageRoute(
                            builder: (context) => const LeadSourcesView(),
                          ),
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
                          MaterialPageRoute(
                            builder: (context) =>
                                const CampaignObjectivesView(),
                          ),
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
                          MaterialPageRoute(
                            builder: (context) => const CampaignTypesView(),
                          ),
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
                          MaterialPageRoute(
                            builder: (context) => const LeadCaptureView(),
                          ),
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
                          MaterialPageRoute(
                            builder: (context) =>
                                const CaptureFormBuilderView(),
                          ),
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
                          MaterialPageRoute(
                            builder: (context) => const LandingPagesView(),
                          ),
                        );
                      },
                    ),
                    const Divider(color: Color(0xFF1E4B7A), height: 20),
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Text(
                        'LOGISTICS & HR OPS',
                        style: TextStyle(
                          color: Color(0xFF8BA6C8),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    _drawerItem(
                      Icons.how_to_reg_rounded,
                      'Attendance Oversight',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AttendanceDetailPage(),
                          ),
                        );
                      },
                    ),
                    _drawerItem(
                      Icons.payments_outlined,
                      'Payroll Command Center',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PayrollPage(),
                          ),
                        );
                      },
                    ),
                    if (LeadFeatureFlags.showAdvancedLeads) ...[
                      const Divider(color: Color(0xFF1E4B7A), height: 20),
                      _drawerItem(
                        Icons.view_kanban_rounded,
                        'Advanced Leads & Pipeline',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LeadsHomeScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.exit_to_app, color: Colors.redAccent),
                title: const Text(
                  'Log Out',
                  style: TextStyle(color: Colors.redAccent, fontSize: 14),
                ),
                onTap: () {
                  Navigator.pop(context);
                  LogoutDialog.show(
                    context,
                    onConfirmLogout: () async {
                      ApiService.authToken = null;
                      await AttendanceService().clearUserSession();
                      if (context.mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                        );
                      }
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(
        index: _currentBottomNavIndex,
        children: const [
          DashboardView(),
          AnalyticsView(),
          UTMView(),
          AccountView(),
          CampaignView(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBarBgColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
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
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              activeIcon: Icon(Icons.analytics_rounded),
              label: 'Analytics',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.link_rounded),
              activeIcon: Icon(Icons.link_rounded),
              label: 'UTM',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              activeIcon: Icon(Icons.account_balance_wallet_rounded),
              label: 'Accounts',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.campaign_outlined),
              activeIcon: Icon(Icons.campaign_rounded),
              label: 'Campaign',
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, {VoidCallback? onTap}) {
    return ListTile(
      dense: true,
      horizontalTitleGap: 12,
      leading: Icon(icon, color: const Color(0xFF8BA6C8), size: 20),
      title: Text(
        title,
        style: const TextStyle(
          color: Color(0xFFBDD2ED),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: Color(0xFF8BA6C8),
        size: 16,
      ),
      onTap: onTap ?? () => Navigator.pop(context),
    );
  }
}
