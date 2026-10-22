import 'package:flutter/material.dart';

import '../../services/user_profile_manager.dart';
import 'employee_data_service.dart';
import 'employee_id_card.dart';

class EmployeeHeaderCard extends StatelessWidget {
  final Map<String, dynamic>? profileData;

  const EmployeeHeaderCard({super.key, this.profileData});

  @override
  Widget build(BuildContext context) {
    const activeTealColor = Color(0xFF2DD4BF);

    return ValueListenableBuilder<Map<String, dynamic>>(
      valueListenable: EmployeeDataService.profileNotifier,
      builder: (context, currentProfile, _) {
        final effectiveData = {...?profileData, ...currentProfile};
        final name = _headerValue(effectiveData, 'name');
        final employeeId = _headerValue(effectiveData, 'emp_id');
        final role = _headerValue(effectiveData, 'role');
        final email = _headerValue(effectiveData, 'email');
        final status = _headerValue(effectiveData, 'status');
        final employmentType = _headerValue(effectiveData, 'employment_type');
        final avatarUrl = UserProfileManager.resolveAvatarUrl(
          effectiveData['avatar_url'],
        );

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF16407B), Color(0xFF16407B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF1D4ED8).withValues(alpha: 0.4),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F3966).withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _headerBadge(status),
                        _headerBadge(employmentType),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Material(
                    color: const Color(0xFF2DD4BF).withValues(alpha: 0.18),
                    shape: const CircleBorder(),
                    child: IconButton(
                      icon: const Icon(
                        Icons.visibility_rounded,
                        color: activeTealColor,
                        size: 14,
                      ),
                      tooltip: 'View personal details',
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(
                        width: 27,
                        height: 27,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EmployeeDetailsPage(profileData: effectiveData),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          radius: 26,
                          backgroundColor: const Color(0xFF1E3A8A),
                          child: avatarUrl == null
                              ? const Icon(
                                  Icons.person_outline_rounded,
                                  color: Colors.white,
                                  size: 25,
                                )
                              : Image.network(
                                  avatarUrl,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  frameBuilder: (context, child, frame, sync) =>
                                      ClipOval(child: child),
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.person_outline_rounded,
                                    color: Colors.white,
                                    size: 25,
                                  ),
                                ),
                        ),
                      ),
                      Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: const Color(0xFF22C55E),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _headerDetail(
                          name,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        _headerDetail(employeeId, icon: Icons.badge_outlined),
                        _headerDetail(role, icon: Icons.work_outline_rounded),
                        _headerDetail(email, color: activeTealColor),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  String _headerValue(Map<String, dynamic> data, String key) {
    final value = data[key]?.toString().trim();
    return value == null || value.isEmpty ? 'Not provided' : value;
  }

  Widget _headerBadge(String value) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _headerDetail(
    String value, {
    Color color = const Color(0xFFBFDBFE),
    FontWeight fontWeight = FontWeight.w500,
    double fontSize = 12,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
          ],
          Expanded(
            child: Text(
              value,
              softWrap: true,
              style: TextStyle(
                color: color,
                fontSize: fontSize,
                fontWeight: fontWeight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AllEmployeeDetailsPage extends StatelessWidget {
  final List<Widget> sections;

  const _AllEmployeeDetailsPage({required this.sections});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        foregroundColor: Colors.white,
        title: const Text('Employee Details'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final section in sections) ...[
                  section,
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// FULL EMPLOYEE DETAILS PAGE
// ==========================================
class EmployeeDetailsPage extends StatelessWidget {
  final Map<String, dynamic>? profileData;

  const EmployeeDetailsPage({super.key, this.profileData});

  void _openChangePasswordModal(BuildContext context) {
    final currentPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    bool obscureCurrent = true;
    bool obscureNew = true;
    bool obscureConfirm = true;
    bool isUpdating = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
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
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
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
                          color: const Color(0xFF333A44),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Icon(
                          Icons.lock_reset_rounded,
                          color: Color(0xFF2DD4BF),
                          size: 22,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Change Portal Password',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Ensure your new password contains at least 8 characters with letters & numbers.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 16),
                    _buildPasswordField(
                      label: 'Current Password',
                      ctrl: currentPassCtrl,
                      obscure: obscureCurrent,
                      onToggle: () =>
                          setModalState(() => obscureCurrent = !obscureCurrent),
                    ),
                    const SizedBox(height: 12),
                    _buildPasswordField(
                      label: 'New Password',
                      ctrl: newPassCtrl,
                      obscure: obscureNew,
                      onToggle: () =>
                          setModalState(() => obscureNew = !obscureNew),
                    ),
                    const SizedBox(height: 12),
                    _buildPasswordField(
                      label: 'Confirm New Password',
                      ctrl: confirmPassCtrl,
                      obscure: obscureConfirm,
                      onToggle: () =>
                          setModalState(() => obscureConfirm = !obscureConfirm),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: isUpdating
                            ? null
                            : () async {
                                if (currentPassCtrl.text.isEmpty ||
                                    newPassCtrl.text.isEmpty ||
                                    confirmPassCtrl.text.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Please fill all password fields',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  return;
                                }
                                if (newPassCtrl.text != confirmPassCtrl.text) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'New passwords do not match',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                      backgroundColor: Color(0xFFEF4444),
                                    ),
                                  );
                                  return;
                                }
                                setModalState(() => isUpdating = true);
                                final email =
                                    (profileData?['email'] ??
                                            EmployeeDataService
                                                .currentProfile['email'] ??
                                            '')
                                        .toString()
                                        .trim();
                                final updated =
                                    email.isNotEmpty &&
                                    await EmployeeDataService.changePortalPassword(
                                      email: email,
                                      currentPassword: currentPassCtrl.text,
                                      newPassword: newPassCtrl.text,
                                    );
                                if (!ctx.mounted) return;
                                setModalState(() => isUpdating = false);
                                if (!updated) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        email.isEmpty
                                            ? 'Unable to determine the employee email.'
                                            : EmployeeDataService
                                                      .apiErrorNotifier
                                                      .value ??
                                                  'Password could not be updated.',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  return;
                                }
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Portal password updated successfully!',
                                    ),
                                    backgroundColor: Color(0xFF10B981),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                        child: const Text(
                          'Update Password',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: TextButton(
                        onPressed: isUpdating
                            ? null
                            : () async {
                                final email =
                                    (profileData?['email'] ??
                                            EmployeeDataService
                                                .currentProfile['email'] ??
                                            '')
                                        .toString()
                                        .trim();
                                if (email.isEmpty) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Unable to determine the employee email.',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  return;
                                }
                                setModalState(() => isUpdating = true);
                                final requested =
                                    await EmployeeDataService.requestPortalPasswordReset(
                                      email,
                                    );
                                if (!ctx.mounted) return;
                                setModalState(() => isUpdating = false);
                                if (!requested) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        EmployeeDataService
                                                .apiErrorNotifier
                                                .value ??
                                            'Password reset could not be requested.',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  return;
                                }
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Password reset instructions were sent.',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: Color(0xFF10B981),
                                  ),
                                );
                              },
                        child: const Text(
                          'Forgot password? Send reset link to email',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static Widget _buildPasswordField({
    required String label,
    required TextEditingController ctrl,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          obscureText: obscure,
          style: const TextStyle(color: Colors.black, fontSize: 13),
          decoration: InputDecoration(
            prefixIcon: const Icon(
              Icons.lock_outline_rounded,
              color: Color(0xFF64748B),
              size: 18,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: const Color(0xFF64748B),
                size: 18,
              ),
              onPressed: onToggle,
            ),
            filled: true,
            fillColor: const Color(0xFFF4F7FB),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF16407B)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF3B82F6)),
            ),
          ),
        ),
      ],
    );
  }

