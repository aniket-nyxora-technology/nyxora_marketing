import 'package:flutter/material.dart';
import '../state/lead_state.dart';
import '../widgets/lead_widgets.dart';

class ReportsScreen extends StatefulWidget {
  final LeadState leadState;

  const ReportsScreen({super.key, required this.leadState});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _reportType = 'Leads summary';
  String _format = 'PDF';
  String _schedule = 'Weekly';
  final TextEditingController _emailController = TextEditingController(text: 'executives@nyxora.in');

  final List<Map<String, String>> _scheduledReports = [
    {
      'title': 'Weekly Leads Summary',
      'schedule': 'Every Monday at 9:00 AM',
      'format': 'PDF',
      'recipients': 'executives@nyxora.in',
    },
    {
      'title': 'Monthly ROAS & CPL Analysis',
      'schedule': '1st of every month',
      'format': 'Excel',
      'recipients': 'finance@nyxora.in',
    },
  ];

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _comingSoon(BuildContext context, String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$action is coming soon in the next update!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Exports'),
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.leadState.isOffline) const OfflineBanner(),
          const Text('Configure Report', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _reportType,
            decoration: InputDecoration(
              labelText: 'Report Type',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            items: const [
              DropdownMenuItem(value: 'Leads summary', child: Text('Leads summary')),
              DropdownMenuItem(value: 'Source performance', child: Text('Source performance')),
              DropdownMenuItem(value: 'Team performance', child: Text('Team performance')),
            ],
            onChanged: (val) => setState(() => _reportType = val ?? 'Leads summary'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _format,
                  decoration: InputDecoration(
                    labelText: 'Format',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'PDF', child: Text('PDF Document')),
                    DropdownMenuItem(value: 'Excel', child: Text('Excel Spreadsheet')),
                  ],
                  onChanged: (val) => setState(() => _format = val ?? 'PDF'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _schedule,
                  decoration: InputDecoration(
                    labelText: 'Schedule',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'None', child: Text('None (One-time)')),
                    DropdownMenuItem(value: 'Weekly', child: Text('Weekly')),
                    DropdownMenuItem(value: 'Monthly', child: Text('Monthly')),
                  ],
                  onChanged: (val) => setState(() => _schedule = val ?? 'Weekly'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            decoration: InputDecoration(
              labelText: 'Email Recipients',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _comingSoon(context, 'Report generation'),
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('Generate'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _comingSoon(context, 'Download'),
                  icon: const Icon(Icons.download),
                  label: const Text('Download'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Text('Scheduled Reports', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          for (final rep in _scheduledReports)
            Card(
              elevation: 1,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.schedule)),
                title: Text(rep['title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${rep['schedule']} \u2022 Format: ${rep['format']}\nTo: ${rep['recipients']}'),
                isThreeLine: true,
              ),
            ),
        ],
      ),
    );
  }
}
