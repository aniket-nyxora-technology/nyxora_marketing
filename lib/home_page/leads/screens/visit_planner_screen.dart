import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../widgets/lead_widgets.dart';

class VisitPlannerScreen extends StatefulWidget {
  final LeadState leadState;

  const VisitPlannerScreen({super.key, required this.leadState});

  @override
  State<VisitPlannerScreen> createState() => _VisitPlannerScreenState();
}

class _VisitPlannerScreenState extends State<VisitPlannerScreen> {
  late Future<List<Visit>> _visitsFuture;

  @override
  void initState() {
    super.initState();
    _visitsFuture = widget.leadState.getTodaysVisits();
  }

  Future<void> _refresh() async {
    setState(() {
      _visitsFuture = widget.leadState.getTodaysVisits();
    });
  }

  Future<void> _openMap(BuildContext context, String address) async {
    final query = Uri.encodeComponent(address);
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    try {
      final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open Maps.')));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open Maps.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit Planner'),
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
          return FutureBuilder<List<Visit>>(
            future: _visitsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return ListView.builder(
                  itemCount: 4,
                  itemBuilder: (context, index) => const ShimmerSkeletonItem(),
                );
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return ErrorRetryCard(
                  errorMessage: 'Could not load visits',
                  onRetry: _refresh,
                );
              }

              final visits = snapshot.data!;
              if (visits.isEmpty) {
                return const EmptyStateWidget(
                  title: 'No visits today',
                  message: 'Scheduled client visits will appear here.',
                );
              }

              // Group by area
              final grouped = <String, List<Visit>>{};
              for (final v in visits) {
                grouped.putIfAbsent(v.area, () => []).add(v);
              }

              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (widget.leadState.isOffline) const OfflineBanner(),
                    _buildMapPlaceholderCard(context, scheme),
                    const SizedBox(height: 16),
                    for (final entry in grouped.entries) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          entry.key,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: scheme.primary),
                        ),
                      ),
                      for (final visit in entry.value)
                        Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        visit.clientName,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        visit.status == VisitStatus.done
                                            ? 'Done'
                                            : (visit.status == VisitStatus.skipped ? 'Skipped' : visit.time),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: visit.status == VisitStatus.done
                                              ? Colors.green
                                              : (visit.status == VisitStatus.skipped ? Colors.red : scheme.primary),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(visit.address, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () => _openMap(context, visit.address),
                                      icon: const Icon(Icons.map, size: 16),
                                      label: const Text('Map'),
                                    ),
                                    const SizedBox(width: 8),
                                    if (visit.status == VisitStatus.planned) ...[
                                      OutlinedButton(
                                        onPressed: () => setState(() => visit.status = VisitStatus.skipped),
                                        child: const Text('Skip'),
                                      ),
                                      const SizedBox(width: 8),
                                      FilledButton(
                                        onPressed: () => setState(() => visit.status = VisitStatus.done),
                                        child: const Text('Mark done'),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildMapPlaceholderCard(BuildContext context, ColorScheme scheme) {
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.map_outlined, size: 48, color: scheme.primary),
            const SizedBox(height: 8),
            const Text(
              'Route Map Overview',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap "Map" on any visit to view directions in Google Maps.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
