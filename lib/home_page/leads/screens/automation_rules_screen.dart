import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../widgets/lead_widgets.dart';

class AutomationRulesScreen extends StatefulWidget {
  final LeadState leadState;

  const AutomationRulesScreen({super.key, required this.leadState});

  @override
  State<AutomationRulesScreen> createState() => _AutomationRulesScreenState();
}

class _AutomationRulesScreenState extends State<AutomationRulesScreen> {
  String _trigger = 'Meta';
  String _condition = 'City: Bangalore';
  String _action = 'Assign to Rahul Varma';

  void _addRule() {
    final newRule = AutomationRule(
      id: 'ar_${DateTime.now().millisecondsSinceEpoch}',
      triggerSource: _trigger,
      condition: _condition,
      action: _action,
      isEnabled: true,
    );
    widget.leadState.addAutomationRule(newRule);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Automation rule added successfully (in memory).')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Automation Rules'),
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
          final rules = widget.leadState.automationRules;

          return RefreshIndicator(
            onRefresh: () async => setState(() {}),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (widget.leadState.isOffline) const OfflineBanner(),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Create When / Then Rule', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const Divider(height: 20),
                        DropdownButtonFormField<String>(
                          initialValue: _trigger,
                          decoration: InputDecoration(
                            labelText: 'WHEN (Trigger)',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Meta', child: Text('New lead from Meta')),
                            DropdownMenuItem(value: 'IndiaMART', child: Text('New lead from IndiaMART')),
                            DropdownMenuItem(value: 'JustDial', child: Text('New lead from JustDial')),
                            DropdownMenuItem(value: 'Any', child: Text('New lead from Any source')),
                          ],
                          onChanged: (val) => setState(() => _trigger = val ?? 'Meta'),
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          initialValue: _condition,
                          decoration: InputDecoration(
                            labelText: 'IF (Condition)',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'City: Bangalore', child: Text('City is Bangalore')),
                            DropdownMenuItem(value: 'City: Delhi', child: Text('City is Delhi')),
                            DropdownMenuItem(value: 'Source: Meta', child: Text('Source is Meta')),
                            DropdownMenuItem(value: 'Score > 80', child: Text('Lead Score > 80')),
                          ],
                          onChanged: (val) => setState(() => _condition = val ?? 'City: Bangalore'),
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          initialValue: _action,
                          decoration: InputDecoration(
                            labelText: 'THEN (Action)',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Assign to Rahul Varma', child: Text('Assign to Rahul Varma')),
                            DropdownMenuItem(value: 'Send WhatsApp Welcome', child: Text('Send WhatsApp Welcome template')),
                            DropdownMenuItem(value: 'Create follow-up task', child: Text('Create urgent follow-up task')),
                          ],
                          onChanged: (val) => setState(() => _action = val ?? 'Assign to Rahul Varma'),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _addRule,
                            icon: const Icon(Icons.add),
                            label: const Text('Save Rule'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Saved Automation Rules', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final rule in rules)
                  Card(
                    elevation: 1,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('When: ${rule.triggerSource} | If: ${rule.condition}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                const SizedBox(height: 4),
                                Text('Action: ${rule.action}', style: TextStyle(fontSize: 13, color: scheme.primary)),
                              ],
                            ),
                          ),
                          Switch(
                            value: rule.isEnabled,
                            onChanged: (_) => widget.leadState.toggleAutomationRule(rule.id),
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
