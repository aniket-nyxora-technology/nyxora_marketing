import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../utils/lead_status_helper.dart';
import '../utils/lead_time_utils.dart';
import '../widgets/lead_widgets.dart';
import 'lead_detail_screen.dart';

class FollowUpsScreen extends StatelessWidget {
  final LeadState leadState;

  const FollowUpsScreen({super.key, required this.leadState});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Follow-ups'),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      body: ListenableBuilder(
        listenable: leadState,
        builder: (context, _) {
          if (leadState.isLoading && leadState.leads.isEmpty) {
            return ListView.builder(
              itemCount: 5,
              itemBuilder: (context, index) => const ShimmerSkeletonItem(),
            );
          }
          if (leadState.errorMessage != null && leadState.leads.isEmpty) {
            return ErrorRetryCard(
              errorMessage: leadState.errorMessage!,
              onRetry: () => leadState.loadData(),
            );
          }

          final now = DateTime.now();
          final startOfTomorrow = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
          final pending = leadState.allFollowUps.where((e) => !e.followUp.isCompleted).toList();
          final overdue = pending.where((e) => e.followUp.dueDate.isBefore(now)).toList();
          final today = pending
              .where((e) =>
          !e.followUp.dueDate.isBefore(now) && e.followUp.dueDate.isBefore(startOfTomorrow))
              .toList();
          final upcoming = pending.where((e) => !e.followUp.dueDate.isBefore(startOfTomorrow)).toList();
          final untouched = leadState.untouchedLeads;

          if (pending.isEmpty && untouched.isEmpty) {
            return const EmptyStateWidget(
              title: 'No follow-ups',
              message: 'Schedule a follow-up from any lead and it will show up here.',
            );
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (leadState.isOffline) const OfflineBanner(),
              if (untouched.isNotEmpty) _UntouchedCard(leads: untouched, leadState: leadState),
              ..._section(context, 'Overdue', overdue, scheme.error),
              ..._section(context, 'Today', today, scheme.primary),
              ..._section(context, 'Upcoming', upcoming, scheme.onSurfaceVariant),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _section(BuildContext context, String title, List<LeadFollowUp> items, Color color) {
    if (items.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
        child: Text(
          '$title (${items.length})',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color),
        ),
      ),
      for (final entry in items)
        _FollowUpCard(entry: entry, leadState: leadState, accent: color),
    ];
  }
}

class _FollowUpCard extends StatelessWidget {
  final LeadFollowUp entry;
  final LeadState leadState;
  final Color accent;

  const _FollowUpCard({required this.entry, required this.leadState, required this.accent});

  @override
  Widget build(BuildContext context) {
    final lead = entry.lead;
    final followUp = entry.followUp;
    final isOverdue = followUp.dueDate.isBefore(DateTime.now());

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LeadDetailScreen(lead: lead, leadState: leadState),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      lead.name,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    isOverdue ? formatOverdue(followUp.dueDate) : formatDue(followUp.dueDate),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accent),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                LeadStatusHelper.getSourceLabel(lead.source),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: LeadStatusHelper.getSourceColor(lead.source),
                ),
              ),
              const SizedBox(height: 8),
              Text(followUp.note, style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  PopupMenuButton<Duration>(
                    tooltip: 'Snooze',
                    onSelected: (by) => leadState.snoozeFollowUp(lead.id, followUp.id, by),
                    itemBuilder: (context) => <PopupMenuEntry<Duration>>[
                      const PopupMenuItem(value: Duration(hours: 1), child: Text('Snooze 1 hour')),
                      const PopupMenuItem(value: Duration(hours: 4), child: Text('Snooze 4 hours')),
                      const PopupMenuItem(value: Duration(days: 1), child: Text('Snooze 1 day')),
                    ],
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.snooze, size: 18),
                          SizedBox(width: 4),
                          Text('Snooze'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      leadState.completeFollowUp(lead.id, followUp.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Follow-up with ${lead.name} marked as done.')),
                      );
                    },
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Done'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UntouchedCard extends StatelessWidget {
  final List<Lead> leads;
  final LeadState leadState;

  const _UntouchedCard({required this.leads, required this.leadState});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hours = LeadState.untouchedThreshold.inHours;
    final count = leads.length;

    return Card(
      color: scheme.errorContainer,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: scheme.onErrorContainer,
        collapsedIconColor: scheme.onErrorContainer,
        leading: Icon(Icons.warning_amber_rounded, color: scheme.onErrorContainer),
        title: Text(
          '$count lead${count == 1 ? '' : 's'} untouched for $hours+ hours',
          style: TextStyle(fontWeight: FontWeight.bold, color: scheme.onErrorContainer),
        ),
        subtitle: Text(
          'Contact these leads first',
          style: TextStyle(color: scheme.onErrorContainer),
        ),
        children: [
          for (final lead in leads.take(5))
            ListTile(
              dense: true,
              textColor: scheme.onErrorContainer,
              iconColor: scheme.onErrorContainer,
              title: Text(lead.name),
              subtitle: Text(LeadStatusHelper.getSourceLabel(lead.source)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LeadDetailScreen(lead: lead, leadState: leadState),
                ),
              ),
            ),
        ],
      ),
    );
  }
}