  static String _detailsValue(
    Map<String, dynamic> data,
    List<String> keys, {
    String fallback = '—',
  }) {
    for (final key in keys) {
      final value = data[key];
      if (value == null) continue;
      final text = _formatDetailsValue(value);
      if (text.isNotEmpty) return text;
    }
    return fallback;
  }

  static String _formatDetailsValue(dynamic value) {
    if (value is Iterable) {
      return value
          .map(_formatDetailsValue)
          .where((item) => item.isNotEmpty)
          .join(', ');
    }
    if (value is Map) {
      const preferredKeys = [
        'degree',
        'qualification',
        'course',
        'institution',
        'school',
        'university',
        'year',
        'name',
        'title',
        'value',
        'number',
        'address',
      ];
      final parts = preferredKeys
          .map((key) => value[key])
          .where((item) => item != null)
          .map(_formatDetailsValue)
          .where((item) => item.isNotEmpty);
      return parts.join(' · ');
    }
    return value.toString().trim();
  }

  static Widget _profileSection(
    String title,
    List<MapEntry<String, String>> fields, {
    IconData? icon,
    bool singleColumn = false,
    String? emptyMessage,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: const Color(0xFF0097A7), size: 20),
                const SizedBox(width: 9),
              ],
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF172033),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: const Color(0xFFE8EEF5)),
          const SizedBox(height: 18),
          if (fields.isEmpty)
            Text(
              emptyMessage ?? 'No information recorded.',
              style: const TextStyle(color: Color(0xFF8EA1BD), fontSize: 13),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = singleColumn || constraints.maxWidth < 440
                    ? 1
                    : 2;
                final itemWidth = columns == 1
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 20) / 2;
                return Wrap(
                  spacing: 20,
                  runSpacing: 18,
                  children: fields.map((field) {
                    return SizedBox(
                      width: itemWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            field.key.toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFF8A9DBA),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.45,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            field.value,
                            style: const TextStyle(
                              color: Color(0xFF172033),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }

  Future<void> _refreshProfile(BuildContext context) async {
    final refreshed = await EmployeeDataService.syncProfileFromApi();
    if (!context.mounted || refreshed) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Profile could not be refreshed. Showing saved information.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _profileTab(BuildContext context, List<Widget> children) {
    return RefreshIndicator(
      onRefresh: () => _refreshProfile(context),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...children.expand(
                  (child) => [child, const SizedBox(height: 20)],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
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
        title: const Text(
          'Profile Overview',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<Map<String, dynamic>>(
        valueListenable: EmployeeDataService.profileNotifier,
        builder: (context, currentProfile, _) {
          final effectiveData = {...?profileData, ...currentProfile};
          final data = effectiveData;
          final contact = _profileSection(
            'Contact & Identity',
            [
              MapEntry(
                'Email',
                _detailsValue(data, ['email', 'work_email', 'workEmail']),
              ),
              MapEntry('Phone', _detailsValue(data, ['phone'])),
              MapEntry(
                'Address',
                _detailsValue(data, [
                  'address',
                  'current_residential_address',
                  'currentAddress',
                ]),
              ),
            ],
            icon: Icons.business_center_outlined,
            singleColumn: true,
          );
          final organization = _profileSection(
            'Organization',
            [
              MapEntry('Designation', _detailsValue(data, ['role'])),
              MapEntry('Department', _detailsValue(data, ['department'])),
              MapEntry(
                'Branch Location',
                _detailsValue(data, ['branch_location']),
              ),
              MapEntry(
                'Role & Access',
                _detailsValue(data, ['role_access', 'role', 'accessRole']),
              ),
              MapEntry('Shift', _detailsValue(data, ['shift'])),
              MapEntry(
                'Date of Joining',
                _detailsValue(data, ['date_of_joining']),
              ),
            ],
            icon: Icons.apartment_rounded,
            singleColumn: true,
          );
          final personal = _profileSection('Personal Information', [
            MapEntry(
              'Full Legal Name',
              _detailsValue(data, ['full_legal_name', 'legalName', 'name']),
            ),
            MapEntry('Employee Code', _detailsValue(data, ['emp_id'])),
            MapEntry(
              'Personal Email',
              _detailsValue(data, ['personal_email', 'email']),
            ),
            MapEntry(
              'Alternate Contact',
              _detailsValue(data, ['alternate_contact']),
            ),
            MapEntry(
              'Father / Husband Name',
              _detailsValue(data, ['father_husband_name']),
            ),
            MapEntry('Date of Birth', _detailsValue(data, ['date_of_birth'])),
            MapEntry('Gender', _detailsValue(data, ['gender'])),
            MapEntry('Marital Status', _detailsValue(data, ['marital_status'])),
            MapEntry('Blood Group', _detailsValue(data, ['blood_group'])),
            MapEntry('Nationality', _detailsValue(data, ['nationality'])),
          ]);
          final statutory = _profileSection('Statutory Identifiers', [
            MapEntry(
              'Aadhaar Card Number',
              _detailsValue(data, ['aadhaar_number']),
            ),
            MapEntry('PAN Card Number', _detailsValue(data, ['pan_number'])),
          ]);
          final address = _profileSection('Address Details', [
            MapEntry(
              'Current Residential Address',
              _detailsValue(data, ['current_residential_address', 'address']),
            ),
            MapEntry(
              'Permanent Address',
              _detailsValue(data, ['permanent_address']),
            ),
            MapEntry('Permanent City', _detailsValue(data, ['permanent_city'])),
            MapEntry(
              'Permanent State',
              _detailsValue(data, ['permanent_state']),
            ),
            MapEntry('PIN Code', _detailsValue(data, ['pin_code'])),
          ]);
          final salary = _profileSection('Salary & Banking', [
            MapEntry('Annual CTC Package', _detailsValue(data, ['annual_ctc'])),
            MapEntry(
              'Monthly Base Salary',
              _detailsValue(data, ['monthly_base_salary']),
            ),
            MapEntry(
              'Bank Institution',
              _detailsValue(data, ['bank_institution']),
            ),
            MapEntry('Account Holder', _detailsValue(data, ['account_holder'])),
            MapEntry('Account Number', _detailsValue(data, ['account_number'])),
            MapEntry('IFSC Code', _detailsValue(data, ['ifsc_code'])),
            MapEntry(
              'UPI Virtual Address',
              _detailsValue(data, ['upi_virtual_address']),
            ),
          ]);
          final qualification = _detailsValue(data, [
            'academic_qualifications',
          ], fallback: '');
          final academic = _profileSection(
            'Academic Qualifications',
            qualification.isEmpty
                ? const []
                : [MapEntry('Qualifications', qualification)],
            emptyMessage: 'No qualifications recorded.',
          );

          final email = _detailsValue(data, ['email']);
          return _profileTab(context, [
            EmployeeIdCard(employee: data),
            _buildNavCard(
              context: context,
              icon: Icons.person_search_rounded,
              iconColor: const Color(0xFF2DD4BF),
              iconBg: const Color(0xFFE8F9F7),
              title: 'Profile Overview',
              subtitle: 'View all employee profile details',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => _AllEmployeeDetailsPage(
                    sections: [
                      contact,
                      organization,
                      personal,
                      statutory,
                      address,
                      salary,
                      academic,
                    ],
                  ),
                ),
              ),
            ),
            _buildNavCard(
              context: context,
              icon: Icons.lock_outline_rounded,
              iconColor: const Color(0xFF8B5CF6),
              iconBg: const Color(0xFFF5F3FF),
              title: 'Security & Portal Credentials',
              subtitle: 'Login ID, password & portal access',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => _SecurityCredentialsPage(
                    email: email,
                    onChangePassword: () => _openChangePasswordModal(context),
                  ),
                ),
              ),
            ),
            ValueListenableBuilder<Map<String, dynamic>>(
              valueListenable: EmployeeDataService.resignationNotifier,
              builder: (context, resignation, _) {
                final isApplied = resignation['isApplied'] == true;
                return _buildNavCard(
                  context: context,
                  icon: Icons.assignment_return_outlined,
                  iconColor: isApplied
                      ? const Color(0xFFF59E0B)
                      : const Color(0xFFEF4444),
                  iconBg: isApplied
                      ? const Color(0xFFFFFBEB)
                      : const Color(0xFFFEF2F2),
                  title: 'Separation & Resignation',
                  subtitle: isApplied
                      ? 'Notice period in progress'
                      : 'Exit process & resignation',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => _ResignationDetailPage(
                        profileData: data,
                        name: _detailsValue(data, [
                          'name',
                        ], fallback: 'Employee'),
                        empId: _detailsValue(data, ['emp_id']),
                        role: _detailsValue(data, ['role']),
                        resignation: resignation,
                        onOpenResignation: () => _openResignationModal(context),
                        onConfirmWithdraw: () =>
                            _confirmWithdrawResignation(context),
                        onShowAcknowledgement: () =>
                            _showResignationAcknowledgement(
                              context,
                              resignation,
                              _detailsValue(data, [
                                'name',
                              ], fallback: 'Employee'),
                              _detailsValue(data, ['emp_id']),
                              _detailsValue(data, ['role']),
                            ),
                      ),
                    ),
                  ),
                );
              },
            ),
            _buildNavCard(
              context: context,
              icon: Icons.logout_rounded,
              iconColor: const Color(0xFFEF4444),
              iconBg: const Color(0xFFFEF2F2),
              title: 'Sign Out',
              subtitle: 'Log out of the Bazaar Flow portal',
              isDestructive: true,
              showChevron: false,
              onTap: () => _confirmSignOut(context),
            ),
          ]);
        },
      ),
    );
  }

  /// Tappable navigation card matching the reference design
  Widget _buildNavCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailingBadge,
    bool isDestructive = false,
    bool showChevron = true,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        splashColor: iconColor.withValues(alpha: 0.08),
        highlightColor: iconColor.withValues(alpha: 0.04),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon container
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDestructive
                            ? const Color(0xFFEF4444)
                            : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              // Trailing badge or chevron
              if (trailingBadge != null) ...[
                trailingBadge,
                const SizedBox(width: 6),
              ],
              if (showChevron)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFCBD5E1),
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: Color(0xFFEF4444), size: 22),
            SizedBox(width: 8),
            Text(
              'Sign Out?',
              style: TextStyle(color: Color(0xFF0F172A), fontSize: 16),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to sign out of Nyxora Technology? You will need your employee credentials to log back into the portal.',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResignationCard(
    BuildContext context,
    Map<String, dynamic> resignation,
    String empName,
    String empId,
    String empRole,
  ) {
    final bool isApplied = resignation['isApplied'] == true;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isApplied
              ? const Color(0xFFD97706).withValues(alpha: 0.5)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isApplied
                    ? Icons.pending_actions_rounded
                    : Icons.assignment_return_outlined,
                color: isApplied
                    ? const Color(0xFFF59E0B)
                    : const Color(0xFF2DD4BF),
                size: 18,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Separation & Resignation',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isApplied
                      ? const Color(0xFFD97706).withValues(alpha: 0.15)
                      : const Color(0xFF16A34A).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isApplied
                        ? const Color(0xFFB45309)
                        : const Color(0xFF15803D),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isApplied
                          ? Icons.alarm_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 11,
                      color: isApplied
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFF22C55E),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isApplied ? 'Notice Period' : 'Active Service',
                      style: TextStyle(
                        color: isApplied
                            ? const Color(0xFFF59E0B)
                            : const Color(0xFF22C55E),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(color: Color(0xFFE2E8F0), height: 20),

          if (!isApplied) ...[
            _buildInfoRow(
              'Notice Period Policy',
              '30 Calendar Days (Standard Employment Terms)',
            ),
            _buildInfoRow(
              'Exit Requirements',
              'Asset return, CRM pipeline transfer & NOC sign-offs',
            ),
            _buildInfoRow(
              'Full & Final Settlement',
              'Disbursed within 30-45 calendar days post LWD',
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: Color(0xFFEF4444),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Submitting a resignation initiates the formal exit process. Your reporting manager and HR department will be notified immediately.',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 42,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFEF4444)),
                  foregroundColor: const Color(0xFFEF4444),
                  backgroundColor: const Color(0xFFEF4444)
                      .withValues(alpha: 0.08),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.exit_to_app_rounded, size: 18),
                label: const Text(
                  'Submit Resignation Request',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                onPressed: () => _openResignationModal(context),
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFD97706).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time_filled_rounded,
                    color: Color(0xFFF59E0B),
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Exit Request Ref: ${resignation['referenceId'] ?? 'RES-2026-1048'}',
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Submitted on ${resignation['submissionDate']} • Serving 30-day notice',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              'Reason for Leaving',
              resignation['reason']?.toString() ?? 'Better Opportunity',
            ),
            _buildInfoRow(
              'Proposed Last Working Day',
              resignation['proposedLastWorkingDay']?.toString() ?? 'TBD',
            ),
            _buildInfoRow(
              'Notice Period',
              '30 Calendar Days (Active Handover)',
            ),
            _buildInfoRow(
              'Assigned Approver',
              resignation['approver']?.toString() ??
                  'HR & Direct Reporting Manager',
            ),
            if (resignation['comments'] != null &&
                resignation['comments'].toString().isNotEmpty)
              _buildInfoRow(
                'Handover Remarks',
                resignation['comments'].toString(),
              ),

            const SizedBox(height: 14),
            const Text(
              'Exit Clearance Milestones',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF94A3B8),
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white70,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  _buildMilestoneItem(
                    title: 'Resignation Request Logged',
                    status: 'Completed',
                    desc:
                        'Logged on ${resignation['submissionDate']} • Ref: ${resignation['referenceId']}',
                    isDone: true,
                    isInProgress: false,
                  ),
                  _buildMilestoneItem(
                    title: 'Manager & HR Exit Interview',
                    status: 'In Progress',
                    desc: 'Confidential discussion regarding feedback and transition',
                    isDone: false,
                    isInProgress: true,
                  ),
                  _buildMilestoneItem(
                    title: 'Company Assets & Equipment Handover',
                    status: 'In Progress',
                    desc: 'Return MacBook Pro, corporate SIM & smart ID at HQ',
                    isDone: false,
                    isInProgress: true,
                  ),
                  _buildMilestoneItem(
                    title: 'Lead Pipeline & Client Handover',
                    status: 'In Progress',
                    desc: 'Transfer active CRM pipeline leads to designated executive',
                    isDone: false,
                    isInProgress: true,
                  ),
                  _buildMilestoneItem(
                    title: 'Department NOC & Relieving Sign-off',
                    status: 'Pending',
                    desc: 'Formal clearance sign-offs from IT, Accounts & HR',
                    isDone: false,
                    isInProgress: false,
                  ),
                  _buildMilestoneItem(
                    title: 'Full & Final (F&F) Settlement',
                    status: 'Pending',
                    desc:
                        'Payout disbursed within 30-45 calendar days post LWD',
                    isDone: false,
                    isInProgress: false,
                    isLast: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF2DD4BF)),
                      foregroundColor: const Color(0xFF2DD4BF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    icon: const Icon(Icons.description_outlined, size: 16),
                    label: const Text(
                      'Exit Slip',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () => _showResignationAcknowledgement(
                      context,
                      resignation,
                      empName,
                      empId,
                      empRole,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFEF4444)),
                      foregroundColor: const Color(0xFFEF4444),
                      backgroundColor: const Color(0xFFEF4444)
                          .withValues(alpha: 0.06),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    icon: const Icon(Icons.cancel_outlined, size: 16),
                    label: const Text(
                      'Withdraw',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () => _confirmWithdrawResignation(context),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMilestoneItem({
    required String title,
    required String status,
    required String desc,
    required bool isDone,
    required bool isInProgress,
    bool isLast = false,
  }) {
    final Color iconColor = isDone
        ? const Color(0xFF10B981)
        : (isInProgress ? const Color(0xFFF59E0B) : const Color(0xFF64748B));

    final IconData icon = isDone
        ? Icons.check_circle_rounded
        : (isInProgress
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_unchecked_rounded);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(icon, color: iconColor, size: 16),
            if (!isLast)
              Container(
                width: 1.5,
                height: 32,
                color: isDone
                    ? const Color(0xFF10B981).withValues(alpha: 0.4)
                    : const Color(0xFFE2E8F0),
              ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: isDone || isInProgress
                              ? Colors.white
                              : const Color(0xFF94A3B8),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: iconColor,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _openResignationModal(BuildContext context) {
    String selectedReason = 'Better Career Opportunity';
    final List<String> reasons = [
      'Better Career Opportunity',
      'Higher Education / Academics',
      'Relocation / Personal Reasons',
      'Health & Family Care',
      'Entrepreneurship / Startup',
      'Career Transition / Other',
    ];

    DateTime lwdDate = DateTime.now().add(const Duration(days: 30));
    final remarksCtrl = TextEditingController();
    bool acknowledged = false;
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final lwdFormatted =
                '${lwdDate.day.toString().padLeft(2, '0')}-${lwdDate.month.toString().padLeft(2, '0')}-${lwdDate.year}';

            // Current character count for remarks
            final int charCount = remarksCtrl.text.trim().length;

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
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFF333A44),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          Icon(
                            Icons.exit_to_app_rounded,
                            color: Color(0xFFEF4444),
                            size: 22,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Submit Resignation Notice',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Please complete the details below to initiate your formal separation process.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Reason for Separation',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: reasons.map((r) {
                          final isSel = selectedReason == r;
                          return ChoiceChip(
                            label: Text(r),
                            selected: isSel,
                            labelStyle: TextStyle(
                              color: isSel ? Colors.white : Colors.black45,
                              fontSize: 11,
                              fontWeight: isSel
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            selectedColor: const Color(0xFF3B82F6),
                            backgroundColor: const Color(0xFFE2E8F0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(
                                color: isSel
                                    ? const Color(0xFF3B82F6)
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                            onSelected: (_) =>
                                setModalState(() => selectedReason = r),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Proposed Last Working Day (LWD)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_month_outlined,
                                  color: Color(0xFF10B981),
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  lwdFormatted,
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2DD4BF)
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    '30-Day Notice',
                                    style: TextStyle(
                                      color: Color(0xFF10B981),
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                              ),
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: ctx,
                                  initialDate: lwdDate,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 90),
                                  ),
                                );
                                if (picked != null) {
                                  setModalState(() => lwdDate = picked);
                                }
                              },
                              child: const Text(
                                'Change Date',
                                style: TextStyle(
                                  color: Color(0xFF10B981),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Transition & Handover Remarks *',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          // Live Character Count Indicator
                          Text(
                            '$charCount / 20 chars min',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: charCount >= 20
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: remarksCtrl,
                        maxLines: 3,
                        onChanged: (val) {
                          setModalState(
                            () {},
                          ); // Rebuild to update character counter color/text
                        },
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 13,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Notes regarding ongoing leads, key client contacts, or transition plans...',
                          hintStyle: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFE2E8F0),
                          contentPadding: const EdgeInsets.all(12),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFF3B82F6),
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFEF4444),
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Color(0xFFEF4444),
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter transition and handover remarks.';
                          }
                          if (value.trim().length < 20) {
                            return 'Remarks must be at least 20 characters long.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      InkWell(
                        onTap: () =>
                            setModalState(() => acknowledged = !acknowledged),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              value: acknowledged,
                              activeColor: const Color(0xFF3B82F6),
                              checkColor: Colors.white,
                              side: const BorderSide(color: Color(0xFF64748B)),
                              onChanged: (v) => setModalState(
                                () => acknowledged = v ?? false,
                              ),
                            ),
                            const Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(top: 8.0),
                                child: Text(
                                  'I understand and agree to fulfill company exit requirements including asset return, client pipeline handover, and notice period obligations.',
                                  style: TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 11,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF4444),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) {
                              return;
                            }
                            if (!acknowledged) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please acknowledge the company exit requirements.',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: Color(0xFFEF4444),
                                ),
                              );
                              return;
                            }

                            bool success =
                                await EmployeeDataService.submitResignation(
                                  reason: selectedReason,
                                  lastWorkingDay: lwdFormatted,
                                  comments: remarksCtrl.text.trim(),
                                );

                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? 'Resignation notice submitted via API successfully. Effective LWD: $lwdFormatted'
                                      : 'Failed to submit resignation to server.',
                                ),
                                backgroundColor: success
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFFEF4444),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: const Text(
                            'Confirm & Submit Resignation',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmWithdrawResignation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.help_outline_rounded,
                color: Color(0xFF2DD4BF),
                size: 22,
              ),
              SizedBox(width: 8),
              Text(
                'Withdraw Resignation?',
                style: TextStyle(color: Color(0xFF0F172A), fontSize: 16),
              ),
            ],
          ),
          content: const Text(
            'Are you sure you want to cancel your resignation request? Your employment status will be restored to Active Service and your exit formalities will be discontinued.',
            style: TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Keep Resignation',
                style: TextStyle(color: Color(0xFF64748B)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                Navigator.pop(ctx);

                // Triggering Live API Integration
                bool success = await EmployeeDataService.withdrawResignation();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Resignation request withdrawn via API. Status restored to Active Service.'
                          : 'Failed to withdraw resignation.',
                    ),
                    backgroundColor: success
                        ? const Color(0xFF10B981)
                        : const Color(0xFFEF4444),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text(
                'Confirm Withdrawal',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showResignationAcknowledgement(
    BuildContext context,
    Map<String, dynamic> resignation,
    String empName,
    String empId,
    String empRole,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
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
                      color: const Color(0xFF333A44),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.verified_outlined,
                          color: Color(0xFF10B981),
                          size: 22,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Exit Acknowledgement',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Color(0xFF64748B),
                        size: 20,
                      ),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Nyxora Technology Systems Pvt. Ltd. • Human Capital Operations',
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black),
                  ),
                  child: Column(
                    children: [
                      _buildSlipRow(
                        'Reference ID',
                        resignation['referenceId'] ?? 'RES-2026-1048',
                      ),
                      const Divider(color: Color(0xFFE2E8F0), height: 16),
                      _buildSlipRow('Employee Name', empName),
                      const Divider(color: Color(0xFFE2E8F0), height: 16),
                      _buildSlipRow('Employee Code', empId),
                      const Divider(color: Color(0xFFE2E8F0), height: 16),
                      _buildSlipRow('Designation', empRole),
                      const Divider(color: Color(0xFFE2E8F0), height: 16),
                      _buildSlipRow(
                        'Notice Submission',
                        resignation['submissionDate'] ?? '17-09-2026',
                      ),
                      const Divider(color: Color(0xFFE2E8F0), height: 16),
                      _buildSlipRow(
                        'Agreed LWD',
                        resignation['proposedLastWorkingDay'] ?? '17-10-2026',
                      ),
                      const Divider(color: Color(0xFFE2E8F0), height: 16),
                      _buildSlipRow(
                        'Stated Reason',
                        resignation['reason'] ?? 'Better Opportunity',
                      ),
                      const Divider(color: Color(0xFFE2E8F0), height: 16),
                      _buildSlipRow(
                        'Clearance Status',
                        'Pending Handover & NOC',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        color: Color(0xFF2DD4BF),
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'This slip serves as formal proof that your resignation has been registered in the organizational database. Retain for future reference.',
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 11,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text(
                      'Export Acknowledgement PDF',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Acknowledgement slip downloaded to local storage.',
                          ),
                          backgroundColor: Color(0xFF10B981),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _buildSlipRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SUB-PAGE: Security & Portal Credentials
// ============================================================
class _SecurityCredentialsPage extends StatelessWidget {
  final String email;
  final VoidCallback onChangePassword;
  const _SecurityCredentialsPage({
    required this.email,
    required this.onChangePassword,
  });

  @override
  Widget build(BuildContext context) {
    return _DetailScaffold(
      title: 'Security & Portal Credentials',
      icon: Icons.lock_outline_rounded,
      iconColor: const Color(0xFF8B5CF6),
      child: Column(
        children: [
          _DetailRow(label: 'Portal Access', value: 'Active  •  2FA Enabled'),
          _DetailRow(label: 'Login ID (Email)', value: email),
          _DetailRow(
            label: 'Password Status',
            value: 'Last updated Aug 10, 2026',
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.lock_reset_rounded, size: 18),
              label: const Text(
                'Change Portal Password',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              onPressed: onChangePassword,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SUB-PAGE: Separation & Resignation
// ============================================================
class _ResignationDetailPage extends StatelessWidget {
  final Map<String, dynamic>? profileData;
  final String name, empId, role;
  final Map<String, dynamic> resignation;
  final VoidCallback onOpenResignation;
  final VoidCallback onConfirmWithdraw;
  final VoidCallback onShowAcknowledgement;

  const _ResignationDetailPage({
    required this.profileData,
    required this.name,
    required this.empId,
    required this.role,
    required this.resignation,
    required this.onOpenResignation,
    required this.onConfirmWithdraw,
    required this.onShowAcknowledgement,
  });

  @override
  Widget build(BuildContext context) {
    final page = EmployeeDetailsPage(profileData: profileData);
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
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
        title: const Text(
          'Separation & Resignation',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ValueListenableBuilder<Map<String, dynamic>>(
          valueListenable: EmployeeDataService.resignationNotifier,
          builder: (context, res, _) {
            return page._buildResignationCard(context, res, name, empId, role);
          },
        ),
      ),
    );
  }
}

// ============================================================
// SHARED: Detail Scaffold (consistent appbar + card wrapper)
// ============================================================
class _DetailScaffold extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Widget child;

  const _DetailScaffold({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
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
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: iconColor, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(
                height: 24,
                indent: 16,
                endIndent: 16,
                color: Color(0xFFE2E8F0),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SHARED: Detail Row (label + value)
// ============================================================
class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
