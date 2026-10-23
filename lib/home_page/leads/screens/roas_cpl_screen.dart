import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../utils/lead_status_helper.dart';
import '../widgets/lead_widgets.dart';

class RoasCplScreen extends StatelessWidget {
  final LeadState leadState;

  const RoasCplScreen({super.key, required this.leadState});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ROAS & CPL Analytics'),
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
          if (leadState.isLoading && leadState.campaignStats.isEmpty) {
            return ListView.builder(
              itemCount: 5,
              itemBuilder: (context, index) => const ShimmerSkeletonItem(),
            );
          }
          if (leadState.errorMessage != null && leadState.campaignStats.isEmpty) {
            return ErrorRetryCard(
              errorMessage: leadState.errorMessage!,
              onRetry: () => leadState.loadData(),
            );
          }

          final stats = leadState.campaignStats;
          double totalSpend = 0;
          int totalLeadsCount = 0;
          double weightedRoasSum = 0;

          for (final s in stats) {
            totalSpend += s.adSpend;
            totalLeadsCount += s.leadsCount;
            weightedRoasSum += s.roas * s.leadsCount;
          }

          final avgCpl = totalLeadsCount > 0 ? totalSpend / totalLeadsCount : 0.0;
          final avgRoas = totalLeadsCount > 0 ? weightedRoasSum / totalLeadsCount : 0.0;

          // Best & Worst
          CampaignStats? bestRoas;
          CampaignStats? worstRoas;
          CampaignStats? bestCpl;
          CampaignStats? worstCpl;

          if (stats.isNotEmpty) {
            bestRoas = stats.reduce((a, b) => a.roas > b.roas ? a : b);
            worstRoas = stats.reduce((a, b) => a.roas < b.roas ? a : b);
            bestCpl = stats.reduce((a, b) => a.cpl < b.cpl ? a : b);
            worstCpl = stats.reduce((a, b) => a.cpl > b.cpl ? a : b);
          }

          // Source grouping
          final sourceMap = <LeadSource, List<CampaignStats>>{};
          for (final s in stats) {
            sourceMap.putIfAbsent(s.source, () => []).add(s);
          }

          return RefreshIndicator(
            onRefresh: leadState.refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (leadState.isOffline) const OfflineBanner(),
                _buildSummaryCards(context, totalSpend, totalLeadsCount, avgCpl, avgRoas, scheme),
                const SizedBox(height: 20),
                if (bestRoas != null && bestCpl != null)
                  _buildHighlights(context, bestRoas, worstRoas!, bestCpl, worstCpl!, scheme),
                const SizedBox(height: 20),
                _buildSourceComparison(context, sourceMap, scheme),
                const SizedBox(height: 20),
                const Text('All Campaigns', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final campaign in stats)
                  _CampaignCard(stat: campaign),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context, double spend, int leads, double cpl, double roas, ColorScheme scheme) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _summaryCard(context, 'Total Ad Spend', '\u20B9${spend.toStringAsFixed(0)}', Icons.monetization_on, Colors.purple),
        _summaryCard(context, 'Total Leads', '$leads', Icons.group, scheme.primary),
        _summaryCard(context, 'Average CPL', '\u20B9${cpl.toStringAsFixed(1)}', Icons.analytics, Colors.teal),
        _summaryCard(context, 'Average ROAS', '${roas.toStringAsFixed(2)}x', Icons.star, Colors.amber.shade800),
      ],
    );
  }

  Widget _summaryCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighlights(BuildContext context, CampaignStats bestRoas, CampaignStats worstRoas, CampaignStats bestCpl, CampaignStats worstCpl, ColorScheme scheme) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Performance Highlights', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(height: 20),
            _highlightRow(Icons.trending_up, 'Best ROAS', bestRoas.campaignName, '${bestRoas.roas}x', Colors.green),
            const SizedBox(height: 10),
            _highlightRow(Icons.trending_down, 'Lowest ROAS', worstRoas.campaignName, '${worstRoas.roas}x', Colors.red),
            const SizedBox(height: 10),
            _highlightRow(Icons.savings, 'Lowest CPL (Best)', bestCpl.campaignName, '\u20B9${bestCpl.cpl}', Colors.teal),
            const SizedBox(height: 10),
            _highlightRow(Icons.money_off, 'Highest CPL (Worst)', worstCpl.campaignName, '\u20B9${worstCpl.cpl}', Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _highlightRow(IconData icon, String title, String campaign, String metric, Color color) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
              Text(campaign, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        Text(metric, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildSourceComparison(BuildContext context, Map<LeadSource, List<CampaignStats>> sourceMap, ColorScheme scheme) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Source-wise Performance', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(height: 20),
            for (final source in LeadSource.values)
              if (sourceMap.containsKey(source)) ...[
                Builder(
                  builder: (context) {
                    final list = sourceMap[source]!;
                    final spend = list.fold(0.0, (s, c) => s + c.adSpend);
                    final leads = list.fold(0, (s, c) => s + c.leadsCount);
                    final avgCpl = leads > 0 ? spend / leads : 0.0;
                    final sourceColor = LeadStatusHelper.getSourceColor(source);

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Container(width: 12, height: 12, decoration: BoxDecoration(color: sourceColor, shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              LeadStatusHelper.getSourceLabel(source),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Text('$leads leads  |  \u20B9${avgCpl.toStringAsFixed(0)} CPL', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                        ],
                      ),
                    );
                  },
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _CampaignCard extends StatelessWidget {
  final CampaignStats stat;

  const _CampaignCard({required this.stat});

  @override
  Widget build(BuildContext context) {
    final sourceColor = LeadStatusHelper.getSourceColor(stat.source);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    stat.campaignName,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: sourceColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    LeadStatusHelper.getSourceLabel(stat.source),
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: sourceColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _metric('Spend', '\u20B9${stat.adSpend.toStringAsFixed(0)}'),
                _metric('Leads', '${stat.leadsCount}'),
                _metric('CPL', '\u20B9${stat.cpl.toStringAsFixed(1)}'),
                _metric('ROAS', '${stat.roas}x', isHighlight: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(String label, String value, {bool isHighlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isHighlight ? Colors.green.shade700 : null,
          ),
        ),
      ],
    );
  }
}
