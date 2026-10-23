import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../utils/lead_time_utils.dart';
import '../widgets/lead_widgets.dart';
import 'lead_detail_screen.dart';

enum _NotifTab { all, leads, reminders, system }

_NotifTab _categoryOf(AppNotificationItem n) {
  final type = n.type.toLowerCase();
  if (type.contains('lead')) return _NotifTab.leads;
  if (type.contains('remind') || type.contains('follow')) return _NotifTab.reminders;
  return _NotifTab.system;
}

class NotificationCenterScreen extends StatelessWidget {
  final LeadState leadState;

  const NotificationCenterScreen({super.key, required this.leadState});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: leadState,
      builder: (context, _) {
        final all = leadState.notifications;

        List<AppNotificationItem> itemsFor(_NotifTab tab) =>
            tab == _NotifTab.all ? all : all.where((n) => _categoryOf(n) == tab).toList();

        Widget tabLabel(String label, _NotifTab tab) {
          final unread = itemsFor(tab).where((n) => !n.isRead).length;
          return Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label),
                if (unread > 0) ...[
                  const SizedBox(width: 6),
                  Badge(label: Text('$unread')),
                ],
              ],
            ),
          );
        }

        return DefaultTabController(
          length: _NotifTab.values.length,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Notifications'),
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              actions: [
                if (leadState.unreadNotificationCount > 0)
                  TextButton(
                    onPressed: () => leadState.markAllNotificationsRead(),
                    child: Text('Mark all read', style: TextStyle(color: scheme.onPrimary)),
                  ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: scheme.onPrimary,
                unselectedLabelColor: scheme.onPrimary.withValues(alpha: 0.7),
                indicatorColor: scheme.onPrimary,
                tabs: [
                  tabLabel('All', _NotifTab.all),
                  tabLabel('Leads', _NotifTab.leads),
                  tabLabel('Reminders', _NotifTab.reminders),
                  tabLabel('System', _NotifTab.system),
                ],
              ),
            ),
            body: Column(
              children: [
                if (leadState.isOffline) const OfflineBanner(),
                Expanded(
                  child: TabBarView(
                    children: [
                      for (final tab in _NotifTab.values) _buildList(context, itemsFor(tab)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildList(BuildContext context, List<AppNotificationItem> items) {
    if (leadState.isLoading && leadState.notifications.isEmpty) {
      return ListView.builder(
        itemCount: 5,
        itemBuilder: (context, index) => const ShimmerSkeletonItem(),
      );
    }
    if (leadState.errorMessage != null && leadState.notifications.isEmpty) {
      return ErrorRetryCard(
        errorMessage: leadState.errorMessage!,
        onRetry: () => leadState.loadData(),
      );
    }
    if (items.isEmpty) {
      return const EmptyStateWidget(
        title: 'All caught up',
        message: 'New lead alerts and reminders will show up here.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: items.length,
      itemBuilder: (context, index) => _NotificationTile(item: items[index], leadState: leadState),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotificationItem item;
  final LeadState leadState;

  const _NotificationTile({required this.item, required this.leadState});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final icon = switch (_categoryOf(item)) {
      _NotifTab.leads => Icons.person_add_alt_1_outlined,
      _NotifTab.reminders => Icons.alarm,
      _ => Icons.info_outline,
    };

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => leadState.dismissNotification(item.id),
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 6),
        elevation: item.isRead ? 0 : 2,
        color: item.isRead ? null : scheme.primaryContainer.withValues(alpha: 0.35),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          leading: CircleAvatar(
            backgroundColor: scheme.primary.withValues(alpha: 0.12),
            child: Icon(icon, color: scheme.primary),
          ),
          title: Text(
            item.title,
            style: TextStyle(fontWeight: item.isRead ? FontWeight.w600 : FontWeight.w800),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(item.body),
              const SizedBox(height: 4),
              Text(
                shortTimeAgo(item.timestamp),
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          trailing: item.isRead ? null : Icon(Icons.circle, size: 10, color: scheme.primary),
          onTap: () => _open(context),
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    if (!item.isRead) leadState.markNotificationRead(item.id);
    final lead = leadState.findLeadForNotification(item);
    if (lead == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No lead is linked to this notification.')),
      );
      return;
    }
    if (!lead.isRead) leadState.markAsRead(lead.id);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LeadDetailScreen(lead: lead, leadState: leadState),
      ),
    );
  }
}