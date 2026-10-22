import 'package:flutter/material.dart';

import 'employee_data_service.dart';

class AssetsPage extends StatefulWidget {
  const AssetsPage({super.key});

  @override
  State<AssetsPage> createState() => _AssetsPageState();
}

class _AssetsPageState extends State<AssetsPage> {
  Future<void> _applyAssetAction(
    Map<String, dynamic> asset,
    String action,
  ) async {
    final updated = await EmployeeDataService.updateAssetAction(
      assetId: asset['id'].toString(),
      action: action,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated
              ? action == 'return'
                    ? 'Asset return recorded.'
                    : 'Maintenance request submitted.'
              : EmployeeDataService.apiErrorNotifier.value ??
                    'Asset action could not be completed.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Company Issued Assets',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Hardware & Equipment Registry',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
            ),
          ],
        ),
      ),
      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: EmployeeDataService.assetsNotifier,
        builder: (context, assets, _) => assets.isEmpty
            ? const Center(child: Text('No assigned assets available.'))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: assets.length,
                itemBuilder: (context, idx) {
                  final asset = assets[idx];
                  final type = asset['type'] ?? 'Asset';

                  IconData iconData = Icons.devices_rounded;
                  Color iconColor = const Color(0xFF2DD4BF);

                  if (type == 'Laptop') {
                    iconData = Icons.laptop_mac_rounded;
                    iconColor = const Color(0xFF3B82F6);
                  } else if (type == 'Monitor') {
                    iconData = Icons.monitor_rounded;
                    iconColor = const Color(0xFF10B981);
                  } else if (type == 'Phone') {
                    iconData = Icons.phone_android_rounded;
                    iconColor = const Color(0xFFF97316);
                  } else if (type == 'Identity Card') {
                    iconData = Icons.badge_rounded;
                    iconColor = const Color(0xFF8B5CF6);
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: iconColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(iconData, color: iconColor, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                asset['title'] ?? '',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                asset['assetId'] ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF2DD4BF),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                asset['assignedDate'] ?? '',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF16A34A)
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                asset['status']?.toString() ?? '',
                                style: const TextStyle(
                                  color: Color(0xFF22C55E),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'Asset actions',
                              onSelected: (action) =>
                                  _applyAssetAction(asset, action),
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'maintenance',
                                  child: Text('Request maintenance'),
                                ),
                                PopupMenuItem(
                                  value: 'return',
                                  child: Text('Return asset'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
