import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../widgets/lead_widgets.dart';

class SalesLeaderboardScreen extends StatelessWidget {
  final LeadState leadState;

  const SalesLeaderboardScreen({super.key, required this.leadState});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Leaderboard'),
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
          return FutureBuilder<List<TeamStats>>(
            future: leadState.getTeamStats(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return ListView.builder(
                  itemCount: 5,
                  itemBuilder: (context, index) => const ShimmerSkeletonItem(),
                );
              }
              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                return ErrorRetryCard(
                  errorMessage: 'Could not load leaderboard data',
                  onRetry: () => leadState.loadData(),
                );
              }

              final stats = snapshot.data!;
              // Find Top Closer (most wins) and Most Leads (most leads handled)
              TeamStats? topCloser;
              TeamStats? mostLeads;

              if (stats.isNotEmpty) {
                topCloser = stats.reduce((a, b) => a.won > b.won ? a : b);
                mostLeads = stats.reduce((a, b) => a.leadsHandled > b.leadsHandled ? a : b);
              }

              return RefreshIndicator(
                onRefresh: () async => leadState.refresh(),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (leadState.isOffline) const OfflineBanner(),
                    _buildPodium(context, stats, scheme),
                    const SizedBox(height: 20),
                    const Text('Full Ranking', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    for (int i = 0; i < stats.length; i++)
                      _LeaderboardTile(
                        rank: i + 1,
                        stats: stats[i],
                        isTopCloser: topCloser != null && stats[i].member.id == topCloser.member.id,
                        isMostLeads: mostLeads != null && stats[i].member.id == mostLeads.member.id,
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPodium(BuildContext context, List<TeamStats> stats, ColorScheme scheme) {
    if (stats.length < 3) return const SizedBox.shrink();
    final first = stats[0];
    final second = stats[1];
    final third = stats[2];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Top Performers Podium', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _podiumColumn(context, second, 2, Colors.grey.shade400, 90),
                _podiumColumn(context, first, 1, Colors.amber.shade700, 120),
                _podiumColumn(context, third, 3, Colors.brown.shade400, 70),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _podiumColumn(BuildContext context, TeamStats stats, int rank, Color color, double height) {
    return Column(
      children: [
        CircleAvatar(
          radius: rank == 1 ? 26 : 22,
          backgroundColor: color.withValues(alpha: 0.2),
          child: Text(
            stats.member.name.isNotEmpty ? stats.member.name[0] : '?',
            style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: rank == 1 ? 18 : 16),
          ),
        ),
        const SizedBox(height: 6),
        Text(stats.member.name.split(' ').first, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        Text('${stats.won} wins', style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 8),
        Container(
          width: 75,
          height: height,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            border: Border.all(color: color, width: 2),
          ),
          alignment: Alignment.topCenter,
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            '#$rank',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color),
          ),
        ),
      ],
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  final int rank;
  final TeamStats stats;
  final bool isTopCloser;
  final bool isMostLeads;

  const _LeaderboardTile({
    required this.rank,
    required this.stats,
    required this.isTopCloser,
    required this.isMostLeads,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = stats.weeklyWonTarget > 0 ? (stats.weeklyWon / stats.weeklyWonTarget).clamp(0.0, 1.0) : 0.0;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 30,
              alignment: Alignment.center,
              child: Text(
                '$rank',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: scheme.primary),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: scheme.primary.withValues(alpha: 0.15),
              child: Text(
                stats.member.name.isNotEmpty ? stats.member.name[0] : '?',
                style: TextStyle(color: scheme.primary, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(stats.member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      if (isTopCloser) ...[
                        const SizedBox(width: 6),
                        _badge('Top Closer', Colors.green),
                      ],
                      if (isMostLeads) ...[
                        const SizedBox(width: 6),
                        _badge('Most Leads', Colors.blue),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Leads: ${stats.leadsHandled}  |  Won: ${stats.won}  |  Conv: ${(stats.conversionRate * 100).toStringAsFixed(1)}%',
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 4,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: scheme.secondary,
                  ),
                ),
                Text(
                  '${stats.weeklyWon}/${stats.weeklyWonTarget}',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }
}
