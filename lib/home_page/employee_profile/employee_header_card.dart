import 'package:flutter/material.dart';

class EmployeeHeaderCard extends StatelessWidget {
  const EmployeeHeaderCard({super.key});

  @override
  Widget build(BuildContext context) {
    const activeTealColor = Color(0xFF2DD4BF);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F3966), Color(0xFF1E4B7A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F3966).withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Main Content Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: activeTealColor, width: 2),
                    ),
                    child: const CircleAvatar(
                      radius: 32,
                      backgroundImage: NetworkImage(
                        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
                      ),
                    ),
                  ),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 30.0), // Padding to prevent overlap with the top-right button
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Aniket Raj',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Marketing Lead • Emp ID: DOC-2041',
                        style: TextStyle(fontSize: 11, color: Color(0xFFBDD2ED)),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: const [
                          Icon(Icons.email_outlined, size: 13, color: activeTealColor),
                          SizedBox(width: 5),
                          Text(
                            'aniket.raj@nyxora.com',
                            style: TextStyle(
                              fontSize: 11,
                              color: activeTealColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // --- Eye Icon Button Positioned at Top Right Corner ---
          Positioned(
            top: -4,
            right: -4,
            child: IconButton(
              icon: const Icon(Icons.remove_red_eye_rounded, color: activeTealColor, size: 20),
              tooltip: 'View Full Profile Details',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EmployeeDetailsPage()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// FULL EMPLOYEE DETAILS PAGE
// ==========================================
class EmployeeDetailsPage extends StatelessWidget {
  const EmployeeDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        title: const Text('Complete Employee Profile', style: TextStyle(color: Colors.white, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Center(
            child: CircleAvatar(
              radius: 45,
              backgroundImage: NetworkImage(
                'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Aniket Raj',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
          ),
          const Center(
            child: Text(
              'Marketing Lead • Emp ID: DOC-2041',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Personal & Employment Information',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F3966)),
          ),
          const SizedBox(height: 10),
          _detailCard('Date of Joining', 'January 15, 2024', Icons.calendar_today_rounded),
          _detailCard('Department', 'Marketing & Growth', Icons.business_center_rounded),
          _detailCard('Employment Type', 'Full-Time (Permanent)', Icons.badge_rounded),
          _detailCard('Work Email', 'aniket.raj@nyxora.com', Icons.email_rounded),
          _detailCard('Phone Number', '+91 98765 43210', Icons.phone_rounded),
          _detailCard('Residential Address', 'Flat 402, Skyline Residency, Sector 62, Noida, UP - 201301', Icons.location_on_rounded),
          _detailCard('Emergency Contact', 'Rahul Raj (Brother) • +91 91234 56789', Icons.contact_emergency_rounded),
        ],
      ),
    );
  }

  Widget _detailCard(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF0F3966)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}