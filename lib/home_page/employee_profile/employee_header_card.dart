import 'package:flutter/material.dart';
import '../../services/user_profile_manager.dart';

class EmployeeHeaderCard extends StatelessWidget {
  final Map<String, dynamic>? profileData;

  const EmployeeHeaderCard({super.key, this.profileData});

  @override
  Widget build(BuildContext context) {
    const activeTealColor = Color(0xFF2DD4BF);

    return ValueListenableBuilder<Map<String, dynamic>>(
      valueListenable: UserProfileManager.profileNotifier,
      builder: (context, currentProfile, _) {
        final effectiveData = profileData ?? currentProfile;

        final name = effectiveData['name']?.toString() ??
            effectiveData['full_name']?.toString() ??
            effectiveData['employee_name']?.toString() ??
            'Aniket Raj';

        final role = effectiveData['role']?.toString() ??
            effectiveData['designation']?.toString() ??
            'Marketing Lead';

        final empId = effectiveData['employee_id']?.toString() ??
            effectiveData['emp_id']?.toString() ??
            effectiveData['id']?.toString() ??
            'DOC-2041';

        final email = effectiveData['email']?.toString() ??
            effectiveData['work_email']?.toString() ??
            'aniket.raj@nyxora.com';

        final avatarUrl = effectiveData['avatar_url']?.toString() ??
            effectiveData['avatar']?.toString() ??
            effectiveData['profile_photo']?.toString() ??
            effectiveData['image']?.toString() ??
            'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150';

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
                        child: CircleAvatar(
                          radius: 32,
                          backgroundImage: NetworkImage(avatarUrl),
                          onBackgroundImageError: (_, _) {},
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
                      padding: const EdgeInsets.only(right: 30.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$role • Emp ID: $empId',
                            style: const TextStyle(fontSize: 11, color: Color(0xFFBDD2ED)),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.email_outlined, size: 13, color: activeTealColor),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  email,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: activeTealColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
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
                      MaterialPageRoute(
                        builder: (context) => EmployeeDetailsPage(profileData: profileData),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ==========================================
// FULL EMPLOYEE DETAILS PAGE
// ==========================================
class EmployeeDetailsPage extends StatelessWidget {
  final Map<String, dynamic>? profileData;

  const EmployeeDetailsPage({super.key, this.profileData});

  void _openEditProfileModal(BuildContext context, Map<String, dynamic> currentProfile) {
    final nameCtrl = TextEditingController(text: currentProfile['name']?.toString() ?? '');
    final phoneCtrl = TextEditingController(text: currentProfile['phone']?.toString() ?? '');
    final addressCtrl = TextEditingController(text: currentProfile['address']?.toString() ?? '');
    final emergencyCtrl = TextEditingController(text: currentProfile['emergency_contact']?.toString() ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 16,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.badge_rounded, color: Color(0xFF0F3966), size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Edit Employee Profile',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            'Changes sync with the Home Screen instantly',
                            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 20),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const Divider(height: 24, color: Color(0xFFE2E8F0)),
                _buildInputField(
                  controller: nameCtrl,
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  icon: Icons.person_rounded,
                ),
                const SizedBox(height: 14),
                _buildInputField(
                  controller: phoneCtrl,
                  label: 'Phone Number',
                  hint: 'Enter mobile number',
                  icon: Icons.phone_rounded,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                _buildInputField(
                  controller: addressCtrl,
                  label: 'Residential Address',
                  hint: 'Enter current residential address',
                  icon: Icons.location_on_rounded,
                  maxLines: 2,
                ),
                const SizedBox(height: 14),
                _buildInputField(
                  controller: emergencyCtrl,
                  label: 'Emergency Contact',
                  hint: 'Name & Phone number',
                  icon: Icons.contact_emergency_rounded,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F3966),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                    ),
                    onPressed: () {
                      final updatedName = nameCtrl.text.trim();
                      if (updatedName.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Employee Name cannot be empty')),
                        );
                        return;
                      }

                      UserProfileManager.updateProfile({
                        'name': updatedName,
                        'phone': phoneCtrl.text.trim(),
                        'address': addressCtrl.text.trim(),
                        'emergency_contact': emergencyCtrl.text.trim(),
                      });

                      Navigator.pop(ctx);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: const Color(0xFF0F3966),
                          content: Row(
                            children: [
                              const Icon(Icons.check_circle_rounded, color: Color(0xFF2DD4BF), size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text('Profile updated! Connected to Home Screen: $updatedName'),
                              ),
                            ],
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      );
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.sync_rounded, size: 20),
                        SizedBox(width: 8),
                        Text('Save & Synchronize', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF0F3966), size: 20),
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF0F3966), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, dynamic>>(
      valueListenable: UserProfileManager.profileNotifier,
      builder: (context, currentProfile, _) {
        final effectiveData = profileData ?? currentProfile;

        final name = effectiveData['name']?.toString() ??
            effectiveData['full_name']?.toString() ??
            effectiveData['employee_name']?.toString() ??
            'Aniket Raj';

        final role = effectiveData['role']?.toString() ??
            effectiveData['designation']?.toString() ??
            'Marketing Lead';

        final empId = effectiveData['employee_id']?.toString() ??
            effectiveData['emp_id']?.toString() ??
            effectiveData['id']?.toString() ??
            'DOC-2041';

        final doj = effectiveData['date_of_joining']?.toString() ??
            effectiveData['joining_date']?.toString() ??
            effectiveData['created_at']?.toString() ??
            'January 15, 2024';

        final department = effectiveData['department']?.toString() ??
            effectiveData['division']?.toString() ??
            'Marketing & Growth';

        final employmentType = effectiveData['employment_type']?.toString() ??
            effectiveData['employment']?.toString() ??
            'Full-Time (Permanent)';

        final email = effectiveData['email']?.toString() ??
            effectiveData['work_email']?.toString() ??
            'aniket.raj@nyxora.com';

        final phone = effectiveData['phone']?.toString() ??
            effectiveData['phone_number']?.toString() ??
            effectiveData['mobile']?.toString() ??
            '+91 98765 43210';

        final address = effectiveData['address']?.toString() ??
            effectiveData['residential_address']?.toString() ??
            effectiveData['branch']?.toString() ??
            'Flat 402, Skyline Residency, Sector 62, Noida, UP - 201301';

        final emergencyContact = effectiveData['emergency_contact']?.toString() ??
            effectiveData['emergencyContact']?.toString() ??
            'Rahul Raj (Brother) • +91 91234 56789';

        final avatarUrl = effectiveData['avatar_url']?.toString() ??
            effectiveData['avatar']?.toString() ??
            effectiveData['profile_photo']?.toString() ??
            effectiveData['image']?.toString() ??
            'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150';

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0F3966),
            title: const Text('Complete Employee Profile', style: TextStyle(color: Colors.white, fontSize: 16)),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_note_rounded, color: Colors.white, size: 24),
                tooltip: 'Edit Profile & Sync',
                onPressed: () => _openEditProfileModal(context, effectiveData),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 45,
                  backgroundImage: NetworkImage(avatarUrl),
                  onBackgroundImageError: (_, _) {},
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  '$role • Emp ID: $empId',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ),
              const SizedBox(height: 20),
              // Synchronized indicator badge
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.sync_rounded, size: 14, color: Color(0xFF2563EB)),
                      SizedBox(width: 6),
                      Text(
                        'Connected with Home Screen Top Bar',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF2563EB)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Personal & Employment Information',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F3966)),
                  ),
                  TextButton.icon(
                    onPressed: () => _openEditProfileModal(context, effectiveData),
                    icon: const Icon(Icons.edit_rounded, size: 14, color: Color(0xFF0F3966)),
                    label: const Text('Edit', style: TextStyle(fontSize: 12, color: Color(0xFF0F3966))),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _detailCard('Date of Joining', doj, Icons.calendar_today_rounded),
              _detailCard('Department', department, Icons.business_center_rounded),
              _detailCard('Employment Type', employmentType, Icons.badge_rounded),
              _detailCard('Work Email', email, Icons.email_rounded),
              _detailCard('Phone Number', phone, Icons.phone_rounded),
              _detailCard('Residential Address', address, Icons.location_on_rounded),
              _detailCard('Emergency Contact', emergencyContact, Icons.contact_emergency_rounded),
            ],
          ),
        );
      },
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