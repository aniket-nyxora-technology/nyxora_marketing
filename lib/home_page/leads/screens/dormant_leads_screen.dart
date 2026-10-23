import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../utils/lead_status_helper.dart';
import '../widgets/lead_widgets.dart';
import 'lead_detail_screen.dart';

class DormantLeadsScreen extends StatelessWidget {
  final LeadState leadState;

  const DormantLeadsScreen({super.key, required this.leadState});

  Future<void> _openWhatsApp(BuildContext context, Lead lead) async {
    final phone = lead.phone;
    if (phone == null || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No phone number available for this lead.')));
      return;
    }
    var digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 10) digits = '91$digits';
    final message = Uri.encodeComponent(
      'Hi ${lead.name}, we noticed you haven\'t had a chance to review our proposal. Are you available for a quick discussion this week?',
    );
    final url = Uri.parse('https://wa.me/$digits?text=$message');
    try {
      final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open WhatsApp.')));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open WhatsApp.')));
      }
    }
  }

  void _showNudgeSheet(BuildContext context, Lead lead) {
    final scheme = Theme.of(context).colorScheme;
    final message = 'Hi ${lead.name}, we noticed you haven\'t had a chance to review our proposal. Are you available for a quick discussion this week?';

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Send Nudge to ${lead.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text('WhatsApp Message Preview:', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(message, style: const TextStyle(fontSize: 13)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  _openWhatsApp(context, lead);
                },
                icon: const Icon(Icons.chat),
                label: const Text('Open WhatsApp with Prefilled Message'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dormant Leads'),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                label: const Text('Sample data', style: TextStyle(fontSize: 11)),
                backgroundColor: scheme.primaryContainer,
                labelStyle: TextStyle(color: scheme.onPrimaryContainer),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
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

          final dormant = leadState.dormantLeads;

          if (dormant.isEmpty) {
            return const EmptyStateWidget(
              title: 'No dormant leads',
              message: 'All leads have had recent activity in the last 14 days.',
            );
          }

          return RefreshIndicator(
            onRefresh: () async => leadState.refresh(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (leadState.isOffline) const OfflineBanner(),
                Text(
                  '${dormant.length} lead${dormant.length == 1 ? '' : 's'} with no activity for 14+ days',
                  style: TextStyle(fontWeight: FontWeight.bold, color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                for (final lead in dormant)
                  Card(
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
                                LeadStatusBadge(status: lead.status),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Last activity: ${LeadStatusHelper.formatTimeAgo(lead.lastActivityAt ?? lead.createdAt)}',
                              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => _showNudgeSheet(context, lead),
                                  icon: const Icon(Icons.notifications_active_outlined, size: 16),
                                  label: const Text('Send nudge'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
