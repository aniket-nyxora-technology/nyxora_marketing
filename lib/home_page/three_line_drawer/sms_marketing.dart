import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';
import 'package:bazaar_flow/services/nyxora_marketing_api_service.dart';

class SMSMarketingView extends StatefulWidget {
  const SMSMarketingView({super.key});

  @override
  State<SMSMarketingView> createState() => _SMSMarketingViewState();
}

class _SMSMarketingViewState extends State<SMSMarketingView> {
  final NyxoraMarketingApiService _smsApi = NyxoraMarketingApiService();
  final bool _showUnauthorizedBanner = false;
  bool _isLoading = true;
  bool _showBackToTopButton = false;

  final ScrollController _scrollController = ScrollController();

  // Dynamic state records
  List<Map<String, dynamic>> _campaigns = [];
  List<Map<String, dynamic>> _smsConfigurations = [];
  List<Map<String, dynamic>> _smsAudiences = [];
  List<Map<String, dynamic>> _smsTemplates = [];

  @override
  void initState() {
    super.initState();
    _fetchSmsData();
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
  void dispose() {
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

  List<Map<String, dynamic>> _smsRows(Map<String, dynamic> response) {
    dynamic data = response['data'] ?? response['items'] ?? response;
    if (data is Map) {
      for (final key in const [
        'campaigns',
        'providers',
        'resources',
        'audiences',
        'templates',
        'items',
        'records',
      ]) {
        if (data[key] is List) {
          data = data[key];
          break;
        }
      }
    }
    if (data is List) {
      return data.whereType<Map>().map(Map<String, dynamic>.from).toList();
    }
    if (data is Map && data.isNotEmpty && data['id'] != null) {
      return [Map<String, dynamic>.from(data)];
    }
    return [];
  }

  void _fetchSmsData() async {
    setState(() => _isLoading = true);
    try {
      final responses = await Future.wait([
        _smsApi.getSmsCampaigns(),
        _smsApi.getSmsProviders(includeInactive: true),
        _smsApi.getSmsResources(kind: 'audience', includeInactive: true),
        _smsApi.getSmsResources(kind: 'template', includeInactive: true),
      ]);

      if (!mounted) return;

      setState(() {
        if (responses[0]['success'] == true) {
          final rows = _smsRows(responses[0]);
          if (rows.isNotEmpty) {
            _campaigns = rows.map((item) {
              return {
                'id': item['id'],
                'name': item['name'] ?? item['title'] ?? 'SMS Campaign',
                'config': item['provider'] is Map ? item['provider']['name'] : (item['config'] ?? 'Primary SMS'),
                'audience': item['audience'] is Map ? item['audience']['name'] : (item['audience'] ?? 'Active Customers'),
                'template': item['template'] is Map ? item['template']['name'] : (item['template'] ?? 'N/A'),
                'schedule': item['scheduledAt'] ?? 'Immediate',
                'status': item['status'] ?? 'Draft',
                'sent': item['sent'] ?? 0,
                'delivered': item['delivered'] ?? 0,
              };
            }).toList();
          }
        }

        if (responses[1]['success'] == true) {
          final rows = _smsRows(responses[1]);
          if (rows.isNotEmpty) {
            _smsConfigurations = rows.map((item) {
              return {
                'id': item['id'],
                'name': item['name'] ?? 'SMS Provider',
                'sender': item['sender'] ?? 'NYXORA',
                'account': item['account'] is Map ? item['account']['name'] : (item['account'] ?? 'Nyxora'),
                'status': item['active'] == false ? 'Inactive' : 'Active',
              };
            }).toList();
          }
        }

        if (responses[2]['success'] == true) {
          final rows = _smsRows(responses[2]);
          if (rows.isNotEmpty) {
            _smsAudiences = rows.map((item) {
              final recs = item['recipients'];
              final recCount = recs is List ? recs.length : 0;
              return {
                'id': item['id'],
                'name': item['name'] ?? 'Audience',
                'config': item['provider'] is Map ? item['provider']['name'] : (item['config'] ?? 'Primary SMS'),
                'numbers': '$recCount Numbers',
                'status': item['active'] == false ? 'Inactive' : 'Active',
              };
            }).toList();
          }
        }

        if (responses[3]['success'] == true) {
          final rows = _smsRows(responses[3]);
          if (rows.isNotEmpty) {
            _smsTemplates = rows.map((item) {
              return {
                'id': item['id'],
                'name': item['name'] ?? 'Template',
                'config': item['provider'] is Map ? item['provider']['name'] : (item['config'] ?? 'Primary SMS'),
                'message': item['body'] ?? '',
                'status': item['active'] == false ? 'Inactive' : 'Active',
              };
            }).toList();
          }
        }

        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Reusable Searchable Dropdown Popup Widget with explicit nullable callback support
  Widget _buildSearchableDropdown({
    required String label,
    required String hint,
    required String? selectedValue,
    required List<String> items,
    required void Function(String?)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 6),
        ],
        FormField<String>(
          builder: (FormFieldState<String> state) {
            return InputDecorator(
              decoration: InputDecoration(
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                errorText: state.errorText,
              ),
              child: PopupMenuButton<String>(
                offset: const Offset(0, 44),
                constraints: const BoxConstraints(minWidth: 320, maxWidth: 460),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                itemBuilder: (popupContext) {
                  String searchKeyword = '';
                  return [
                    PopupMenuItem(
                      enabled: false,
                      child: StatefulBuilder(
                        builder: (context, setMenuState) {
                          final filteredItems = items
                              .where((item) => item.toLowerCase().contains(searchKeyword.toLowerCase()))
                              .toList();

                          return SizedBox(
                            width: 400,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: const Color(0xFFCBD5E1)),
                                  ),
                                  child: TextField(
                                    autofocus: true,
                                    style: const TextStyle(fontSize: 12.5),
                                    decoration: const InputDecoration(
                                      hintText: 'Search...',
                                      hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                                      prefixIcon: Icon(Icons.search_rounded, size: 16, color: Color(0xFF94A3B8)),
                                      contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                                      border: InputBorder.none,
                                    ),
                                    onChanged: (val) {
                                      setMenuState(() => searchKeyword = val);
                                    },
                                  ),
                                ),
                                const SizedBox(height: 8),
                                if (filteredItems.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 14.0, horizontal: 4.0),
                                    child: Text('No matches found.', style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8))),
                                  )
                                else
                                  ...filteredItems.map((item) {
                                    return InkWell(
                                      onTap: () {
                                        if (onChanged != null) {
                                          onChanged(item);
                                        }
                                        Navigator.pop(popupContext);
                                      },
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                        child: Text(item, style: const TextStyle(fontSize: 13, color: Color(0xFF334155))),
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ];
                },
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          if (label.isEmpty) ...[
                            const Icon(Icons.search_rounded, size: 16, color: Color(0xFF94A3B8)),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            selectedValue ?? hint,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: selectedValue == null ? const Color(0xFF94A3B8) : const Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Color(0xFF64748B)),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // --- MODAL: Add SMS Configuration ---
  void _openAddConfigurationDialog(StateSetter setModalState) {
    final nameController = TextEditingController();
    final senderController = TextEditingController();
    String? selectedAccount;
    final List<String> availableAccounts = ['Primary SMS Account', 'Marketing Account A', 'Transactional Account B'];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Add SMS configuration', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      const SizedBox(height: 4),
                      const Text('Connect an SMS system for campaign delivery.', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
                      const SizedBox(height: 18),
                      _buildModalTextField(controller: nameController, hintText: 'Configuration name'),
                      const SizedBox(height: 12),
                      _buildSearchableDropdown(
                        label: 'Account',
                        hint: 'No accounts available',
                        selectedValue: selectedAccount,
                        items: availableAccounts,
                        onChanged: (val) => setDialogState(() => selectedAccount = val),
                      ),
                      const SizedBox(height: 12),
                      _buildModalTextField(controller: senderController, hintText: 'Sender ID or phone number'),
                      const SizedBox(height: 18),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Cancel', style: TextStyle(fontSize: 13, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () async {
                              if (nameController.text.trim().isNotEmpty) {
                                final response = await ApiService.createSmsProvider(
                                  name: nameController.text.trim(),
                                  providerType: 'SMS',
                                );

                                if (!context.mounted) return;

                                if (response != null && (response['success'] == true || response['status'] == 201 || response['id'] != null)) {
                                  setState(() {
                                    _smsConfigurations.add({
                                      'name': nameController.text.trim(),
                                      'sender': senderController.text.trim(),
                                      'account': selectedAccount ?? 'Default Account',
                                      'status': 'Active',
                                    });
                                  });
                                  setModalState(() {});
                                  Navigator.pop(dialogContext);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('SMS provider added successfully!'), backgroundColor: Color(0xFF10B981)),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Failed to add SMS provider.'), backgroundColor: Colors.red),
                                  );
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF005F60),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Save configuration', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          ),
                        ],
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

  // --- MODAL: SMS Configurations Manager ---
  void _openConfigurationsModal() {
    final searchController = TextEditingController();
    String? accountFilter;
    String? statusFilter;

    showDialog(
      context: context,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredConfigs = _smsConfigurations.where((cfg) {
              final query = searchController.text.toLowerCase();
              final matchesSearch = cfg['name'].toString().toLowerCase().contains(query) ||
                  cfg['sender'].toString().toLowerCase().contains(query);
              final matchesAccount = accountFilter == null || cfg['account'] == accountFilter;
              final matchesStatus = statusFilter == null || cfg['status'] == statusFilter;
              return matchesSearch && matchesAccount && matchesStatus;
            }).toList();

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 750),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text('SMS configurations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                SizedBox(height: 3),
                                Text('Manage all SMS systems available for campaigns.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () => Navigator.pop(modalContext),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Close', style: TextStyle(fontSize: 12.5, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 42,
                        child: ElevatedButton.icon(
                          onPressed: () => _openAddConfigurationDialog(setModalState),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Add new configuration', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF005F60),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isSmall = constraints.maxWidth < 600;
                          return isSmall
                              ? Column(
                            children: [
                              _buildFilterSearchBox(label: 'Search systems', hint: 'Name or sender', controller: searchController, onChanged: (_) => setModalState(() {})),
                              const SizedBox(height: 10),
                              _buildSearchableDropdown(
                                label: 'Account',
                                hint: 'All Account',
                                selectedValue: accountFilter,
                                items: ['Primary SMS Account', 'Marketing Account A'],
                                onChanged: (val) => setModalState(() => accountFilter = val),
                              ),
                              const SizedBox(height: 10),
                              _buildSearchableDropdown(
                                label: 'Status',
                                hint: 'All Status',
                                selectedValue: statusFilter,
                                items: ['Active', 'Inactive'],
                                onChanged: (val) => setModalState(() => statusFilter = val),
                              ),
                            ],
                          )
                              : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Search systems', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 5),
                                    SizedBox(
                                      height: 42,
                                      child: TextField(
                                        controller: searchController,
                                        onChanged: (_) => setModalState(() {}),
                                        style: const TextStyle(fontSize: 12.5),
                                        decoration: InputDecoration(
                                          hintText: 'Name or sender',
                                          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                                          prefixIcon: const Icon(Icons.search_rounded, size: 16, color: Color(0xFF94A3B8)),
                                          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Account', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 5),
                                    _buildSearchableDropdown(
                                      label: '',
                                      hint: 'All Account',
                                      selectedValue: accountFilter,
                                      items: ['Primary SMS Account', 'Marketing Account A'],
                                      onChanged: (val) => setModalState(() => accountFilter = val),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Status', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 5),
                                    _buildSearchableDropdown(
                                      label: '',
                                      hint: 'All Status',
                                      selectedValue: statusFilter,
                                      items: ['Active', 'Inactive'],
                                      onChanged: (val) => setModalState(() => statusFilter = val),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: () {
                          searchController.clear();
                          accountFilter = null;
                          statusFilter = null;
                          setModalState(() {});
                        },
                        borderRadius: BorderRadius.circular(4),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4.0),
                          child: Text(
                            'RESET FILTERS',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, letterSpacing: 0.5, color: Color(0xFF005F60)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 14),
                      if (filteredConfigs.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36.0),
                          child: Center(
                            child: Text('No SMS configurations added yet.', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredConfigs.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final cfg = filteredConfigs[index];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(cfg['name'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                        const SizedBox(height: 2),
                                        Text('Sender: ${cfg['sender']} • Account: ${cfg['account']}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFDC2626)),
                                    onPressed: () {
                                      setState(() {
                                        _smsConfigurations.removeAt(index);
                                      });
                                      setModalState(() {});
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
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

  // --- MODAL: Add SMS Audience Dialog ---
  void _openAddAudienceDialog(StateSetter setModalState) {
    final nameController = TextEditingController();
    final numbersController = TextEditingController();
    String? selectedConfig;

    final configOptions = _smsConfigurations.isNotEmpty
        ? _smsConfigurations.map((cfg) => cfg['name'].toString()).toList()
        : <String>[];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Add SMS audience', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      const SizedBox(height: 18),
                      _buildModalTextField(controller: nameController, hintText: 'Audience name'),
                      const SizedBox(height: 12),
                      _buildSearchableDropdown(
                        label: 'SMS configuration',
                        hint: 'No SMS configurations available',
                        selectedValue: selectedConfig,
                        items: configOptions,
                        onChanged: (val) => setDialogState(() => selectedConfig = val),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: numbersController,
                        maxLines: 4,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Phone numbers separated by commas or new lines',
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
                          contentPadding: const EdgeInsets.all(12),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Cancel', style: TextStyle(fontSize: 13, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () {
                              if (nameController.text.trim().isNotEmpty) {
                                setState(() {
                                  _smsAudiences.add({
                                    'name': nameController.text.trim(),
                                    'config': selectedConfig ?? 'Default Configuration',
                                    'numbers': numbersController.text.trim(),
                                  });
                                });
                                setModalState(() {});
                              }
                              Navigator.pop(dialogContext);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF005F60),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Save audience', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          ),
                        ],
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

  // --- MODAL: SMS Audiences Manager ---
  void _openAudiencesModal() {
    final searchController = TextEditingController();
    String? configFilter;

    showDialog(
      context: context,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredAudiences = _smsAudiences.where((aud) {
              final query = searchController.text.toLowerCase();
              final matchesSearch = aud['name'].toString().toLowerCase().contains(query) ||
                  aud['numbers'].toString().toLowerCase().contains(query);
              final matchesConfig = configFilter == null || aud['config'] == configFilter;
              return matchesSearch && matchesConfig;
            }).toList();

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 750),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text('SMS audiences', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                SizedBox(height: 3),
                                Text('View all saved SMS audience records.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () => Navigator.pop(modalContext),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Close', style: TextStyle(fontSize: 12.5, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 42,
                        child: ElevatedButton.icon(
                          onPressed: () => _openAddAudienceDialog(setModalState),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Add new audience', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF005F60),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isSmall = constraints.maxWidth < 550;
                          return isSmall
                              ? Column(
                            children: [
                              _buildFilterSearchBox(label: 'Search audiences', hint: 'Name or recipient', controller: searchController, onChanged: (_) => setModalState(() {})),
                              const SizedBox(height: 10),
                              _buildSearchableDropdown(
                                label: 'SMS configuration',
                                hint: 'All SMS configuration',
                                selectedValue: configFilter,
                                items: _smsConfigurations.map((c) => c['name'].toString()).toList(),
                                onChanged: (val) => setModalState(() => configFilter = val),
                              ),
                            ],
                          )
                              : Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Search audiences', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 5),
                                    SizedBox(
                                      height: 42,
                                      child: TextField(
                                        controller: searchController,
                                        onChanged: (_) => setModalState(() {}),
                                        style: const TextStyle(fontSize: 12.5),
                                        decoration: InputDecoration(
                                          hintText: 'Name or recipient',
                                          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('SMS configuration', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 5),
                                    _buildSearchableDropdown(
                                      label: '',
                                      hint: 'All SMS configuration',
                                      selectedValue: configFilter,
                                      items: _smsConfigurations.map((c) => c['name'].toString()).toList(),
                                      onChanged: (val) => setModalState(() => configFilter = val),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 14),
                      if (filteredAudiences.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36.0),
                          child: Center(
                            child: Text('No SMS audience records yet.', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredAudiences.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final aud = filteredAudiences[index];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(aud['name'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                        const SizedBox(height: 2),
                                        Text('Config: ${aud['config']} • Numbers: ${aud['numbers']}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFDC2626)),
                                    onPressed: () {
                                      setState(() {
                                        _smsAudiences.removeAt(index);
                                      });
                                      setModalState(() {});
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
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

  // --- MODAL: Add SMS Template Dialog ---
  void _openAddTemplateDialog(StateSetter setModalState) {
    final nameController = TextEditingController();
    final messageController = TextEditingController();
    String? selectedConfig;
    int charCount = 0;

    final configOptions = _smsConfigurations.isNotEmpty
        ? _smsConfigurations.map((cfg) => cfg['name'].toString()).toList()
        : <String>[];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Add SMS template', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      const SizedBox(height: 18),
                      _buildModalTextField(controller: nameController, hintText: 'Template name'),
                      const SizedBox(height: 12),
                      _buildSearchableDropdown(
                        label: 'SMS configuration',
                        hint: 'No SMS configurations available',
                        selectedValue: selectedConfig,
                        items: configOptions,
                        onChanged: (val) => setDialogState(() => selectedConfig = val),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: messageController,
                        maxLines: 4,
                        maxLength: 160,
                        onChanged: (val) {
                          setDialogState(() => charCount = val.length);
                        },
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'SMS message',
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
                          contentPadding: const EdgeInsets.all(12),
                          filled: true,
                          fillColor: Colors.white,
                          counterText: '',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text('$charCount/160', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () async {
                              if (nameController.text.trim().isNotEmpty) {
                                await ApiService.createSmsResource(
                                  title: nameController.text.trim(),
                                  link: 'https://example.com',
                                );
                                if (!dialogContext.mounted) return;
                              }
                              Navigator.pop(dialogContext);
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Cancel', style: TextStyle(fontSize: 13, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () async {
                              if (nameController.text.trim().isNotEmpty) {
                                final response = await ApiService.createSmsResource(
                                  title: nameController.text.trim(),
                                  link: 'https://example.com',
                                );

                                if (!context.mounted) return;

                                if (response != null && (response['success'] == true || response['status'] == 201 || response['id'] != null)) {
                                  setState(() {
                                    _smsTemplates.add({
                                      'name': nameController.text.trim(),
                                      'config': selectedConfig ?? 'Default Configuration',
                                      'message': messageController.text.trim(),
                                    });
                                  });
                                  setModalState(() {});
                                  Navigator.pop(dialogContext);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('SMS template created successfully!'), backgroundColor: Color(0xFF10B981)),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Failed to save template.'), backgroundColor: Colors.red),
                                  );
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF005F60),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Save template', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          ),
                        ],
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

  // --- MODAL: SMS Templates Manager ---
  void _openTemplatesModal() {
    final searchController = TextEditingController();
    String? configFilter;

    showDialog(
      context: context,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredTemplates = _smsTemplates.where((tpl) {
              final query = searchController.text.toLowerCase();
              final matchesSearch = tpl['name'].toString().toLowerCase().contains(query) ||
                  tpl['message'].toString().toLowerCase().contains(query);
              final matchesConfig = configFilter == null || tpl['config'] == configFilter;
              return matchesSearch && matchesConfig;
            }).toList();

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 750),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text('SMS templates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                SizedBox(height: 3),
                                Text('View all saved SMS template records.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () => Navigator.pop(modalContext),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Close', style: TextStyle(fontSize: 12.5, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 42,
                        child: ElevatedButton.icon(
                          onPressed: () => _openAddTemplateDialog(setModalState),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Add new template', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF005F60),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isSmall = constraints.maxWidth < 550;
                          return isSmall
                              ? Column(
                            children: [
                              _buildFilterSearchBox(label: 'Search templates', hint: 'Name or message content', controller: searchController, onChanged: (_) => setModalState(() {})),
                              const SizedBox(height: 10),
                              _buildSearchableDropdown(
                                label: 'SMS configuration',
                                hint: 'All SMS configuration',
                                selectedValue: configFilter,
                                items: _smsConfigurations.map((c) => c['name'].toString()).toList(),
                                onChanged: (val) => setModalState(() => configFilter = val),
                              ),
                            ],
                          )
                              : Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Search templates', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 5),
                                    SizedBox(
                                      height: 42,
                                      child: TextField(
                                        controller: searchController,
                                        onChanged: (_) => setModalState(() {}),
                                        style: const TextStyle(fontSize: 12.5),
                                        decoration: InputDecoration(
                                          hintText: 'Name or message content',
                                          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('SMS configuration', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 5),
                                    _buildSearchableDropdown(
                                      label: '',
                                      hint: 'All SMS configuration',
                                      selectedValue: configFilter,
                                      items: _smsConfigurations.map((c) => c['name'].toString()).toList(),
                                      onChanged: (val) => setModalState(() => configFilter = val),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 14),
                      if (filteredTemplates.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36.0),
                          child: Center(
                            child: Text('No SMS template records yet.', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredTemplates.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final tpl = filteredTemplates[index];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(tpl['name'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                        const SizedBox(height: 2),
                                        Text('Config: ${tpl['config']} • Message: ${tpl['message']}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFDC2626)),
                                    onPressed: () {
                                      setState(() {
                                        _smsTemplates.removeAt(index);
                                      });
                                      setModalState(() {});
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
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

  // --- MODAL: Create SMS Campaign ---
  void _openCreateCampaignDialog() {
    final nameController = TextEditingController();
    final scheduleController = TextEditingController();
    String? selectedConfig;
    String? selectedAudience;
    String? selectedTemplate;
    bool isSubmitting = false;

    final configOptions = _smsConfigurations.isNotEmpty
        ? _smsConfigurations.map((c) => c['name'].toString()).toList()
        : <String>[];

    final audienceOptions = _smsAudiences.isNotEmpty
        ? _smsAudiences.map((a) => a['name'].toString()).toList()
        : <String>[];

    final templateOptions = _smsTemplates.isNotEmpty
        ? _smsTemplates.map((t) => t['name'].toString()).toList()
        : <String>[];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickScheduleDateTime() async {
              final DateTime? pickedDate = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime(2100),
              );
              if (pickedDate == null || !dialogContext.mounted) return;

              final TimeOfDay? pickedTime = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.now(),
              );
              if (pickedTime == null || !dialogContext.mounted) return;

              final fDay = pickedDate.day.toString().padLeft(2, '0');
              final fMonth = pickedDate.month.toString().padLeft(2, '0');
              final fYear = pickedDate.year.toString();
              final fHour = pickedTime.hour.toString().padLeft(2, '0');
              final fMin = pickedTime.minute.toString().padLeft(2, '0');

              setDialogState(() {
                scheduleController.text = '$fDay-$fMonth-$fYear $fHour:$fMin';
              });
            }

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 550),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Create SMS campaign', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      const SizedBox(height: 3),
                      const Text('Choose the audience, message template, and delivery time.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      const SizedBox(height: 18),
                      _buildModalTextField(controller: nameController, hintText: 'Campaign name'),
                      const SizedBox(height: 12),
                      _buildSearchableDropdown(
                        label: 'SMS configuration',
                        hint: 'Select SMS configuration',
                        selectedValue: selectedConfig,
                        items: configOptions,
                        onChanged: (val) => setDialogState(() => selectedConfig = val),
                      ),
                      const SizedBox(height: 12),
                      _buildSearchableDropdown(
                        label: 'Audience',
                        hint: configOptions.isEmpty ? 'Select configuration first' : 'Select audience',
                        selectedValue: selectedAudience,
                        items: audienceOptions,
                        onChanged: configOptions.isEmpty ? null : (val) => setDialogState(() => selectedAudience = val),
                      ),
                      const SizedBox(height: 12),
                      _buildSearchableDropdown(
                        label: 'Template',
                        hint: configOptions.isEmpty ? 'Select configuration first' : 'Select template',
                        selectedValue: selectedTemplate,
                        items: templateOptions,
                        onChanged: configOptions.isEmpty ? null : (val) => setDialogState(() => selectedTemplate = val),
                      ),
                      const SizedBox(height: 12),
                      const Text('Schedule (optional)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 42,
                        child: TextField(
                          controller: scheduleController,
                          readOnly: true,
                          onTap: pickScheduleDateTime,
                          style: const TextStyle(fontSize: 12.5),
                          decoration: InputDecoration(
                            hintText: 'dd-mm-yyyy --:--',
                            hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.calendar_today_outlined, size: 16, color: Color(0xFF005F60)),
                              onPressed: pickScheduleDateTime,
                            ),
                            contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Cancel', style: TextStyle(fontSize: 13, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: isSubmitting
                                ? null
                                : () async {
                              if (nameController.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please enter campaign name!'), backgroundColor: Colors.red),
                                );
                                return;
                              }

                              setDialogState(() => isSubmitting = true);

                              final response = await ApiService.createSmsCampaign(
                                name: nameController.text.trim(),
                                message: selectedTemplate ?? 'Default SMS Message',
                              );

                              if (!context.mounted) return;

                              setDialogState(() => isSubmitting = false);

                              if (response != null && (response['success'] == true || response['status'] == 201 || response['id'] != null)) {
                                setState(() {
                                  _campaigns.add({
                                    'name': nameController.text.trim(),
                                    'config': selectedConfig ?? 'Default',
                                    'audience': selectedAudience ?? 'All',
                                    'template': selectedTemplate ?? 'None',
                                    'schedule': scheduleController.text.trim().isNotEmpty ? scheduleController.text.trim() : 'Immediate',
                                    'status': 'Draft',
                                    'sent': 0,
                                    'delivered': 0,
                                  });
                                });

                                Navigator.pop(dialogContext);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('SMS campaign created successfully!'), backgroundColor: Color(0xFF10B981)),
                                );
                              } else {
                                final errorMsg = response != null && response['message'] != null ? response['message'] : 'Failed to create campaign.';
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF005F60),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: isSubmitting
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Text('Save campaign', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          ),
                        ],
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

  Widget _buildModalTextField({
    required TextEditingController controller,
    required String hintText,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return SizedBox(
      height: 42,
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const tealColor = Color(0xFF005F60);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        elevation: 1,
        title: const Text(
          'SMS Marketing',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0F3966)))
          : SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                        Icon(Icons.sms_outlined, size: 14, color: Color(0xFF0D9488)),
                        SizedBox(width: 6),
                        Text(
                          'CUSTOMER ENGAGEMENT',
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
                      'SMS Marketing',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Send promotional and transactional SMS campaigns to your audience.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildOutlineButton(
                      icon: Icons.tune_rounded,
                      label: 'Configure SMS',
                      onPressed: _openConfigurationsModal,
                    ),
                    _buildOutlineButton(
                      icon: Icons.people_outline_rounded,
                      label: 'Audiences',
                      onPressed: _openAudiencesModal,
                    ),
                    _buildOutlineButton(
                      icon: Icons.email_outlined,
                      label: 'Templates',
                      onPressed: _openTemplatesModal,
                    ),
                    ElevatedButton.icon(
                      onPressed: _openCreateCampaignDialog,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text(
                        'Create SMS campaign',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tealColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (_showUnauthorizedBanner) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFFE4E6)),
                ),
                child: const Text(
                  'Unauthorized',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFBE123C),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'SMS campaigns',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Select a campaign to inspect delivery results.',
                                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'No filters applied',
                              style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.tune_rounded, size: 14),
                              label: const Text('Filters', style: TextStyle(fontSize: 12)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF334155),
                                side: const BorderSide(color: Color(0xFFCBD5E1)),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: _campaigns.isEmpty
                        ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.sms_outlined,
                                size: 28,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No SMS campaigns yet',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF334155),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Create your first campaign to track deliveries.',
                              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                    )
                        : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _campaigns.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return _buildSMSCampaignCard(_campaigns[index]);
                      },
                    ),
                  ),
                ],
              ),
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

  Widget _buildSMSCampaignCard(Map<String, dynamic> item) {
    final bool isSent = item['status'] == 'Sent';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item['name'] ?? '',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isSent ? const Color(0xFFECFDF5) : const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSent ? const Color(0xFFA7F3D0) : const Color(0xFFBFDBFE),
                  ),
                ),
                child: Text(
                  item['status'] ?? 'Draft',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSent ? const Color(0xFF059669) : const Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _buildCardDetail(Icons.settings_input_component_rounded, 'Config', item['config'] ?? 'Default'),
              _buildCardDetail(Icons.people_outline_rounded, 'Audience', item['audience'] ?? 'All'),
              _buildCardDetail(Icons.description_outlined, 'Template', item['template'] ?? 'N/A'),
              _buildCardDetail(Icons.calendar_today_outlined, 'Schedule', item['schedule'] ?? 'Immediate'),
              _buildCardDetail(Icons.outgoing_mail, 'Sent', '${item['sent'] ?? 0}'),
              _buildCardDetail(Icons.done_all_rounded, 'Delivered', '${item['delivered'] ?? 0}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardDetail(IconData icon, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 4),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
        ),
      ],
    );
  }

  Widget _buildFilterSearchBox({
    required String label,
    required String hint,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
        const SizedBox(height: 5),
        SizedBox(
          height: 42,
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: const TextStyle(fontSize: 12.5),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              prefixIcon: const Icon(Icons.search_rounded, size: 16, color: Color(0xFF94A3B8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOutlineButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 15, color: const Color(0xFF334155)),
      label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Color(0xFFCBD5E1)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}