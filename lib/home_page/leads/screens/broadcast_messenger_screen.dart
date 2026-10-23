import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../widgets/lead_widgets.dart';

class BroadcastMessengerScreen extends StatefulWidget {
  final LeadState leadState;

  const BroadcastMessengerScreen({super.key, required this.leadState});

  @override
  State<BroadcastMessengerScreen> createState() => _BroadcastMessengerScreenState();
}

class _BroadcastMessengerScreenState extends State<BroadcastMessengerScreen> {
  String _channel = 'WhatsApp';
  String _segment = 'Hot leads';
  MessageTemplate? _selectedTemplate;
  List<MessageTemplate> _templates = [];
  bool _loadingTemplates = true;

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    final tpls = await widget.leadState.getMessageTemplates();
    if (!mounted) return;
    setState(() {
      _templates = tpls;
      final matching = tpls.where((t) => t.channel == _channel).toList();
      _selectedTemplate = matching.isNotEmpty ? matching.first : (tpls.isNotEmpty ? tpls.first : null);
      _loadingTemplates = false;
    });
  }

  List<Lead> get _recipients {
    final leads = widget.leadState.leads;
    switch (_segment) {
      case 'Hot leads':
        return leads.where((l) => l.score >= 80).toList();
      case 'Dormant leads':
        return widget.leadState.dormantLeads;
      case 'By source':
        return leads.where((l) => l.source == LeadSource.meta).toList();
      case 'By status':
        return leads.where((l) => l.status == LeadStatus.New || l.status == LeadStatus.Contacted).toList();
      default:
        return leads;
    }
  }

  void _showConfirmSheet(BuildContext context) {
    final recipients = _recipients;
    final firstName = recipients.isNotEmpty ? recipients.first.name : 'Valued Lead';
    final rawBody = _selectedTemplate?.body ?? 'Hello {name}';
    final previewText = rawBody.replaceAll('{name}', firstName);
    final scheme = Theme.of(context).colorScheme;

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Confirm Broadcast', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('Channel: $_channel', style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('Segment: $_segment (${recipients.length} recipients)', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            const Text('Message Preview:', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(previewText, style: const TextStyle(fontSize: 13)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Broadcast sending is not enabled in this version.'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                },
                child: const Text('Send Broadcast'),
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
    final recipients = _recipients;
    final firstName = recipients.isNotEmpty ? recipients.first.name : 'Valued Lead';
    final rawBody = _selectedTemplate?.body ?? 'Hello {name}';
    final previewText = rawBody.replaceAll('{name}', firstName);

    // Filter templates matching current channel
    final currentChannelTemplates = _templates.where((t) => t.channel == _channel).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Broadcast Messenger'),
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
      body: _loadingTemplates
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (widget.leadState.isOffline) const OfflineBanner(),
                const Text('Select Channel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'WhatsApp', label: Text('WhatsApp'), icon: Icon(Icons.chat)),
                    ButtonSegment(value: 'SMS', label: Text('SMS'), icon: Icon(Icons.sms)),
                  ],
                  selected: {_channel},
                  onSelectionChanged: (val) {
                    setState(() {
                      _channel = val.first;
                      final matching = _templates.where((t) => t.channel == _channel).toList();
                      _selectedTemplate = matching.isNotEmpty ? matching.first : (_templates.isNotEmpty ? _templates.first : null);
                    });
                  },
                ),
                const SizedBox(height: 20),
                const Text('Select Audience Segment', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey(_segment),
                  initialValue: _segment,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Hot leads', child: Text('Hot leads (Score >= 80)')),
                    DropdownMenuItem(value: 'Dormant leads', child: Text('Dormant leads (14+ days inactive)')),
                    DropdownMenuItem(value: 'By source', child: Text('By source (Meta leads)')),
                    DropdownMenuItem(value: 'By status', child: Text('By status (New & Contacted)')),
                  ],
                  onChanged: (val) => setState(() => _segment = val ?? 'Hot leads'),
                ),
                const SizedBox(height: 20),
                const Text('Select Message Template', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                DropdownButtonFormField<MessageTemplate>(
                  key: ValueKey(_selectedTemplate),
                  initialValue: _selectedTemplate,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  items: [
                    for (final tpl in currentChannelTemplates)
                      DropdownMenuItem(value: tpl, child: Text('${tpl.title} (${tpl.channel})')),
                  ],
                  onChanged: (val) => setState(() => _selectedTemplate = val),
                ),
                const SizedBox(height: 20),
                Card(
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
                            const Text('Message Preview', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            Chip(label: Text('${recipients.length} recipients')),
                          ],
                        ),
                        const Divider(height: 20),
                        Text(
                          previewText,
                          style: const TextStyle(fontSize: 14, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: recipients.isEmpty ? null : () => _showConfirmSheet(context),
                    icon: const Icon(Icons.send),
                    label: const Text('Review and Send'),
                  ),
                ),
              ],
            ),
    );
  }
}
