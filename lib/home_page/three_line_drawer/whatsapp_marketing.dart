import 'package:flutter/material.dart';

class WhatsAppMarketingView extends StatefulWidget {
  const WhatsAppMarketingView({super.key});

  @override
  State<WhatsAppMarketingView> createState() => _WhatsAppMarketingViewState();
}

class _WhatsAppMarketingViewState extends State<WhatsAppMarketingView> {
  final bool _showUnauthorizedBanner = true;

  // Dynamic state records
  final List<Map<String, dynamic>> _campaigns = [];
  final List<Map<String, dynamic>> _configuredWhatsAppSystems = [];
  final List<Map<String, dynamic>> _approvedTemplates = [];

  // Reusable Searchable Dropdown Popup Widget
  Widget _buildSearchableDropdown({
    required String label,
    required String hint,
    required String? selectedValue,
    required List<String> items,
    required ValueChanged<String?> onChanged,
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
                                        onChanged(item);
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
                          const Icon(Icons.search_rounded, size: 16, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 8),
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

  // --- MODAL: Add WhatsApp Configuration ---
  void _openAddWhatsAppConfigurationDialog(StateSetter setModalState) {
    final systemNameController = TextEditingController();
    final phoneIdController = TextEditingController();
    final tokenController = TextEditingController();
    final apiUrlController = TextEditingController(text: 'https://graph.facebook.com/v17.0');
    String? selectedAccount;
    final List<String> availableAccounts = ['Primary WhatsApp Account', 'Business Account A', 'Marketing Account B'];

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
                      const Text('Add WhatsApp configuration', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      const SizedBox(height: 4),
                      const Text('Connect one Meta WhatsApp system to use for campaigns.', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
                      const SizedBox(height: 18),
                      _buildModalTextField(controller: systemNameController, hintText: 'System name'),
                      const SizedBox(height: 12),
                      _buildSearchableDropdown(
                        label: 'Account',
                        hint: 'No accounts available',
                        selectedValue: selectedAccount,
                        items: availableAccounts,
                        onChanged: (val) => setDialogState(() => selectedAccount = val),
                      ),
                      const SizedBox(height: 12),
                      _buildModalTextField(controller: phoneIdController, hintText: 'Phone number ID'),
                      const SizedBox(height: 12),
                      _buildModalTextField(controller: tokenController, hintText: 'Meta access token', obscureText: true),
                      const SizedBox(height: 12),
                      _buildModalTextField(controller: apiUrlController, hintText: 'Graph API URL'),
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
                              if (systemNameController.text.trim().isNotEmpty) {
                                setState(() {
                                  _configuredWhatsAppSystems.add({
                                    'name': systemNameController.text.trim(),
                                    'phoneId': phoneIdController.text.trim(),
                                    'account': selectedAccount ?? 'Default Account',
                                    'status': 'Active',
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
                            child: const Text('Add system', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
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

  // --- MODAL: Configure WhatsApp Systems Manager ---
  void _openConfigureWhatsAppModal() {
    final searchController = TextEditingController();
    String? accountFilter;
    String? statusFilter;

    showDialog(
      context: context,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredSystems = _configuredWhatsAppSystems.where((sys) {
              final query = searchController.text.toLowerCase();
              final matchesSearch = sys['name'].toString().toLowerCase().contains(query) ||
                  sys['phoneId'].toString().toLowerCase().contains(query);
              final matchesAccount = accountFilter == null || sys['account'] == accountFilter;
              final matchesStatus = statusFilter == null || sys['status'] == statusFilter;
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
                                Text('Configure WhatsApp systems', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                SizedBox(height: 3),
                                Text('Add multiple Meta WhatsApp systems and choose one per campaign.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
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
                          onPressed: () => _openAddWhatsAppConfigurationDialog(setModalState),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Add configuration', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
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
                              _buildFilterSearchBox(label: 'Search systems', hint: 'Name, phone ID, or', controller: searchController, onChanged: (_) => setModalState(() {})),
                              const SizedBox(height: 10),
                              _buildSearchableDropdown(label: 'Account', hint: 'All Account', selectedValue: accountFilter, items: ['Primary WhatsApp Account', 'Business Account A'], onChanged: (val) => setModalState(() => accountFilter = val)),
                              const SizedBox(height: 10),
                              _buildSearchableDropdown(label: 'Status', hint: 'All Status', selectedValue: statusFilter, items: ['Active', 'Inactive'], onChanged: (val) => setModalState(() => statusFilter = val)),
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
                                          hintText: 'Name, phone ID, or',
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
                                    _buildSearchableDropdown(label: '', hint: 'All Account', selectedValue: accountFilter, items: ['Primary WhatsApp Account', 'Business Account A'], onChanged: (val) => setModalState(() => accountFilter = val)),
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
                                    _buildSearchableDropdown(label: '', hint: 'All Status', selectedValue: statusFilter, items: ['Active', 'Inactive'], onChanged: (val) => setModalState(() => statusFilter = val)),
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
                      if (filteredSystems.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36.0),
                          child: Center(
                            child: Text('No WhatsApp systems configured yet.', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredSystems.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = filteredSystems[index];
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
                                        Text(item['name'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                        const SizedBox(height: 2),
                                        Text('Phone ID: ${item['phoneId']} • Account: ${item['account']}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFDC2626)),
                                    onPressed: () {
                                      setState(() {
                                        _configuredWhatsAppSystems.removeAt(index);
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

  // --- MODAL: Add Approved Template Dialog ---
  void _openAddTemplateDialog(StateSetter setModalState) {
    final nameController = TextEditingController();
    final providerNameController = TextEditingController();
    final bodyController = TextEditingController();
    String selectedCategory = 'PROMOTIONS';
    String? selectedConfig;

    final configOptions = _configuredWhatsAppSystems.isNotEmpty
        ? _configuredWhatsAppSystems.map((sys) => sys['name'].toString()).toList()
        : <String>[];

    final categories = ['PROMOTIONS', 'PRODUCT_ANNOUNCEMENTS', 'EVENTS', 'FOLLOW_UPS', 'OFFERS', 'RENEWALS'];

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
                      const Text('Add approved template', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      const SizedBox(height: 4),
                      const Text('Review all approved templates before adding a new one.', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
                      const SizedBox(height: 18),
                      _buildModalTextField(controller: nameController, hintText: 'Template name'),
                      const SizedBox(height: 12),
                      _buildModalTextField(controller: providerNameController, hintText: 'Provider template name'),
                      const SizedBox(height: 12),
                      _buildSearchableDropdown(
                        label: 'WhatsApp configuration',
                        hint: 'No configurations available',
                        selectedValue: selectedConfig,
                        items: configOptions,
                        onChanged: (val) => setDialogState(() => selectedConfig = val),
                      ),
                      const SizedBox(height: 12),
                      _buildSearchableDropdown(
                        label: '',
                        hint: 'PROMOTIONS',
                        selectedValue: selectedCategory,
                        items: categories,
                        onChanged: (val) => setDialogState(() => selectedCategory = val!),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: bodyController,
                        maxLines: 4,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Template body',
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
                          contentPadding: const EdgeInsets.all(12),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('Category: $selectedCategory', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      const SizedBox(height: 14),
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
                                  _approvedTemplates.add({
                                    'name': nameController.text.trim(),
                                    'category': selectedCategory,
                                    'body': bodyController.text.trim(),
                                    'config': selectedConfig ?? 'Default Configuration',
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
                            child: const Text('Save approved template', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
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

  // --- MODAL: Approved WhatsApp Templates Manager ---
  void _openTemplatesModal() {
    final searchController = TextEditingController();
    String? providerFilter;
    String? categoryFilter;

    showDialog(
      context: context,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredTemplates = _approvedTemplates.where((tpl) {
              final query = searchController.text.toLowerCase();
              final matchesSearch = tpl['name'].toString().toLowerCase().contains(query) ||
                  tpl['body'].toString().toLowerCase().contains(query);
              final matchesProvider = providerFilter == null || tpl['config'] == providerFilter;
              final matchesCategory = categoryFilter == null || tpl['category'] == categoryFilter;
              return matchesSearch && matchesProvider && matchesCategory;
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
                                Text('Approved WhatsApp templates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                SizedBox(height: 3),
                                Text('Review all approved templates before adding a new one.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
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
                          label: const Text('Add template', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF005F60),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: searchController,
                        onChanged: (_) => setModalState(() {}),
                        style: const TextStyle(fontSize: 12.5),
                        decoration: InputDecoration(
                          hintText: 'Name, body, or provider',
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                          prefixIcon: const Icon(Icons.search_rounded, size: 16, color: Color(0xFF94A3B8)),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                        ),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isSmall = constraints.maxWidth < 550;
                          return isSmall
                              ? Column(
                            children: [
                              _buildSearchableDropdown(label: 'Provider', hint: 'All Provider', selectedValue: providerFilter, items: _configuredWhatsAppSystems.map((s) => s['name'].toString()).toList(), onChanged: (val) => setModalState(() => providerFilter = val)),
                              const SizedBox(height: 10),
                              _buildSearchableDropdown(
                                label: 'Category',
                                hint: 'All Category',
                                selectedValue: categoryFilter,
                                items: const ['PROMOTIONS', 'PRODUCT_ANNOUNCEMENTS', 'EVENTS', 'FOLLOW_UPS', 'OFFERS', 'RENEWALS'],
                                onChanged: (val) => setModalState(() => categoryFilter = val),
                              ),
                            ],
                          )
                              : Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Provider', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 5),
                                    _buildSearchableDropdown(label: '', hint: 'All Provider', selectedValue: providerFilter, items: _configuredWhatsAppSystems.map((s) => s['name'].toString()).toList(), onChanged: (val) => setModalState(() => providerFilter = val)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Category', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 5),
                                    _buildSearchableDropdown(
                                      label: '',
                                      hint: 'All Category',
                                      selectedValue: categoryFilter,
                                      items: const ['PROMOTIONS', 'PRODUCT_ANNOUNCEMENTS', 'EVENTS', 'FOLLOW_UPS', 'OFFERS', 'RENEWALS'],
                                      onChanged: (val) => setModalState(() => categoryFilter = val),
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
                          providerFilter = null;
                          categoryFilter = null;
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
                      if (filteredTemplates.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36.0),
                          child: Center(
                            child: Text('No approved templates configured.', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredTemplates.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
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
                                        Text('Category: ${tpl['category']} • Config: ${tpl['config']}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFDC2626)),
                                    onPressed: () {
                                      setState(() {
                                        _approvedTemplates.removeAt(index);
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

  // --- MODAL: Create WhatsApp Campaign ---
  void _openCreateCampaignDialog() {
    final nameController = TextEditingController();
    final senderPhoneController = TextEditingController();
    String? selectedSystem;
    String? selectedTemplate;

    final systemOptions = _configuredWhatsAppSystems.isNotEmpty
        ? _configuredWhatsAppSystems.map((sys) => sys['name'].toString()).toList()
        : <String>[];

    final templateOptions = _approvedTemplates.isNotEmpty
        ? _approvedTemplates.map((tpl) => tpl['name'].toString()).toList()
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
                      const Text('Create WhatsApp campaign', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      const SizedBox(height: 18),
                      _buildModalTextField(controller: nameController, hintText: 'Campaign name'),
                      const SizedBox(height: 12),
                      _buildModalTextField(controller: senderPhoneController, hintText: 'Sender phone number'),
                      const SizedBox(height: 12),
                      _buildSearchableDropdown(
                        label: 'WhatsApp system',
                        hint: 'Choose WhatsApp system',
                        selectedValue: selectedSystem,
                        items: systemOptions,
                        onChanged: (val) => setDialogState(() => selectedSystem = val),
                      ),
                      const SizedBox(height: 12),
                      _buildSearchableDropdown(
                        label: 'Approved template',
                        hint: 'Choose approved template',
                        selectedValue: selectedTemplate,
                        items: templateOptions,
                        onChanged: (val) => setDialogState(() => selectedTemplate = val),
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
                                  _campaigns.add({
                                    'name': nameController.text.trim(),
                                    'sender': senderPhoneController.text.trim().isNotEmpty ? senderPhoneController.text.trim() : 'Default',
                                    'system': selectedSystem ?? 'None',
                                    'template': selectedTemplate ?? 'None',
                                    'status': 'Draft',
                                    'sent': 0,
                                    'delivered': 0,
                                    'failed': 0,
                                  });
                                });
                              }
                              Navigator.pop(dialogContext);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF005F60),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Save', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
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
          'WhatsApp Marketing',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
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
                        Icon(Icons.chat_bubble_outline_rounded, size: 14, color: Color(0xFF0D9488)),
                        SizedBox(width: 6),
                        Text(
                          'CUSTOMER CONVERSATIONS',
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
                      'WhatsApp Marketing',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Use approved templates and message only recipients who have consented.',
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
                      label: 'Configure WhatsApp',
                      onPressed: _openConfigureWhatsAppModal,
                    ),
                    _buildOutlineButton(
                      icon: Icons.add,
                      label: 'Add template',
                      onPressed: _openTemplatesModal,
                    ),
                    ElevatedButton.icon(
                      onPressed: _openCreateCampaignDialog,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text(
                        'Create campaign',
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
                                'WhatsApp campaigns',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Select a campaign to view provider delivery results.',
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
                                Icons.chat_bubble_outline_rounded,
                                size: 28,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No WhatsApp campaigns yet',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF334155),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Create your first campaign to view provider delivery results.',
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
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return _buildWhatsAppCampaignCard(_campaigns[index]);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWhatsAppCampaignCard(Map<String, dynamic> item) {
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
              _buildCardDetail(Icons.send_outlined, 'Sender', item['sender'] ?? 'Default'),
              _buildCardDetail(Icons.settings_input_component_rounded, 'System', item['system'] ?? 'N/A'),
              _buildCardDetail(Icons.description_outlined, 'Template', item['template'] ?? 'N/A'),
              _buildCardDetail(Icons.outgoing_mail, 'Sent', '${item['sent'] ?? 0}'),
              _buildCardDetail(Icons.done_all_rounded, 'Delivered', '${item['delivered'] ?? 0}'),
              _buildCardDetail(Icons.error_outline_rounded, 'Failed', '${item['failed'] ?? 0}'),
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