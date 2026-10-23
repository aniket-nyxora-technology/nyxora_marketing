import 'package:flutter/material.dart';
import '../state/lead_state.dart';
import '../widgets/lead_widgets.dart';

class AutoAssignRulesScreen extends StatefulWidget {
  final LeadState leadState;

  const AutoAssignRulesScreen({super.key, required this.leadState});

  @override
  State<AutoAssignRulesScreen> createState() => _AutoAssignRulesScreenState();
}

class _AutoAssignRulesScreenState extends State<AutoAssignRulesScreen> {
  void _editCities(BuildContext context, String memberId, String memberName, List<String> currentCities) {
    final controller = TextEditingController(text: currentCities.join(', '));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Cities for $memberName'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Cities (comma separated)',
            hintText: 'e.g. Bangalore, Mumbai',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final newCities = controller.text
                  .split(',')
                  .map((c) => c.trim())
                  .where((c) => c.isNotEmpty)
                  .toList();
              widget.leadState.updateMemberCities(memberId, newCities);
              Navigator.pop(ctx);
              setState(() {});
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto-Assign Rules'),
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
          final members = widget.leadState.teamMembers;

          return RefreshIndicator(
            onRefresh: () async => setState(() {}),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (widget.leadState.isOffline) const OfflineBanner(),
                Card(
                  elevation: 0,
                  color: scheme.primaryContainer.withValues(alpha: 0.3),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: const Padding(
                    padding: EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Note: Auto-assignment rules are currently configured in memory and not actively applied to incoming leads yet.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Assignment Mode', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: widget.leadState.assignMode,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Round robin', child: Text('Round robin')),
                    DropdownMenuItem(value: 'By city', child: Text('By city')),
                    DropdownMenuItem(value: 'By source', child: Text('By source')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      widget.leadState.setAssignMode(val);
                    }
                  },
                ),
                const SizedBox(height: 24),
                const Text('Team Member Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                for (final member in members)
                  Card(
                    elevation: 1,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: scheme.primary.withValues(alpha: 0.15),
                                child: Text(member.name[0], style: TextStyle(color: scheme.primary, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                    Text(member.role, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                                  ],
                                ),
                              ),
                              Switch(
                                value: widget.leadState.memberReceivesLeads[member.id] ?? true,
                                onChanged: (val) => widget.leadState.setMemberReceivesLeads(member.id, val),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Cities: ${(widget.leadState.memberCities[member.id] ?? []).join(', ')}',
                                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _editCities(context, member.id, member.name, widget.leadState.memberCities[member.id] ?? []),
                                icon: const Icon(Icons.edit, size: 16),
                                label: const Text('Edit cities'),
                              ),
                            ],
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
}
