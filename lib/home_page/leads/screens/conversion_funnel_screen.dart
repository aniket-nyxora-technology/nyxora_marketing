import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../utils/lead_status_helper.dart';
import '../widgets/lead_widgets.dart';

class ConversionFunnelScreen extends StatefulWidget {
  final LeadState leadState;

  const ConversionFunnelScreen({super.key, required this.leadState});

  @override
  State<ConversionFunnelScreen> createState() => _ConversionFunnelScreenState();
}

class _ConversionFunnelScreenState extends State<ConversionFunnelScreen> {
  LeadSource? _selectedSource;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversion Funnel'),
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
          return RefreshIndicator(
            onRefresh: () async => setState(() {}),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (widget.leadState.isOffline) const OfflineBanner(),
                _buildSourceChips(),
                const SizedBox(height: 16),
                FutureBuilder<FunnelStats>(
                  future: widget.leadState.getFunnelStats(source: _selectedSource),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return ErrorRetryCard(
                        errorMessage: 'Could not load funnel stats',
                        onRetry: () => widget.leadState.loadData(),
                      );
                    }

                    final stats = snapshot.data!;
                    return _buildFunnelContent(context, stats, scheme);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSourceChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: const Text('All Sources'),
            selected: _selectedSource == null,
            onSelected: (_) => setState(() => _selectedSource = null),
          ),
          const SizedBox(width: 8),
          for (final source in LeadSource.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(LeadStatusHelper.getSourceLabel(source)),
                selected: _selectedSource == source,
                onSelected: (selected) => setState(() => _selectedSource = selected ? source : null),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFunnelContent(BuildContext context, FunnelStats stats, ColorScheme scheme) {
    final stages = [
      _FunnelStage('Impressions', stats.impressions, Colors.blue.shade300),
      _FunnelStage('Clicks', stats.clicks, Colors.indigo.shade400),
      _FunnelStage('Leads', stats.leads, scheme.primary),
      _FunnelStage('Qualified', stats.qualified, scheme.secondary),
      _FunnelStage('Won', stats.won, Colors.green.shade600),
    ];

    // Compute drop-offs
    final dropOffs = <double>[];
    for (int i = 0; i < stages.length - 1; i++) {
      final prev = stages[i].value;
      final curr = stages[i + 1].value;
      if (prev == 0) {
        dropOffs.add(0.0);
      } else {
        final drop = (1.0 - (curr / prev)) * 100.0;
        dropOffs.add(drop);
      }
    }

    // Find biggest drop
    int maxDropIdx = 0;
    double maxDropVal = -1;
    for (int i = 0; i < dropOffs.length; i++) {
      if (dropOffs[i] > maxDropVal) {
        maxDropVal = dropOffs[i];
        maxDropIdx = i;
      }
    }

    final maxVal = stats.impressions > 0 ? stats.impressions.toDouble() : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Funnel Progression', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                for (int i = 0; i < stages.length; i++) ...[
                  _barRow(stages[i], maxVal, scheme),
                  if (i < dropOffs.length)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          const SizedBox(width: 20),
                          Icon(Icons.arrow_downward, size: 14, color: Colors.grey.shade600),
                          const SizedBox(width: 8),
                          Text(
                            'Drop-off: -${dropOffs[i].toStringAsFixed(1)}%',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.red.shade700),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          color: scheme.primaryContainer.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.insights, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Biggest drop-off: ${stages[maxDropIdx].name} \u2192 ${stages[maxDropIdx + 1].name} (-${maxDropVal.toStringAsFixed(1)}%)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: scheme.onPrimaryContainer),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _barRow(_FunnelStage stage, double maxVal, ColorScheme scheme) {
    final ratio = maxVal > 0 ? (stage.value / maxVal).clamp(0.05, 1.0) : 0.1;

    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(stage.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 28,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              FractionallySizedBox(
                widthFactor: ratio,
                child: Container(
                  height: 28,
                  decoration: BoxDecoration(
                    color: stage.color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Text(
                  '${stage.value}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FunnelStage {
  final String name;
  final int value;
  final Color color;

  const _FunnelStage(this.name, this.value, this.color);
}
