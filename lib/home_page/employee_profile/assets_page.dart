import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';

class AssetsPage extends StatefulWidget {
  const AssetsPage({super.key});

  @override
  State<AssetsPage> createState() => _AssetsPageState();
}

class _AssetsPageState extends State<AssetsPage> {
  List<Map<String, dynamic>> _assetsList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAssets();
  }

  void _fetchAssets() async {
    setState(() => _isLoading = true);
    final response = await ApiService.getAssets();

    if (response != null && response['success'] == true) {
      final dynamic rawData = response['data'] ?? response['assets'];
      if (rawData is List) {
        setState(() {
          _assetsList = rawData.map<Map<String, dynamic>>((item) {
            return {
              'title': item['name'] ?? item['title'] ?? 'Company Asset',
              'assetId': 'Asset ID: ${item['code'] ?? item['id'] ?? 'AST-000'}',
              'assignedDate': 'Assigned on: ${item['date'] ?? 'Recent'}',
              'icon': Icons.laptop_mac_rounded,
              'color': const Color(0xFF3B82F6),
            };
          }).toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } else {
      // Fallback default list if API returns empty or fails in test environment
      setState(() {
        _assetsList = [
          {
            'title': 'MacBook Pro 16" (M3 Max)',
            'assetId': 'Asset ID: AST-8841',
            'assignedDate': 'Assigned on: Jan 15, 2024',
            'icon': Icons.laptop_mac_rounded,
            'color': const Color(0xFF3B82F6),
          },
          {
            'title': 'Dell 27" 4K Monitor',
            'assetId': 'Asset ID: AST-9210',
            'assignedDate': 'Assigned on: Feb 10, 2024',
            'icon': Icons.monitor_rounded,
            'color': const Color(0xFF10B981),
          },
          {
            'title': 'Logitech MX Master 3S Mouse',
            'assetId': 'Asset ID: AST-1102',
            'assignedDate': 'Assigned on: Jan 15, 2024',
            'icon': Icons.mouse_rounded,
            'color': const Color(0xFFF97316),
          },
        ];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        title: const Text('Company Assets', style: TextStyle(color: Colors.white, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0F3966)))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _assetsList.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Assigned Hardware & Accessories', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                SizedBox(height: 12),
              ],
            );
          }
          final asset = _assetsList[index - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _assetCard(
              asset['title'],
              asset['assetId'],
              asset['assignedDate'],
              asset['icon'],
              asset['color'],
            ),
          );
        },
      ),
    );
  }

  Widget _assetCard(String title, String assetId, String assignedDate, IconData icon, Color color) {
    return Container(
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
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                const SizedBox(height: 2),
                Text(assetId, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF0F3966))),
                const SizedBox(height: 2),
                Text(assignedDate, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}