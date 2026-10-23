import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../utils/lead_status_helper.dart';
import '../widgets/lead_widgets.dart';

class WeeklySummaryScreen extends StatelessWidget {
  final LeadState leadState;

  const WeeklySummaryScreen({super.key, required this.leadState});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Summary'),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                label: const Text('Sample summary', style: TextStyle(fontSize: 11)),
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
          final now = DateTime.now();
          final startOfThisWeek = now.subtract(Duration(days: now.weekday - 1));
          final startOfLastWeek = startOfThisWeek.subtract(const Duration(days: 7));

          final thisWeekLeads = leadState.leads.where((l) => l.createdAt.isAfter(startOfLastWeek)).length;
          final lastWeekLeads = leadState.leads.where((l) => l.createdAt.isAfter(startOfLastWeek.subtract(const Duration(days: 7))) && l.createdAt.isBefore(startOfLastWeek)).length;

          // Best source
          final perSource = leadState.leadsPerSource;
          LeadSource? bestSource;
          int maxSourceCount = -1;
          perSource.forEach((s, count) {
            if (count > maxSourceCount) {
              maxSourceCount = count;
              bestSource = s;
            }
          });

          // Most active campaign
          final perCampaign = leadState.leadsPerCampaign;
          String bestCampaign = 'None';
          int maxCampaignCount = -1;
          perCampaign.forEach((c, count) {
            if (count > maxCampaignCount) {
              maxCampaignCount = count;
              bestCampaign = c;
            }
          });

          final untouchedCount = leadState.untouchedLeads.length;
          final overdueCount = leadState.allFollowUps.where((f) => !f.followUp.isCompleted && f.followUp.dueDate.isBefore(now)).length;

          return RefreshIndicator(
            onRefresh: () async => leadState.refresh(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (leadState.isOffline) const OfflineBanner(),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.insights, color: scheme.primary, size: 28),
                            const SizedBox(width: 12),
                            const Text(
                              'Weekly Performance Brief',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        _bulletPoint(
                          'Lead Velocity',
                          'You received $thisWeekLeads leads this week compared to $lastWeekLeads last week (${thisWeekLeads >= lastWeekLeads ? "+${thisWeekLeads - lastWeekLeads}" : "${thisWeekLeads - lastWeekLeads}"}).',
                        ),
                        const SizedBox(height: 12),
                        _bulletPoint(
                          'Top Performing Source',
                          '${bestSource != null ? LeadStatusHelper.getSourceLabel(bestSource!) : "Meta"} is currently leading with $maxSourceCount captured inquiries.',
                        ),
                        const SizedBox(height: 12),
                        _bulletPoint(
                          'Most Active Campaign',
                          '"$bestCampaign" generated the highest engagement volume.',
                        ),
                        const SizedBox(height: 12),
                        _bulletPoint(
                          'Pipeline Attention',
                          'There are $untouchedCount untouched leads and $overdueCount overdue follow-ups requiring immediate action.',
                        ),
                      ],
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

  Widget _bulletPoint(String title, String body) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Text('\u2022 ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 2),
              Text(body, style: const TextStyle(fontSize: 13, height: 1.4, color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }
}
