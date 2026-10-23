import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../utils/lead_status_helper.dart';

class LeadSourcesScreen extends StatefulWidget {
  const LeadSourcesScreen({super.key});

  @override
  State<LeadSourcesScreen> createState() => _LeadSourcesScreenState();
}

class _LeadSourcesScreenState extends State<LeadSourcesScreen> {
  final List<Map<String, dynamic>> _sources = [
    {
      'source': LeadSource.meta,
      'name': 'Meta Lead Ads',
      'status': 'Connected',
      'statusColor': Colors.green,
      'lastSync': '5 mins ago',
      'leadsToday': '18 leads today',
      'description': 'Automatic instant form capture from Facebook & Instagram ad campaigns.',
      'steps': [
        '1. Connect your Meta Business Portfolio account.',
        '2. Select the Facebook Page & Instagram account.',
        '3. Map lead gen forms to Nyxora marketing pipelines.',
        '4. Test connection and verify real-time webhook sync.',
      ],
    },
    {
      'source': LeadSource.indiamart,
      'name': 'IndiaMART',
      'status': 'Token expired',
      'statusColor': Colors.orange,
      'lastSync': '3 hours ago',
      'leadsToday': '15 leads today',
      'description': 'Sync buyer enquiries and product RFQs directly from IndiaMART catalogs.',
      'steps': [
        '1. Enter your registered IndiaMART mobile number / API key.',
        '2. Synchronize product categories and buyer locations.',
        '3. Configure auto-assignment rules for sales executives.',
        '4. Enable instant call-back reminders.',
      ],
    },
    {
      'source': LeadSource.justdial,
      'name': 'JustDial',
      'status': 'Not connected',
      'statusColor': Colors.grey,
      'lastSync': 'Never',
      'leadsToday': '0 leads today',
      'description': 'Capture direct telephonic enquiries and category searches from JustDial.',
      'steps': [
        '1. Link your JustDial business listing account.',
        '2. Configure keyword tracking and city targets.',
        '3. Set up instant SMS and notification triggers.',
        '4. Review daily inquiry logs.',
      ],
    },
  ];

  void _testConnection(BuildContext context, String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Testing connection for $name... Coming soon!')),
    );
  }

  void _reconnect(BuildContext context, int index) {
    setState(() {
      _sources[index]['status'] = 'Connected';
      _sources[index]['statusColor'] = Colors.green;
      _sources[index]['lastSync'] = 'Just now';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Successfully reconnected ${_sources[index]['name']}.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lead Sources Hub'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: _sources.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final item = _sources[index];
          final source = item['source'] as LeadSource;
          final color = LeadStatusHelper.getSourceColor(source);
          final icon = LeadStatusHelper.getSourceIcon(source);
          final status = item['status'] as String;
          final statusColor = item['statusColor'] as Color;

          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, color: color, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name'] as String,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: statusColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  status,
                                  style: TextStyle(fontSize: 12, color: statusColor, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item['description'] as String,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Last sync: ${item['lastSync']}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      Text(item['leadsToday'] as String, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          _showSetupGuide(context, item['name'] as String, item['steps'] as List<String>);
                        },
                        icon: const Icon(Icons.help_outline, size: 16),
                        label: const Text('Setup Guide'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => _testConnection(context, item['name'] as String),
                        child: const Text('Test'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: status == 'Token expired' || status == 'Not connected'
                            ? () => _reconnect(context, index)
                            : () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Integration settings updated.')),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: status == 'Token expired' || status == 'Not connected' ? Colors.orange : theme.colorScheme.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(status == 'Token expired' || status == 'Not connected' ? 'Reconnect' : 'Configure'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showSetupGuide(BuildContext context, String sourceName, List<String> steps) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('$sourceName Setup Guide', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(height: 16),
              const SizedBox(height: 8),
              ...steps.map((step) => Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Text(step, style: const TextStyle(fontSize: 14, height: 1.4)),
                  )),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Got it'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
