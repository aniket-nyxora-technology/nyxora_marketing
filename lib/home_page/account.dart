import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';

// Ad Account Data Model
class AdAccountItem {
  final int id;
  final String accountName;
  final String adPlatform;
  final String accountId;
  final String currency;
  final String connectedUser;
  final String status;
  final String integrationType;
  final String lastSync;

  AdAccountItem({
    this.id = 0,
    required this.accountName,
    required this.adPlatform,
    required this.accountId,
    required this.currency,
    required this.connectedUser,
    this.status = 'ACTIVE',
    this.integrationType = 'OAUTH',
    this.lastSync = '',
  });

  factory AdAccountItem.fromJson(Map<String, dynamic> json) {
    final platform = json['platform'] ?? {};
    String platformName = 'Google';
    if (platform is Map) {
      platformName = platform['name'] ?? 'Google';
    } else if (platform is String) {
      platformName = platform;
    }

    String formattedSync = '';
    if (json['lastSync'] != null) {
      try {
        final date = DateTime.parse(json['lastSync']);
        formattedSync = '${date.day}/${date.month}/${date.year}, ${date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour)}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')} ${date.hour >= 12 ? 'pm' : 'am'}';
      } catch (e) {
        formattedSync = json['lastSync'].toString();
      }
    }

    return AdAccountItem(
      id: json['id'] ?? 0,
      accountName: json['name'] ?? '',
      adPlatform: platformName,
      accountId: json['externalAccountId'] ?? '',
      currency: json['currency'] ?? 'INR',
      connectedUser: json['connectedUser'] ?? '',
      status: json['status'] ?? 'ACTIVE',
      integrationType: json['integrationType'] ?? 'OAUTH',
      lastSync: formattedSync,
    );
  }
}

