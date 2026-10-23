import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../utils/lead_status_helper.dart';
import '../widgets/lead_action_sheets.dart';
import '../widgets/lead_card.dart';
import '../widgets/lead_stage_sheet.dart';
import '../widgets/lead_widgets.dart';
import 'lead_detail_screen.dart';

class PipelineScreen extends StatelessWidget {
  final LeadState leadState;

  const PipelineScreen({super.key, required this.leadState});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: leadState,
      builder: (context, _) {
        final byStatus = <LeadStatus, List<Lead>>{
          for (final s in LeadStatus.values) s: <Lead>[],
        };
        for (final lead in leadState.leads) {
          byStatus[lead.status]!.add(lead);
        }
        for (final list in byStatus.values) {
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        }

        return DefaultTabController(
          length: LeadStatus.values.length,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Pipeline'),
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: scheme.onPrimary,
                unselectedLabelColor: scheme.onPrimary.withValues(alpha: 0.7),
                indicatorColor: scheme.onPrimary,
                tabs: [
                  for (final s in LeadStatus.values)
                    Tab(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(LeadStatusHelper.getStatusLabel(s)),
                          const SizedBox(width: 6),
                          Badge(
                            label: Text('${byStatus[s]!.length}'),
                            backgroundColor: scheme.onPrimary,
                            textColor: scheme.primary,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            body: Column(
              children: [
                if (leadState.isOffline) const OfflineBanner(),
                _SummaryBar(byStatus: byStatus),
                Expanded(
                  child: TabBarView(
                    children: [
                      for (final s in LeadStatus.values) _buildStage(context, s, byStatus[s]!),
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

  Widget _buildStage(BuildContext context, LeadStatus status, List<Lead> leads) {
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
    if (leads.isEmpty) {
      return EmptyStateWidget(
        title: 'No ${LeadStatusHelper.getStatusLabel(status)} leads',
        message: 'Leads you move to this stage will appear here.',
      );
    }

    return RefreshIndicator(
      onRefresh: leadState.refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
        itemCount: leads.length,
        itemBuilder: (context, index) {
          final lead = leads[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              LeadCard(
                lead: lead,
                assigneeName: leadState.teamMemberName(lead.assignedTo),
                onTap: () => _open(context, lead),
                onAction: (action) => handleLeadAction(context, leadState, lead, action),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: TextButton.icon(
                  onPressed: () => showMoveToStageSheet(context, leadState: leadState, lead: lead),
                  icon: const Icon(Icons.drive_file_move_outline, size: 18),
                  label: const Text('Move to stage'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _open(BuildContext context, Lead lead) {
    if (!lead.isRead) leadState.markAsRead(lead.id);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LeadDetailScreen(lead: lead, leadState: leadState),
      ),
    );
  }
}

class _SummaryBar extends StatelessWidget {
  final Map<LeadStatus, List<Lead>> byStatus;

  const _SummaryBar({required this.byStatus});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = byStatus.values.fold<int>(0, (sum, list) => sum + list.length);
    if (total == 0) return const SizedBox.shrink();

    final won = byStatus[LeadStatus.Won]!.length;
    final percent = (won * 100 / total).round();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Row(
              children: [
                for (final s in LeadStatus.values)
                  if (byStatus[s]!.isNotEmpty)
                    Expanded(
                      flex: byStatus[s]!.length,
                      child: Container(
                        height: 8,
                        color: LeadStatusHelper.getStatusColor(s, scheme),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$total leads in the pipeline, $won won ($percent%)',
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}