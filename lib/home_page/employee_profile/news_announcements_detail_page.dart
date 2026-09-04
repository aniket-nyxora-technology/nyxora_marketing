import 'package:flutter/material.dart';

class NewsAnnouncementsDetailPage extends StatelessWidget {
  const NewsAnnouncementsDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        title: const Text('News & Announcements', style: TextStyle(color: Colors.white, fontSize: 16)),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18), onPressed: () => Navigator.pop(context)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _announcementCard('Q4 Town Hall Meeting', 'Sep 02, 2026', 'Nyxora Technology is hosting its Q4 Town Hall this coming Friday at 4:00 PM.', Icons.event_available_rounded, const Color(0xFF10B981)),
          const SizedBox(height: 12),
          _announcementCard('Updated Health Insurance Policy', 'Aug 28, 2026', 'Management has upgraded employee medical insurance coverage up to ₹ 5,00,000.', Icons.health_and_safety_rounded, const Color(0xFF3B82F6)),
        ],
      ),
    );
  }

  Widget _announcementCard(String title, String date, String description, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)))),
                      Text(date, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(description, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}