class AccountView extends StatefulWidget {
  const AccountView({super.key});

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> {
  List<AdAccountItem> _allAccounts = [];
  bool _isLoading = true;
  bool _hasFetched = false;
  bool _showBackToTopButton = false;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _selectedPlatformFilter = 'All platforms';
  String _selectedStatusFilter = 'All statuses';

  @override
  void initState() {
    super.initState();
    _fetchAccounts();
    _scrollController.addListener(() {
      bool show = _scrollController.offset > 100;
      if (show != _showBackToTopButton) {
        setState(() {
          _showBackToTopButton = show;
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasFetched) {
      _hasFetched = true;
      _fetchAccounts();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _fetchAccounts() async {
    setState(() => _isLoading = true);

    final response = await ApiService.getAccounts();

    if (response != null && response['success'] == true) {
      final dynamic rawData = response['data'];
      List list = [];

      if (rawData is List) {
        list = rawData;
      } else if (rawData is Map) {
        list = rawData['accounts'] ?? rawData['items'] ?? [];
      }

      setState(() {
        _allAccounts = list.map((e) => AdAccountItem.fromJson(e)).toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _openAddAccountDialog({AdAccountItem? editItem}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _AddAccountModal(
        editAccount: editItem,
        onAccountAdded: () {
          _fetchAccounts();
        },
      ),
    );
  }

  void _confirmDeleteAccount(AdAccountItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Disconnect Account',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        content: Text(
          'Are you sure you want to remove "${item.accountName}"? You will need to re-authenticate OAuth tokens to reconnect.',
          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);

              bool success = await ApiService.deleteAccount(item.id);

              if (!mounted) return;

              if (success) {
                setState(() {
                  _allAccounts.remove(item);
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Disconnected ${item.accountName}'),
                    backgroundColor: const Color(0xFFDC2626),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Failed to delete account from server.'),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Disconnect', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const tealColor = Color(0xFF005F60);

    final int totalConnected = _allAccounts.length;
    final int activeIntegrations = _allAccounts.where((a) => a.status.toUpperCase() == 'ACTIVE').length;

    List<AdAccountItem> filteredAccounts = _allAccounts.where((acc) {
      final matchesSearch = acc.accountName.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          acc.accountId.toLowerCase().contains(_searchController.text.toLowerCase());

      final matchesPlatform = _selectedPlatformFilter == 'All platforms' || acc.adPlatform.toLowerCase() == _selectedPlatformFilter.toLowerCase();
      final matchesStatus = _selectedStatusFilter == 'All statuses' || acc.status.toLowerCase() == _selectedStatusFilter.toLowerCase();

      return matchesSearch && matchesPlatform && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: RefreshIndicator(
        onRefresh: () async {
          _fetchAccounts();
        },
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.account_balance_wallet_outlined, size: 14, color: Color(0xFF0D9488)),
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
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Accounts',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Manage the ad and platform accounts used by your marketing team.',
                                style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => _openAddAccountDialog(),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text(
                            'Add account',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tealColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        _metricBadge('Connected Accounts', '$totalConnected'),
                        const SizedBox(width: 12),
                        _metricBadge('Active Integrations', '$activeIntegrations'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            bool isMobile = constraints.maxWidth < 650;
                            return Flex(
                              direction: isMobile ? Axis.vertical : Axis.horizontal,
                              crossAxisAlignment: isMobile ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  flex: isMobile ? 0 : 1,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: const [
                                      Text(
                                        'Marketing accounts',
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'Select one of these accounts when creating a channel.',
                                        style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isMobile) const SizedBox(height: 14),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    SizedBox(
                                      width: 210,
                                      height: 38,
                                      child: TextField(
                                        controller: _searchController,
                                        onChanged: (val) => setState(() {}),
                                        style: const TextStyle(fontSize: 13),
                                        decoration: InputDecoration(
                                          hintText: 'Search accounts',
                                          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                                          prefixIcon: const Icon(Icons.search, size: 18, color: Color(0xFF94A3B8)),
                                          contentPadding: EdgeInsets.zero,
                                          filled: true,
                                          fillColor: const Color(0xFFF8FAFC),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8),
                                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8),
                                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      height: 38,
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: _selectedPlatformFilter,
                                          icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: Color(0xFF64748B)),
                                          items: ['All platforms', 'Google', 'Facebook', 'LinkedIn', 'Instagram'].map((e) {
                                            return DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12.5)));
                                          }).toList(),
                                          onChanged: (val) => setState(() => _selectedPlatformFilter = val!),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      height: 38,
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: _selectedStatusFilter,
                                          icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: Color(0xFF64748B)),
                                          items: ['All statuses', 'ACTIVE', 'INACTIVE'].map((e) {
                                            return DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12.5)));
                                          }).toList(),
                                          onChanged: (val) => setState(() => _selectedStatusFilter = val!),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      _isLoading
                          ? const Padding(
                        padding: EdgeInsets.all(40.0),
                        child: Center(child: CircularProgressIndicator(color: tealColor)),
                      )
                          : filteredAccounts.isEmpty
                          ? const Padding(
                        padding: EdgeInsets.all(40.0),
                        child: Center(
                          child: Text('No accounts found', style: TextStyle(color: Color(0xFF64748B))),
                        ),
                      )
                          : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredAccounts.length,
                        separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        itemBuilder: (context, index) {
                          return _buildAccountCard(filteredAccounts[index]);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 30)),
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

  Widget _metricBadge(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountCard(AdAccountItem item) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE6FFFA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF0D9488), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.accountName,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 3),
                Text(
                  '${item.adPlatform} • ID: ${item.accountId} • ${item.currency}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 3),
                Text(
                  '${item.status} • ${item.integrationType} • Last sync: ${item.lastSync.isEmpty ? 'N/A' : item.lastSync}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF94A3B8)),
                onPressed: () => _openAddAccountDialog(editItem: item),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFF94A3B8)),
                onPressed: () => _confirmDeleteAccount(item),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Add/Edit Account Modal
class _AddAccountModal extends StatefulWidget {
  final AdAccountItem? editAccount;
  final VoidCallback onAccountAdded;

  const _AddAccountModal({this.editAccount, required this.onAccountAdded});

  @override
  State<_AddAccountModal> createState() => _AddAccountModalState();
}

class _AddAccountModalState extends State<_AddAccountModal> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _idController;
  late TextEditingController _currencyController;
  late TextEditingController _userController;

  String? _selectedPlatform;
  bool _isLoading = false;

  final List<String> _platforms = [
    'Facebook',
    'Google',
    'Instagram',
    'LinkedIn',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.editAccount?.accountName ?? '');
    _idController = TextEditingController(text: widget.editAccount?.accountId ?? '');
    _currencyController = TextEditingController(text: widget.editAccount?.currency ?? 'INR');
    _userController = TextEditingController(text: widget.editAccount?.connectedUser ?? '');
    _selectedPlatform = widget.editAccount?.adPlatform != null && _platforms.contains(widget.editAccount?.adPlatform)
        ? widget.editAccount?.adPlatform
        : 'Google';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _currencyController.dispose();
    _userController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    int platformId = 1;
    if (_selectedPlatform != null) {
      if (_selectedPlatform!.contains('Facebook')) {
        platformId = 2;
      } else if (_selectedPlatform!.contains('LinkedIn') || _selectedPlatform!.contains('Instagram')) {
        platformId = 3;
      } else {
        platformId = 1;
      }
    }

    final response = await ApiService.createAccount(
      name: _nameController.text.trim(),
      externalAccountId: _idController.text.trim(),
      platformId: platformId,
      currency: _currencyController.text.trim().toUpperCase(),
      connectedUser: _userController.text.trim(),
      integrationType: 'OAUTH',
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (response != null && (response['success'] == true || response['id'] != null)) {
      widget.onAccountAdded();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account saved successfully'),
          backgroundColor: Color(0xFF005F60),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save account. Please check details.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(22.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.editAccount == null ? 'Add account' : 'Edit account',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.close_rounded, color: Color(0xFF94A3B8), size: 22),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Connect through OAuth/API metadata. Raw advertising passwords are never stored.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF64748B),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 20),

                _buildLabel('Account name'),
                _buildTextField(
                  controller: _nameController,
                  hint: 'e.g. Nyxora Growth Ads',
                ),
                const SizedBox(height: 16),

                _buildLabel('Ad Platform'),
                DropdownButtonFormField<String>(
                  initialValue: _selectedPlatform,
                  hint: const Text(
                    'Select platform',
                    style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                  ),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                  items: _platforms.map((String platform) {
                    return DropdownMenuItem<String>(
                      value: platform,
                      child: Text(platform, style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B))),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedPlatform = val),
                  validator: (val) => (val == null || val.isEmpty) ? 'Please select a platform' : null,
                  decoration: _inputDecoration(''),
                ),
                const SizedBox(height: 16),

                _buildLabel('Account ID'),
                _buildTextField(
                  controller: _idController,
                  hint: 'act_123456789',
                ),
                const SizedBox(height: 16),

                _buildLabel('Currency (e.g. INR, USD)'),
                _buildTextField(
                  controller: _currencyController,
                  hint: 'INR',
                ),
                const SizedBox(height: 16),

                _buildLabel('Connected User'),
                _buildTextField(
                  controller: _userController,
                  hint: 'marketing@company.com',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF005F60),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                          : Text(
                        widget.editAccount == null ? 'Add account' : 'Save changes',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1E293B),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
      validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
      decoration: _inputDecoration(hint),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      filled: true,
      fillColor: Colors.white,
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
        borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5),
      ),
    );
  }
}