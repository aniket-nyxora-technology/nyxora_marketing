import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../utils/lead_status_helper.dart';
import '../widgets/lead_widgets.dart';

class LeadDashboardScreen extends StatefulWidget {
  final LeadState leadState;

  const LeadDashboardScreen({super.key, required this.leadState});

  @override
  State<LeadDashboardScreen> createState() => _LeadDashboardScreenState();
}

class _LeadDashboardScreenState extends State<LeadDashboardScreen> {
  int _trendDays = 7;
  int _touchedPieIndex = -1;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leads Dashboard'),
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
        listenable: widget.leadState,
        builder: (context, _) {
          if (widget.leadState.isLoading && widget.leadState.leads.isEmpty) {
            return ListView.builder(
              itemCount: 5,
              itemBuilder: (context, index) => const ShimmerSkeletonItem(),
            );
          }
          if (widget.leadState.errorMessage != null && widget.leadState.leads.isEmpty) {
            return ErrorRetryCard(
              errorMessage: widget.leadState.errorMessage!,
              onRetry: () => widget.leadState.loadData(),
            );
          }

          return RefreshIndicator(
            onRefresh: widget.leadState.refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (widget.leadState.isOffline) const OfflineBanner(),
                _buildKpiGrid(context, widget.leadState, scheme),
                const SizedBox(height: 20),
                _buildSourcePieCard(context, widget.leadState, scheme),
                const SizedBox(height: 20),
                _buildCampaignBarCard(context, widget.leadState, scheme),
                const SizedBox(height: 20),
                _buildTrendLineCard(context, widget.leadState, scheme),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildKpiGrid(BuildContext context, LeadState state, ColorScheme scheme) {
    final pipelineStr = '\u20B9${state.openPipelineValue.toStringAsFixed(0)}';
    final convStr = '${(state.conversionRate * 100).toStringAsFixed(1)}%';

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _kpiCard(context, 'Total Leads', '${state.totalLeads}', Icons.inbox, scheme.primary),
        _kpiCard(context, "Today's Leads", '${state.todaysLeads}', Icons.today, scheme.secondary),
        _kpiCard(context, 'Conversion Rate', convStr, Icons.trending_up, Colors.green),
        _kpiCard(context, 'Pipeline Value', pipelineStr, Icons.account_balance_wallet, Colors.orange),
      ],
    );
  }

  Widget _kpiCard(BuildContext context, String label, String value, IconData icon, Color color) {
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
                    label,
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSourcePieCard(BuildContext context, LeadState state, ColorScheme scheme) {
    final perSource = state.leadsPerSource;
    final total = state.totalLeads;

    final sections = <PieChartSectionData>[];
    int i = 0;
    perSource.forEach((source, count) {
      if (count > 0) {
        final isTouched = i == _touchedPieIndex;
        final radius = isTouched ? 55.0 : 45.0;
        final color = LeadStatusHelper.getSourceColor(source);
        final pct = total > 0 ? (count / total * 100).toStringAsFixed(0) : '0';
        sections.add(
          PieChartSectionData(
            color: color,
            value: count.toDouble(),
            title: '$pct%',
            radius: radius,
            titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        );
      }
      i++;
    });

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Leads by Source', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: sections.isEmpty
                  ? const Center(child: Text('No lead data available'))
                  : PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback: (FlTouchEvent event, pieTouchResponse) {
                            setState(() {
                              if (!event.isInterestedForInteractions || pieTouchResponse == null || pieTouchResponse.touchedSection == null) {
                                _touchedPieIndex = -1;
                                return;
                              }
                              _touchedPieIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                            });
                          },
                        ),
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: sections,
                      ),
                    ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                for (final source in LeadSource.values)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 10, height: 10, decoration: BoxDecoration(color: LeadStatusHelper.getSourceColor(source), shape: BoxShape.circle)),
                      const SizedBox(width: 4),
                      Text('${LeadStatusHelper.getSourceLabel(source)} (${perSource[source] ?? 0})', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCampaignBarCard(BuildContext context, LeadState state, ColorScheme scheme) {
    final perCampaign = state.leadsPerCampaign;
    final entries = perCampaign.entries.toList();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Leads per Campaign', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: entries.isEmpty
                  ? const Center(child: Text('No campaign data'))
                  : BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: (entries.map((e) => e.value).fold(0, (a, b) => a > b ? a : b) + 5).toDouble(),
                        barTouchData: BarTouchData(enabled: true),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 || idx >= entries.length) return const Text('');
                                final name = entries[idx].key;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    name.length > 8 ? '${name.substring(0, 6)}...' : name,
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                );
                              },
                              reservedSize: 32,
                            ),
                          ),
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: FlGridData(show: true, drawVerticalLine: false),
                        borderData: FlBorderData(show: false),
                        barGroups: [
                          for (int i = 0; i < entries.length; i++)
                            BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: entries[i].value.toDouble(),
                                  color: scheme.primary,
                                  width: 16,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendLineCard(BuildContext context, LeadState state, ColorScheme scheme) {
    final dataMap = state.leadsPerDay(_trendDays);
    final sortedKeys = dataMap.keys.toList()..sort();
    final spots = <FlSpot>[];
    for (int i = 0; i < sortedKeys.length; i++) {
      spots.add(FlSpot(i.toDouble(), dataMap[sortedKeys[i]]!.toDouble()));
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Lead Trend ($_trendDays Days)', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 7, label: Text('7D')),
                    ButtonSegment(value: 30, label: Text('30D')),
                  ],
                  selected: {_trendDays},
                  onSelectionChanged: (val) => setState(() => _trendDays = val.first),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: spots.isEmpty
                  ? const Center(child: Text('No trend data'))
                  : LineChart(
                      LineChartData(
                        gridData: FlGridData(show: true, drawVerticalLine: false),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 || idx >= sortedKeys.length) return const Text('');
                                if (_trendDays == 30 && idx % 5 != 0) return const Text('');
                                final dt = sortedKeys[idx];
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text('${dt.day}/${dt.month}', style: const TextStyle(fontSize: 9)),
                                );
                              },
                              reservedSize: 28,
                            ),
                          ),
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: scheme.secondary,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(show: _trendDays <= 7),
                            belowBarData: BarAreaData(
                              show: true,
                              color: scheme.secondary.withValues(alpha: 0.15),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
