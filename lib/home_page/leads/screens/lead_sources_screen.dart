import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../utils/lead_status_helper.dart';

class LeadSourcesScreen extends StatelessWidget {
  const LeadSourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final sources = [
      {
        'source': LeadSource.meta,
        'name': 'Meta Lead Ads',
        'status': 'Connected & Active',
        'lastLead': '5 mins ago',
        'leadsToday': '18 leads today',
        'description': 'Automatic instant form capture from Facebook & Instagram ad campaigns.',
        'steps': [
          '1. Connect your Meta Business Portfolio account.',
          '2. Select the Facebook Page & Instagram account.',
          '3. Map lead gen forms to Nyxora marketing pipelines.',
          '4. Test connection and verify real-time webhook sync.'
        ],
      },
      {
        'source': LeadSource.indiamart,
        'name': 'IndiaMART',
        'status': 'Connected & Active',
        'lastLead': '25 mins ago',
        'leadsToday': '15 leads today',
        'description': 'Sync buyer enquiries and product RFQs directly from IndiaMART catalogs.',
        'steps': [
          '1. Enter your registered IndiaMART mobile number / API key.',
          '2. Synchronize product categories and buyer locations.',
          '3. Configure auto-assignment rules for sales executives.',
          '4. Enable instant call-back reminders.'
        ],
      },
      {
        'source': LeadSource.justdial,
        'name': 'JustDial',
        'status': 'Connected & Active',
        'lastLead': '1 hour ago',
        'leadsToday': '12 leads today',
        'description': 'Capture direct telephonic enquiries and category searches from JustDial.',
        'steps': [
          '1. Link your JustDial business listing account.',
          '2. Configure keyword tracking and city targets.',
          '3. Set up instant SMS and notification triggers.',
          '4. Review daily inquiry logs.'
        ],
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lead Sources Hub'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: sources.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final item = sources[index];
          final source = item['source'] as LeadSource;
          final color = LeadStatusHelper.getSourceColor(source);
          final icon = LeadStatusHelper.getSourceIcon(source);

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
                                  decoration: const BoxDecoration(
                                    color: Colors.green,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  item['status'] as String,
                                  style: const TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.w600),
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
                      Text('Last lead: ${item['lastLead']}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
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
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Integration update coming soon!')),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Connect'),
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
