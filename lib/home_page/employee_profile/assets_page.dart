import 'package:flutter/material.dart';

class AssetsPage extends StatelessWidget {
  const AssetsPage({super.key});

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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Assigned Hardware & Accessories', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 12),
          _assetCard('MacBook Pro 16" (M3 Max)', 'Asset ID: AST-8841', 'Assigned on: Jan 15, 2024', Icons.laptop_mac_rounded, const Color(0xFF3B82F6)),
          const SizedBox(height: 12),
          _assetCard('Dell 27" 4K Monitor', 'Asset ID: AST-9210', 'Assigned on: Feb 10, 2024', Icons.monitor_rounded, const Color(0xFF10B981)),
          const SizedBox(height: 12),
          _assetCard('Logitech MX Master 3S Mouse', 'Asset ID: AST-1102', 'Assigned on: Jan 15, 2024', Icons.mouse_rounded, const Color(0xFFF97316)),
        ],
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