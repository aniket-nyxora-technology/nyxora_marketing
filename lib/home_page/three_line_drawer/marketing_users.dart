import 'package:flutter/material.dart';

class MarketingUsersView extends StatefulWidget {
  const MarketingUsersView({super.key});

  @override
  State<MarketingUsersView> createState() => _MarketingUsersViewState();
}

class _MarketingUsersViewState extends State<MarketingUsersView>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _rotationController;

  bool _isSyncing = false;
  String _syncStatusText = 'Synced';
  bool _showBackToTopButton = false;

  String _selectedStatus = 'All Status';
  String _selectedDepartment = 'All Department';
  String _selectedBranch = 'All Branch';
  String _selectedEmployment = 'All Employment';
  String _selectedRole = 'All Role';

  final List<Map<String, dynamic>> _marketingUsers = [
    {
      'name': 'Aarav Sharma',
      'id': 'EMP-1042',
      'role': 'Marketing Lead',
      'designation': 'Sr. Growth Specialist',
      'department': 'Growth & Acquisition',
      'branch': 'Headquarters (Sector 62, Noida)',
      'email': 'aarav.s@nyxora.tech',
      'phone': '+91 98765 43210',
      'employment': 'Full Time',
      'salary': '₹ 14,50,000 / yr',
      'documents': 'Verified (Aadhaar, PAN)',
      'status': 'Active',
      'avatarUrl': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
    },
    {
      'name': 'Priya Nair',
      'id': 'EMP-1088',
      'role': 'Media Buyer',
      'designation': 'PPC & Meta Campaign Specialist',
      'department': 'Performance Marketing',
      'branch': 'Regional Office (Bangalore)',
      'email': 'priya.n@nyxora.tech',
      'phone': '+91 91234 56789',
      'employment': 'Full Time',
      'salary': '₹ 11,20,000 / yr',
      'documents': 'Verified (All Documents)',
      'status': 'Active',
      'avatarUrl': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=150',
    },
    {
      'name': 'Rohan Gupta',
      'id': 'EMP-1104',
      'role': 'Analyst',
      'designation': 'Attribution & UTM Data Analyst',
      'department': 'Analytics & BI',
      'branch': 'Headquarters (Sector 62, Noida)',
      'email': 'rohan.g@nyxora.tech',
      'phone': '+91 98111 22334',
      'employment': 'Full Time',
      'salary': '₹ 9,80,000 / yr',
      'documents': 'Pending Verification',
      'status': 'Active',
      'avatarUrl': 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150',
    },
  ];

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _scrollController.addListener(() {
      bool show = _scrollController.offset > 100;
      if (show != _showBackToTopButton) {
        setState(() {
          _showBackToTopButton = show;
        });
      }
    });
  }

  Future<void> _handleRefresh() async {
    if (_isSyncing) return;

    setState(() {
      _isSyncing = true;
      _syncStatusText = 'Syncing...';
    });
    _rotationController.repeat();

    await Future.delayed(const Duration(milliseconds: 1100));

    if (!mounted) return;

    _rotationController.stop();
    _rotationController.reset();

    setState(() {
      _isSyncing = false;
      _syncStatusText = 'Synced just now';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Marketing users synced successfully'),
        backgroundColor: Color(0xFF005F60),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedStatus = 'All Status';
      _selectedDepartment = 'All Department';
      _selectedBranch = 'All Branch';
      _selectedEmployment = 'All Employment';
      _selectedRole = 'All Role';
    });
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const tealColor = Color(0xFF005F60);
    const darkNavy = Color(0xFF0F3966);

    final filteredUsers = _marketingUsers.where((user) {
      final query = _searchController.text.toLowerCase();
      final matchesSearch = user['name'].toString().toLowerCase().contains(query) ||
          user['id'].toString().toLowerCase().contains(query) ||
          user['email'].toString().toLowerCase().contains(query) ||
          user['phone'].toString().toLowerCase().contains(query) ||
          user['designation'].toString().toLowerCase().contains(query);

      final matchesStatus = _selectedStatus == 'All Status' || user['status'] == _selectedStatus;
      final matchesDept = _selectedDepartment == 'All Department' ||
          user['department'].toString().toLowerCase().contains(_selectedDepartment.toLowerCase());
      final matchesBranch = _selectedBranch == 'All Branch' ||
          user['branch'].toString().toLowerCase().contains(_selectedBranch.toLowerCase());
      final matchesEmp = _selectedEmployment == 'All Employment' || user['employment'] == _selectedEmployment;
      final matchesRole = _selectedRole == 'All Role' || user['role'] == _selectedRole;

      return matchesSearch && matchesStatus && matchesDept && matchesBranch && matchesEmp && matchesRole;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: darkNavy,
        elevation: 1,
        title: const Text(
          'Marketing Users',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Breadcrumb & Actions
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.hub_outlined, size: 14, color: Color(0xFF0D9488)),
                        SizedBox(width: 6),
                        Text(
                          'MARKETING WORKSPACE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                            color: Color(0xFF0D9488),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Marketing Users',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Employees whose role is configured with Login As Marketing.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _syncStatusText,
                      style: TextStyle(
                        fontSize: 12,
                        color: _isSyncing ? const Color(0xFF0D9488) : const Color(0xFF94A3B8),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: _isSyncing ? null : _handleRefresh,
                      icon: RotationTransition(
                        turns: _rotationController,
                        child: const Icon(Icons.refresh_rounded, size: 16, color: Color(0xFF334155)),
                      ),
                      label: Text(
                        _isSyncing ? 'Syncing' : 'Refresh',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF334155),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 2. Full-Width Primary Filter Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 40,
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Search name, ID, email, designation...',
                        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
                        prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF94A3B8)),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: tealColor, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isMobile = constraints.maxWidth < 650;
                      if (isMobile) {
                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildDropdown(
                                    value: _selectedStatus,
                                    items: const ['All Status', 'Active', 'Inactive'],
                                    onChanged: (val) => setState(() => _selectedStatus = val!),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildDropdown(
                                    value: _selectedDepartment,
                                    items: const ['All Department', 'Growth', 'Performance', 'Analytics'],
                                    onChanged: (val) => setState(() => _selectedDepartment = val!),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildDropdown(
                                    value: _selectedBranch,
                                    items: const ['All Branch', 'Headquarters', 'Regional'],
                                    onChanged: (val) => setState(() => _selectedBranch = val!),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildDropdown(
                                    value: _selectedEmployment,
                                    items: const ['All Employment', 'Full Time', 'Contract'],
                                    onChanged: (val) => setState(() => _selectedEmployment = val!),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(
                            child: _buildDropdown(
                              value: _selectedStatus,
                              items: const ['All Status', 'Active', 'Inactive'],
                              onChanged: (val) => setState(() => _selectedStatus = val!),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildDropdown(
                              value: _selectedDepartment,
                              items: const ['All Department', 'Growth', 'Performance', 'Analytics'],
                              onChanged: (val) => setState(() => _selectedDepartment = val!),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildDropdown(
                              value: _selectedBranch,
                              items: const ['All Branch', 'Headquarters', 'Regional'],
                              onChanged: (val) => setState(() => _selectedBranch = val!),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildDropdown(
                              value: _selectedEmployment,
                              items: const ['All Employment', 'Full Time', 'Contract'],
                              onChanged: (val) => setState(() => _selectedEmployment = val!),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 3. Full-Width Secondary Filter & Count Bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.tune_rounded, size: 16, color: Color(0xFF0D9488)),
                      const SizedBox(width: 8),
                      Text(
                        '${filteredUsers.length} of ${_marketingUsers.length} marketing users',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 170,
                        child: _buildDropdown(
                          value: _selectedRole,
                          items: const ['All Role', 'Marketing Lead', 'Media Buyer', 'Analyst'],
                          onChanged: (val) => setState(() => _selectedRole = val!),
                        ),
                      ),
                      const SizedBox(width: 12),
                      InkWell(
                        onTap: _resetFilters,
                        borderRadius: BorderRadius.circular(4),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          child: Text(
                            'RESET FILTERS',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                              color: Color(0xFF005F60),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. Full-Face Marketing User Cards List
            if (filteredUsers.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 56.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Center(
                  child: Text(
                    'No Marketing users match the selected filters.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredUsers.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final user = filteredUsers[index];
                  final bool isActive = user['status'] == 'Active';
                  final bool isDocVerified = user['documents'].toString().contains('Verified');

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF2DD4BF), width: 2),
                              ),
                              child: CircleAvatar(
                                radius: 26,
                                backgroundImage: NetworkImage(user['avatarUrl'] as String),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          user['name'] as String,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: isActive ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(
                                            color: isActive ? const Color(0xFFA7F3D0) : const Color(0xFFCBD5E1),
                                          ),
                                        ),
                                        child: Text(
                                          user['status'] as String,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: isActive ? const Color(0xFF059669) : const Color(0xFF64748B),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${user['id']} • ${user['role']}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0D9488),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user['designation'] as String,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1, color: Color(0xFFE2E8F0)),
                        const SizedBox(height: 14),
                        _buildSectionHeader('ORGANIZATION & EMPLOYMENT'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 18,
                          runSpacing: 8,
                          children: [
                            _buildInfoItem(Icons.apartment_rounded, 'Department', user['department'] as String),
                            _buildInfoItem(Icons.location_on_outlined, 'Branch', user['branch'] as String),
                            _buildInfoItem(Icons.badge_outlined, 'Type', user['employment'] as String),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _buildSectionHeader('CONTACT INFORMATION'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 18,
                          runSpacing: 8,
                          children: [
                            _buildInfoItem(Icons.email_outlined, 'Email', user['email'] as String),
                            _buildInfoItem(Icons.phone_outlined, 'Phone', user['phone'] as String),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _buildSectionHeader('COMPENSATION & DOCUMENTS'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 18,
                          runSpacing: 8,
                          children: [
                            _buildInfoItem(Icons.account_balance_wallet_outlined, 'Salary', user['salary'] as String),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isDocVerified ? Icons.verified_user_rounded : Icons.pending_actions_rounded,
                                  size: 14,
                                  color: isDocVerified ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                                ),
                                const SizedBox(width: 5),
                                const Text(
                                  'Documents: ',
                                  style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                                ),
                                Text(
                                  user['documents'] as String,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isDocVerified ? const Color(0xFF059669) : const Color(0xFFD97706),
                                  ),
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
          ],
        ),
      ),
      floatingActionButton: _showBackToTopButton
          ? FloatingActionButton(
        mini: true,
        backgroundColor: tealColor,
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: _scrollToTop,
        child: const Icon(Icons.arrow_upward_rounded, size: 20),
      )
          : null,
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.8,
        color: Color(0xFF94A3B8),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 5),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF334155)),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF64748B)),
          style: const TextStyle(fontSize: 12, color: Color(0xFF334155), fontWeight: FontWeight.w500),
          onChanged: onChanged,
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, overflow: TextOverflow.ellipsis))).toList(),
        ),
      ),
    );
  }
}