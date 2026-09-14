import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';
import 'package:bazaar_flow/home_page/account.dart';

class EmailMarketingView extends StatefulWidget {
  const EmailMarketingView({super.key});

  @override
  State<EmailMarketingView> createState() => _EmailMarketingViewState();
}

class _EmailMarketingViewState extends State<EmailMarketingView> {
  final bool _showUnauthorizedBanner = false;
  bool _isLoading = true;
  bool _showBackToTopButton = false;

  final ScrollController _scrollController = ScrollController();

  // Dynamic email campaigns list
  List<Map<String, dynamic>> _campaigns = [];

  // Dynamic configured email systems list
  final List<Map<String, dynamic>> _configuredEmailSystems = [
    {
      'name': 'Nyxora Office Email',
      'host': 'smtp.gmail.com',
      'port': '587',
      'username': 'nyxora.office',
      'fromEmail': 'sinhhkslkj@gmail.com',
      'account': 'Nyxora',
      'status': 'Active',
      'useTls': true,
      'added': 'System',
      'edited': '-',
    },
  ];

  // Dynamic user accounts list (linked to Accounts Page)
  final List<String> _userAccounts = ['Nyxora', 'Aniket'];

  // Dynamic email audiences list
  final List<Map<String, dynamic>> _emailAudiences = [
    {
      'name': 'xyz',
      'description': 'gdjhgds',
      'config': 'Nyxora Office Email · sinhhkslkj@gmail.com',
      'subscribers': 1,
      'added': 'System',
      'edited': '-',
    },
  ];

  // Dynamic email templates list (preloaded matching Screenshot 1)
  final List<Map<String, dynamic>> _emailTemplates = [
    {
      'name': 'demo',
      'description': 'sjhkjshjkas',
      'config': 'Nyxora Office Email · sinhhkslkj@gmail.com',
      'blocks': [
        {'type': 'Heading', 'content': 'Your headline'},
        {'type': 'Text', 'content': 'Write your message here.'},
        {'type': 'Button', 'content': 'Learn more|https://'},
      ],
      'added': 'System',
      'edited': '-',
    },
  ];

  // Filters for Email Campaigns
  String _filterSearch = '';
  String _filterStatus = 'All Status';
  String _filterProvider = 'All Provider';
  String _filterAudience = 'All Audience';
  String _filterTemplate = 'All Template';

  int get _activeFilterCount {
    int count = 0;
    if (_filterSearch.trim().isNotEmpty) count++;
    if (_filterStatus != 'All Status') count++;
    if (_filterProvider != 'All Provider') count++;
    if (_filterAudience != 'All Audience') count++;
    if (_filterTemplate != 'All Template') count++;
    return count;
  }

  @override
  void initState() {
    super.initState();
    _fetchEmailCampaigns();
    _fetchUserAccounts();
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

  void _fetchUserAccounts() async {
    try {
      final res = await ApiService.getAccounts();
      if (res != null && res['success'] == true) {
        final dynamic rawData = res['data'];
        List list = [];
        if (rawData is List) {
          list = rawData;
        } else if (rawData is Map) {
          list = rawData['accounts'] ?? rawData['items'] ?? [];
        }
        final names = list
            .map((e) => (e['name'] ?? '').toString().trim())
            .where((name) => name.isNotEmpty)
            .toList();
        if (names.isNotEmpty && mounted) {
          setState(() {
            for (var n in names) {
              if (!_userAccounts.contains(n)) {
                _userAccounts.add(n);
              }
            }
          });
        }
      }
    } catch (_) {}
  }

  void _fetchEmailCampaigns() async {
    setState(() => _isLoading = true);
    final response = await ApiService.getEmailCampaigns();

    if (response != null && response['success'] == true) {
      final dynamic rawData = response['data'] ?? response['campaigns'];
      if (rawData is List) {
        setState(() {
          _campaigns = rawData.map<Map<String, dynamic>>((item) {
            return {
              'name': item['name'] ?? item['title'] ?? 'Email Campaign',
              'subject': item['subject'] ?? 'No Subject',
              'status': item['status'] ?? 'Draft',
              'audience': item['audience'] ?? 'All',
              'sender': item['sender'] ?? 'Default',
              'schedule': item['schedule'] ?? 'Immediate',
              'opened': item['opened'] ?? 0,
              'clicked': item['clicked'] ?? 0,
            };
          }).toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } else {
      // Fallback default list if API fails or returns unauthorized in test environment
      setState(() {
        _campaigns = [
          {
            'name': 'Q4 Product Launch Announcement',
            'subject': 'Discover our brand new software modules',
            'status': 'Draft',
            'audience': 'All Subscribers',
            'sender': 'Marketing Team',
            'schedule': 'Immediate',
            'opened': 0,
            'clicked': 0,
          },
        ];
        _isLoading = false;
      });
    }
  }

  // --- MODAL: Create Email Campaign Dialog ---
  void _openCreateCampaignDialog() {
    final nameController = TextEditingController();
    final subjectController = TextEditingController();
    final senderController = TextEditingController();
    final scheduleController = TextEditingController();

    String? selectedProvider;
    String? selectedAudience;
    String? selectedTemplate;
    bool isSubmitting = false;

    final providerOptions = _configuredEmailSystems.isNotEmpty
        ? _configuredEmailSystems.map((sys) => sys['name'].toString()).toList()
        : <String>[];

    final audienceOptions = _emailAudiences.isNotEmpty
        ? _emailAudiences.map((aud) => aud['name'].toString()).toList()
        : <String>[];

    final templateOptions = _emailTemplates.isNotEmpty
        ? _emailTemplates.map((tpl) => tpl['name'].toString()).toList()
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
                builder: (context, child) {
                  return Theme(
                    data: ThemeData.light().copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: Color(0xFF005F60),
                        onPrimary: Colors.white,
                        surface: Colors.white,
                        onSurface: Color(0xFF0F172A),
                      ),
                    ),
                    child: child!,
                  );
                },
              );

              if (pickedDate == null || !dialogContext.mounted) return;

              final TimeOfDay? pickedTime = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.now(),
                builder: (context, child) {
                  return Theme(
                    data: ThemeData.light().copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: Color(0xFF005F60),
                        onPrimary: Colors.white,
                        surface: Colors.white,
                        onSurface: Color(0xFF0F172A),
                      ),
                    ),
                    child: child!,
                  );
                },
              );

              if (pickedTime == null || !dialogContext.mounted) return;

              final formattedDay = pickedDate.day.toString().padLeft(2, '0');
              final formattedMonth = pickedDate.month.toString().padLeft(2, '0');
              final formattedYear = pickedDate.year.toString();
              final formattedHour = pickedTime.hour.toString().padLeft(2, '0');
              final formattedMinute = pickedTime.minute.toString().padLeft(2, '0');

              setDialogState(() {
                scheduleController.text = '$formattedDay-$formattedMonth-$formattedYear $formattedHour:$formattedMinute';
              });
            }

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 650),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22.0),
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
                                Text(
                                  'Create email campaign',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Set up the message, audience, sender, and delivery time.',
                                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.mail_outline_rounded, size: 22, color: Color(0xFF005F60)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isSmall = constraints.maxWidth < 550;
                          return isSmall
                              ? Column(
                            children: [
                              _buildFieldColumn(
                                'Email Campaign',
                                _buildModalTextField(controller: nameController, hintText: 'Campaign name'),
                              ),
                              const SizedBox(height: 12),
                              _buildFieldColumn(
                                'Email provider',
                                _buildDropdownField(
                                  value: selectedProvider,
                                  hint: 'Choose SMTP provider',
                                  items: providerOptions,
                                  onChanged: (val) => setDialogState(() => selectedProvider = val),
                                ),
                              ),
                              const SizedBox(height: 12),
                              _buildFieldColumn(
                                'Audience',
                                _buildDropdownFieldWithAction(
                                  value: selectedAudience,
                                  hint: providerOptions.isEmpty ? 'Select provider first' : 'Select audience',
                                  items: audienceOptions,
                                  onChanged: providerOptions.isEmpty ? null : (val) => setDialogState(() => selectedAudience = val),
                                  onAdd: () => _openAddAudienceDialog(setDialogState),
                                ),
                              ),
                            ],
                          )
                              : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildFieldColumn(
                                  'Email Campaign',
                                  _buildModalTextField(controller: nameController, hintText: 'Campaign name'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildFieldColumn(
                                  'Email provider',
                                  _buildDropdownField(
                                    value: selectedProvider,
                                    hint: 'Choose SMTP provider',
                                    items: providerOptions,
                                    onChanged: (val) => setDialogState(() => selectedProvider = val),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildFieldColumn(
                                  'Audience',
                                  _buildDropdownFieldWithAction(
                                    value: selectedAudience,
                                    hint: providerOptions.isEmpty ? 'Select provider first' : 'Select audience',
                                    items: audienceOptions,
                                    onChanged: providerOptions.isEmpty ? null : (val) => setDialogState(() => selectedAudience = val),
                                    onAdd: () => _openAddAudienceDialog(setDialogState),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isSmall = constraints.maxWidth < 550;
                          return isSmall
                              ? Column(
                            children: [
                              _buildFieldColumn(
                                'Template',
                                _buildDropdownFieldWithAction(
                                  value: selectedTemplate,
                                  hint: providerOptions.isEmpty ? 'Select provider first' : 'Select template',
                                  items: templateOptions,
                                  onChanged: providerOptions.isEmpty ? null : (val) => setDialogState(() => selectedTemplate = val),
                                  onAdd: () => _openAddTemplateDialog(setDialogState),
                                ),
                              ),
                              const SizedBox(height: 12),
                              _buildFieldColumn(
                                'Subject',
                                _buildModalTextField(controller: subjectController, hintText: 'Write a clear subject line'),
                              ),
                            ],
                          )
                              : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildFieldColumn(
                                  'Template',
                                  _buildDropdownFieldWithAction(
                                    value: selectedTemplate,
                                    hint: providerOptions.isEmpty ? 'Select provider first' : 'Select template',
                                    items: templateOptions,
                                    onChanged: providerOptions.isEmpty ? null : (val) => setDialogState(() => selectedTemplate = val),
                                    onAdd: () => _openAddTemplateDialog(setDialogState),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: _buildFieldColumn(
                                  'Subject',
                                  _buildModalTextField(controller: subjectController, hintText: 'Write a clear subject line'),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isSmall = constraints.maxWidth < 550;
                          return isSmall
                              ? Column(
                            children: [
                              _buildFieldColumn(
                                'Sender',
                                _buildModalTextField(controller: senderController, hintText: 'Sender name'),
                              ),
                              const SizedBox(height: 12),
                              _buildFieldColumn(
                                'Schedule',
                                _buildScheduleField(scheduleController, pickScheduleDateTime),
                              ),
                            ],
                          )
                              : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildFieldColumn(
                                  'Sender',
                                  _buildModalTextField(controller: senderController, hintText: 'Sender name'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildFieldColumn(
                                  'Schedule',
                                  _buildScheduleField(scheduleController, pickScheduleDateTime),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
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
                              if (nameController.text.trim().isEmpty || subjectController.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please fill in campaign name and subject!'), backgroundColor: Colors.red),
                                );
                                return;
                              }

                              setDialogState(() => isSubmitting = true);

                              final response = await ApiService.createEmailCampaign(
                                name: nameController.text.trim(),
                                subject: subjectController.text.trim(),
                              );

                              if (!context.mounted) return;

                              setDialogState(() => isSubmitting = false);

                              if (response != null && (response['success'] == true || response['status'] == 201 || response['id'] != null)) {
                                setState(() {
                                  _campaigns.add({
                                    'name': nameController.text.trim(),
                                    'subject': subjectController.text.trim(),
                                    'status': 'Draft',
                                    'audience': selectedAudience ?? 'All',
                                    'sender': senderController.text.trim().isNotEmpty ? senderController.text.trim() : 'Default',
                                    'schedule': scheduleController.text.trim().isNotEmpty ? scheduleController.text.trim() : 'Immediate',
                                    'opened': 0,
                                    'clicked': 0,
                                  });
                                });

                                Navigator.pop(dialogContext);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Email campaign created successfully!'), backgroundColor: Color(0xFF10B981)),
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

  Widget _buildFieldColumn(String label, Widget field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        const SizedBox(height: 5),
        field,
      ],
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?>? onChanged,
  }) {
    return Container(
      height: 40,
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
          hint: Text(hint, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF64748B)),
          onChanged: onChanged,
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, style: const TextStyle(fontSize: 12.5)))).toList(),
        ),
      ),
    );
  }

  Widget _buildDropdownFieldWithAction({
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?>? onChanged,
    required VoidCallback onAdd,
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildDropdownField(value: value, hint: hint, items: items, onChanged: onChanged),
        ),
        const SizedBox(width: 6),
        InkWell(
          onTap: onAdd,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Row(
              children: const [
                Icon(Icons.add, size: 14, color: Color(0xFF005F60)),
                Text('Add', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF005F60))),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleField(TextEditingController controller, VoidCallback onTap) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        readOnly: true,
        onTap: onTap,
        style: const TextStyle(fontSize: 12.5),
        decoration: InputDecoration(
          hintText: 'dd-mm-yyyy --:--',
          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
          suffixIcon: IconButton(
            icon: const Icon(Icons.calendar_today_outlined, size: 16, color: Color(0xFF005F60)),
            onPressed: onTap,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
        ),
      ),
    );
  }

  void _openAddAudienceDialog(StateSetter setModalState, [Map<String, dynamic>? initialAudience, int? editIndex]) {
    final nameController = TextEditingController(text: initialAudience != null ? (initialAudience['name'] ?? '') : '');
    final descriptionController = TextEditingController(text: initialAudience != null ? (initialAudience['description'] ?? '') : '');

    final configOptions = _configuredEmailSystems.isNotEmpty
        ? _configuredEmailSystems.map((sys) => '${sys['name']} · ${sys['fromEmail']}').toList()
        : <String>['Nyxora Office Email · sinhhkslkj@gmail.com'];

    String? selectedConfig = initialAudience != null && initialAudience['config'] != null
        ? initialAudience['config'].toString()
        : (configOptions.isNotEmpty ? configOptions.first : null);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: EdgeInsets.symmetric(horizontal: 16, vertical: bottomInset > 0 ? 12 : 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(left: 22, right: 22, top: 22, bottom: 22 + bottomInset),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('EMAIL MARKETING', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, letterSpacing: 0.8, color: Color(0xFF0D9488))),
                              const SizedBox(height: 2),
                              Text(editIndex != null ? 'Edit Audience' : 'Add Audience', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF64748B)),
                            onPressed: () => Navigator.pop(dialogContext),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Text('Name', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      const SizedBox(height: 6),
                      _buildModalTextField(controller: nameController, hintText: 'audience name'),
                      const SizedBox(height: 14),
                      const Text('Email configuration', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      const SizedBox(height: 6),
                      Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: (selectedConfig != null && configOptions.contains(selectedConfig)) ? selectedConfig : (configOptions.isNotEmpty ? configOptions.first : null),
                            isExpanded: true,
                            hint: const Text('No email configurations available', style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8))),
                            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                            onChanged: configOptions.isEmpty ? null : (val) => setDialogState(() => selectedConfig = val),
                            items: configOptions.map((cfg) => DropdownMenuItem(value: cfg, child: Text(cfg, style: const TextStyle(fontSize: 12.5), overflow: TextOverflow.ellipsis))).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text('Description', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      const SizedBox(height: 6),
                      TextField(
                        controller: descriptionController,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Describe this audience',
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
                          contentPadding: const EdgeInsets.all(12),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                        ),
                      ),
                      const SizedBox(height: 20),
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
                                final name = nameController.text.trim();
                                final desc = descriptionController.text.trim();
                                final cfg = selectedConfig ?? (configOptions.isNotEmpty ? configOptions.first : 'Nyxora Office Email · sinhhkslkj@gmail.com');

                                setState(() {
                                  if (editIndex != null && editIndex >= 0 && editIndex < _emailAudiences.length) {
                                    _emailAudiences[editIndex] = {
                                      ..._emailAudiences[editIndex],
                                      'name': name,
                                      'config': cfg,
                                      'description': desc,
                                      'edited': 'Just now',
                                    };
                                  } else {
                                    _emailAudiences.add({
                                      'name': name,
                                      'config': cfg,
                                      'description': desc,
                                      'subscribers': 0,
                                      'added': 'System',
                                      'edited': '-',
                                    });
                                  }
                                });
                                setModalState(() {});
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(editIndex != null ? 'Audience updated successfully!' : 'Audience created successfully!'),
                                    backgroundColor: const Color(0xFF005F60),
                                  ),
                                );
                              }
                              Navigator.pop(dialogContext);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF005F60),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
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

  void _openAddTemplateDialog(
    StateSetter setModalState, {
    Map<String, dynamic>? existingTemplate,
    int? editIndex,
  }) {
    final nameController = TextEditingController(
      text: existingTemplate != null ? (existingTemplate['name'] ?? '') : '',
    );
    final configSearchController = TextEditingController();
    bool isConfigDropdownOpen = true; // Open by default matching Screenshot 2
    String? selectedConfig = existingTemplate != null ? existingTemplate['config'] : null;

    final configOptions = <String>[];
    for (var sys in _configuredEmailSystems) {
      final name = sys['name'] ?? '';
      final fromEmail = sys['fromEmail'] ?? '';
      if (name.isNotEmpty && fromEmail.isNotEmpty) {
        configOptions.add('$name · $fromEmail');
      } else if (name.isNotEmpty) {
        configOptions.add(name);
      }
    }
    if (configOptions.isEmpty) {
      configOptions.add('Nyxora Office Email · sinhhkslkj@gmail.com');
    }

    // Initialize canvas blocks
    final List<Map<String, dynamic>> canvasBlocks = [];
    if (existingTemplate != null && existingTemplate['blocks'] is List) {
      for (var b in existingTemplate['blocks']) {
        canvasBlocks.add({
          'id': UniqueKey().toString(),
          'type': b['type'] ?? 'Text',
          'controller': TextEditingController(text: b['content'] ?? ''),
        });
      }
    } else {
      // Default matching Screenshot 2
      canvasBlocks.addAll([
        {'id': '1', 'type': 'Heading', 'controller': TextEditingController(text: 'Your headline')},
        {'id': '2', 'type': 'Text', 'controller': TextEditingController(text: 'Write your message here.')},
        {'id': '3', 'type': 'Button', 'controller': TextEditingController(text: 'Learn more|https://')},
      ]);
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            final isEditing = existingTemplate != null;

            final filteredConfigs = configOptions.where((opt) {
              final q = configSearchController.text.trim().toLowerCase();
              return q.isEmpty || opt.toLowerCase().contains(q);
            }).toList();

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: bottomInset > 0 ? 12 : 24,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 550,
                  maxHeight: MediaQuery.of(context).size.height * 0.9,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 20, 16, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'EMAIL MARKETING',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                  color: Color(0xFF0D9488),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isEditing ? 'Edit Template' : 'Add Template',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF64748B)),
                            onPressed: () => Navigator.pop(dialogContext),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),

                    // Scrollable Body
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.all(22.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Name
                            const Text(
                              'Name',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 6),
                            _buildModalTextField(
                              controller: nameController,
                              hintText: 'template name',
                            ),
                            const SizedBox(height: 16),

                            // 2. Email configuration
                            const Text(
                              'Email configuration',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Dropdown selector button
                            InkWell(
                              onTap: () {
                                setDialogState(() {
                                  isConfigDropdownOpen = !isConfigDropdownOpen;
                                });
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                height: 42,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isConfigDropdownOpen
                                        ? const Color(0xFF0D9488)
                                        : const Color(0xFFCBD5E1),
                                    width: isConfigDropdownOpen ? 1.5 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        selectedConfig ?? 'Select email configuration',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: selectedConfig != null
                                              ? const Color(0xFF0F172A)
                                              : const Color(0xFF94A3B8),
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Icon(
                                      isConfigDropdownOpen
                                          ? Icons.keyboard_arrow_up_rounded
                                          : Icons.keyboard_arrow_down_rounded,
                                      color: const Color(0xFF64748B),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Dropdown search & option card (matches Screenshot 2)
                            if (isConfigDropdownOpen) ...[
                              const SizedBox(height: 6),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFCBD5E1)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                                      child: Container(
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: const Color(0xFFE2E8F0)),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.search_rounded,
                                              size: 16,
                                              color: Color(0xFF94A3B8),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: TextField(
                                                controller: configSearchController,
                                                onChanged: (_) => setDialogState(() {}),
                                                style: const TextStyle(fontSize: 12.5),
                                                decoration: const InputDecoration(
                                                  hintText: 'Search email configurations',
                                                  hintStyle: TextStyle(
                                                    color: Color(0xFF94A3B8),
                                                    fontSize: 12,
                                                  ),
                                                  border: InputBorder.none,
                                                  isDense: true,
                                                  contentPadding: EdgeInsets.zero,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (filteredConfigs.isEmpty)
                                      const Padding(
                                        padding: EdgeInsets.all(12.0),
                                        child: Text(
                                          'No matching configurations',
                                          style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                                        ),
                                      )
                                    else
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(maxHeight: 140),
                                        child: ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: filteredConfigs.length,
                                          itemBuilder: (context, i) {
                                            final opt = filteredConfigs[i];
                                            final isSelected = selectedConfig == opt;
                                            return InkWell(
                                              onTap: () {
                                                setDialogState(() {
                                                  selectedConfig = opt;
                                                });
                                              },
                                              child: Container(
                                                color: isSelected
                                                    ? const Color(0xFFF0FDFA)
                                                    : Colors.transparent,
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 9,
                                                ),
                                                child: Text(
                                                  opt,
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    color: isSelected
                                                        ? const Color(0xFF005F60)
                                                        : const Color(0xFF1E293B),
                                                    fontWeight: isSelected
                                                        ? FontWeight.w600
                                                        : FontWeight.normal,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    // Resize glyph indicator at bottom right
                                    Align(
                                      alignment: Alignment.bottomRight,
                                      child: Padding(
                                        padding: const EdgeInsets.only(right: 6, bottom: 4),
                                        child: Icon(
                                          Icons.drag_handle_rounded,
                                          size: 14,
                                          color: Colors.grey.shade400,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 18),

                            // 3. Template builder Card
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Top bar: Template builder, subtitle, Clear canvas link
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: const [
                                            Text(
                                              'Template builder',
                                              style: TextStyle(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF0F172A),
                                              ),
                                            ),
                                            SizedBox(height: 2),
                                            Text(
                                              'Drag blocks into the canvas, then reorder them.',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: Color(0xFF64748B),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          setDialogState(() {
                                            canvasBlocks.clear();
                                          });
                                        },
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                                          child: Text(
                                            'Clear canvas',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF0D9488),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),

                                  // Blocks palette and Canvas in 2-column layout
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Left Column: BLOCKS
                                      SizedBox(
                                        width: 105,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'BLOCKS',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.6,
                                                color: Color(0xFF64748B),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            _buildTemplateBlockChip(
                                              label: 'Heading',
                                              icon: Icons.title_rounded,
                                              onTap: () {
                                                setDialogState(() {
                                                  canvasBlocks.add({
                                                    'id': UniqueKey().toString(),
                                                    'type': 'Heading',
                                                    'controller': TextEditingController(text: 'Your headline'),
                                                  });
                                                });
                                              },
                                            ),
                                            _buildTemplateBlockChip(
                                              label: 'Text',
                                              icon: Icons.notes_rounded,
                                              onTap: () {
                                                setDialogState(() {
                                                  canvasBlocks.add({
                                                    'id': UniqueKey().toString(),
                                                    'type': 'Text',
                                                    'controller': TextEditingController(text: 'Write your message here.'),
                                                  });
                                                });
                                              },
                                            ),
                                            _buildTemplateBlockChip(
                                              label: 'Button',
                                              icon: Icons.open_in_new_rounded,
                                              onTap: () {
                                                setDialogState(() {
                                                  canvasBlocks.add({
                                                    'id': UniqueKey().toString(),
                                                    'type': 'Button',
                                                    'controller': TextEditingController(text: 'Learn more|https://'),
                                                  });
                                                });
                                              },
                                            ),
                                            _buildTemplateBlockChip(
                                              label: 'Image',
                                              icon: Icons.mail_outline_rounded,
                                              onTap: () {
                                                setDialogState(() {
                                                  canvasBlocks.add({
                                                    'id': UniqueKey().toString(),
                                                    'type': 'Image',
                                                    'controller': TextEditingController(text: 'https://example.com/image.png'),
                                                  });
                                                });
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),

                                      // Right Column: Canvas with dashed border
                                      Expanded(
                                        child: CustomPaint(
                                          painter: _DashedBorderPainter(
                                            color: const Color(0xFFCBD5E1),
                                            radius: 10,
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            constraints: const BoxConstraints(minHeight: 180),
                                            child: canvasBlocks.isEmpty
                                                ? const Padding(
                                                    padding: EdgeInsets.symmetric(vertical: 36),
                                                    child: Center(
                                                      child: Text(
                                                        'Canvas is empty.\nClick blocks on the left to add.',
                                                        textAlign: TextAlign.center,
                                                        style: TextStyle(
                                                          fontSize: 11.5,
                                                          color: Color(0xFF94A3B8),
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                : ReorderableListView.builder(
                                                    shrinkWrap: true,
                                                    physics: const NeverScrollableScrollPhysics(),
                                                    buildDefaultDragHandles: false,
                                                    itemCount: canvasBlocks.length,
                                                    // ignore: deprecated_member_use
                                                    onReorder: (oldIndex, newIndex) {
                                                      setDialogState(() {
                                                        if (newIndex > oldIndex) newIndex -= 1;
                                                        final item = canvasBlocks.removeAt(oldIndex);
                                                        canvasBlocks.insert(newIndex, item);
                                                      });
                                                    },
                                                    itemBuilder: (context, i) {
                                                      final b = canvasBlocks[i];
                                                      final bType = b['type'] as String;
                                                      final bController = b['controller'] as TextEditingController;

                                                      return Container(
                                                        key: ValueKey(b['id'] ?? i),
                                                        margin: const EdgeInsets.only(bottom: 8),
                                                        padding: const EdgeInsets.all(10),
                                                        decoration: BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius: BorderRadius.circular(8),
                                                          border: Border.all(color: const Color(0xFFCBD5E1)),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: Colors.black.withValues(alpha: 0.02),
                                                              blurRadius: 4,
                                                              offset: const Offset(0, 1),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Row(
                                                              children: [
                                                                ReorderableDragStartListener(
                                                                  index: i,
                                                                  child: const MouseRegion(
                                                                    cursor: SystemMouseCursors.grab,
                                                                    child: Icon(
                                                                      Icons.drag_indicator_rounded,
                                                                      size: 16,
                                                                      color: Color(0xFF94A3B8),
                                                                    ),
                                                                  ),
                                                                ),
                                                                const SizedBox(width: 6),
                                                                Text(
                                                                  bType,
                                                                  style: const TextStyle(
                                                                    fontSize: 12.5,
                                                                    fontWeight: FontWeight.bold,
                                                                    color: Color(0xFF1E293B),
                                                                  ),
                                                                ),
                                                                const Spacer(),
                                                                InkWell(
                                                                  onTap: () {
                                                                    setDialogState(() {
                                                                      canvasBlocks.removeAt(i);
                                                                    });
                                                                  },
                                                                  borderRadius: BorderRadius.circular(4),
                                                                  child: const Padding(
                                                                    padding: EdgeInsets.all(2.0),
                                                                    child: Icon(
                                                                      Icons.delete_outline_rounded,
                                                                      size: 16,
                                                                      color: Color(0xFF94A3B8),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            const SizedBox(height: 8),
                                                            Container(
                                                              height: 36,
                                                              decoration: BoxDecoration(
                                                                color: Colors.white,
                                                                borderRadius: BorderRadius.circular(6),
                                                                border: Border.all(color: const Color(0xFFE2E8F0)),
                                                              ),
                                                              padding: const EdgeInsets.symmetric(horizontal: 8),
                                                              alignment: Alignment.centerLeft,
                                                              child: TextField(
                                                                controller: bController,
                                                                style: const TextStyle(
                                                                  fontSize: 12.5,
                                                                  color: Color(0xFF0F172A),
                                                                ),
                                                                decoration: InputDecoration(
                                                                  isDense: true,
                                                                  border: InputBorder.none,
                                                                  contentPadding: EdgeInsets.zero,
                                                                  hintText: bType == 'Heading'
                                                                      ? 'Your headline'
                                                                      : (bType == 'Text'
                                                                          ? 'Write your message here.'
                                                                          : (bType == 'Button'
                                                                              ? 'Learn more|https://'
                                                                              : 'Image URL')),
                                                                  hintStyle: const TextStyle(
                                                                    fontSize: 12,
                                                                    color: Color(0xFF94A3B8),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    },
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),

                    // Footer Buttons
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF334155),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () {
                              final name = nameController.text.trim();
                              if (name.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please enter a template name')),
                                );
                                return;
                              }

                              final cfg = selectedConfig ??
                                  (configOptions.isNotEmpty
                                      ? configOptions.first
                                      : 'Nyxora Office Email · sinhhkslkj@gmail.com');

                              final blocks = canvasBlocks.map((b) {
                                return {
                                  'type': b['type'],
                                  'content': (b['controller'] as TextEditingController).text,
                                };
                              }).toList();

                              final desc = blocks.isNotEmpty
                                  ? (blocks.first['content'] ?? '')
                                  : (existingTemplate != null ? (existingTemplate['description'] ?? '') : '');

                              setState(() {
                                if (editIndex != null && editIndex >= 0 && editIndex < _emailTemplates.length) {
                                  _emailTemplates[editIndex] = {
                                    ..._emailTemplates[editIndex],
                                    'name': name,
                                    'config': cfg,
                                    'description': desc.isNotEmpty ? desc : 'No description',
                                    'blocks': blocks,
                                    'edited': 'Just now',
                                  };
                                } else {
                                  _emailTemplates.add({
                                    'name': name,
                                    'config': cfg,
                                    'description': desc.isNotEmpty ? desc : 'Custom template',
                                    'blocks': blocks,
                                    'added': 'System',
                                    'edited': '-',
                                  });
                                }
                              });

                              setModalState(() {});
                              Navigator.pop(dialogContext);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF005F60),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Save', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          ),
                        ],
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

  Widget _buildTemplateBlockChip({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFCBD5E1)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: const Color(0xFF334155)),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openConfigureEmailModal() {
    final searchSystemsController = TextEditingController();
    String selectedAccountFilter = 'All Account';
    String selectedStatusFilter = 'All Status';

    final accountFilterOptions = [
      'All Account',
      ..._userAccounts,
    ];

    final statusFilterOptions = [
      'All Status',
      'Active',
      'Inactive',
    ];

    showDialog(
      context: context,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;

            final filteredSystems = _configuredEmailSystems.where((item) {
              final query = searchSystemsController.text.trim().toLowerCase();
              final name = (item['name'] ?? '').toString().toLowerCase();
              final host = (item['host'] ?? '').toString().toLowerCase();
              final fromEmail = (item['fromEmail'] ?? '').toString().toLowerCase();
              final username = (item['username'] ?? '').toString().toLowerCase();
              final itemAccount = (item['account'] ?? 'System').toString().toLowerCase();
              final itemStatus = (item['status'] ?? 'Active').toString().toLowerCase();

              if (query.isNotEmpty) {
                final matchQuery = name.contains(query) ||
                    host.contains(query) ||
                    fromEmail.contains(query) ||
                    username.contains(query);
                if (!matchQuery) return false;
              }

              if (selectedAccountFilter != 'All Account') {
                if (!itemAccount.contains(selectedAccountFilter.toLowerCase())) {
                  return false;
                }
              }

              if (selectedStatusFilter != 'All Status') {
                if (itemStatus != selectedStatusFilter.toLowerCase()) {
                  return false;
                }
              }

              return true;
            }).toList();

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: bottomInset > 0 ? 12 : 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 20,
                    bottom: 20 + bottomInset,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Title, Subtitle, Close Button
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Configured email systems',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Manage SMTP providers available to email campaigns.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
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
                            child: const Text(
                              'Close',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF0F172A),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Full-width "+ Add configuration" button
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: () => _openAddEmailConfigurationDialog(setModalState),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text(
                            'Add configuration',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF005F60),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Filters row (Search systems, Account, Status)
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 580;

                          final searchField = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Search systems',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                height: 44,
                                child: TextField(
                                  controller: searchSystemsController,
                                  onChanged: (_) => setModalState(() {}),
                                  style: const TextStyle(fontSize: 12.5),
                                  decoration: InputDecoration(
                                    hintText: 'Name, host, or sender email',
                                    hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );

                          final accountField = _buildFilterDropdownField(
                            label: 'Account',
                            value: selectedAccountFilter,
                            options: accountFilterOptions,
                            onChanged: (val) {
                              if (val != null) setModalState(() => selectedAccountFilter = val);
                            },
                          );

                          final statusField = _buildFilterDropdownField(
                            label: 'Status',
                            value: selectedStatusFilter,
                            options: statusFilterOptions,
                            onChanged: (val) {
                              if (val != null) setModalState(() => selectedStatusFilter = val);
                            },
                          );

                          if (isNarrow) {
                            return Column(
                              children: [
                                searchField,
                                const SizedBox(height: 12),
                                accountField,
                                const SizedBox(height: 12),
                                statusField,
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(flex: 4, child: searchField),
                              const SizedBox(width: 12),
                              Expanded(flex: 3, child: accountField),
                              const SizedBox(width: 12),
                              Expanded(flex: 3, child: statusField),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),

                      // RESET FILTERS link button
                      InkWell(
                        onTap: () {
                          setModalState(() {
                            searchSystemsController.clear();
                            selectedAccountFilter = 'All Account';
                            selectedStatusFilter = 'All Status';
                          });
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4.0),
                          child: Text(
                            'RESET FILTERS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF005F60),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Divider(height: 16, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 8),

                      // Configured email systems list
                      if (_configuredEmailSystems.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36.0),
                          child: Center(
                            child: Text(
                              'No email systems configured yet.',
                              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                            ),
                          ),
                        )
                      else if (filteredSystems.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 30.0),
                          child: Center(
                            child: Column(
                              children: [
                                const Text(
                                  'No configured systems match your filter criteria.',
                                  style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () {
                                    setModalState(() {
                                      searchSystemsController.clear();
                                      selectedAccountFilter = 'All Account';
                                      selectedStatusFilter = 'All Status';
                                    });
                                  },
                                  child: const Text(
                                    'Clear filters',
                                    style: TextStyle(
                                      color: Color(0xFF005F60),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredSystems.length,
                          separatorBuilder: (_, _) => const Divider(height: 20, color: Color(0xFFF1F5F9)),
                          itemBuilder: (context, index) {
                            final item = filteredSystems[index];
                            final hostStr = item['host'] ?? 'smtp.gmail.com';
                            final portStr = item['port'] ?? '587';
                            final emailStr = item['fromEmail'] ?? '';
                            final addedStr = item['added'] ?? 'System';
                            final editedStr = item['edited'] ?? '-';

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['name'] as String,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '$hostStr:$portStr · $emailStr',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'Added: $addedStr · Edited: $editedStr',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                InkWell(
                                  borderRadius: BorderRadius.circular(6),
                                  onTap: () {
                                    setState(() {
                                      _configuredEmailSystems.remove(item);
                                    });
                                    setModalState(() {});
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${item['name']} removed'),
                                        backgroundColor: const Color(0xFF334155),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Icon(
                                          Icons.delete_outline_rounded,
                                          size: 16,
                                          color: Color(0xFFE11D48),
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Remove',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFFE11D48),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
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

  void _openAddEmailConfigurationDialog(StateSetter setModalState) {
    final systemNameController = TextEditingController();
    String? selectedAccount;
    final hostController = TextEditingController(text: 'smtp.gmail.com');
    final portController = TextEditingController(text: '587');
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    final fromEmailController = TextEditingController();
    bool useTls = false;


    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: bottomInset > 0 ? 12 : 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 22,
                    right: 22,
                    top: 22,
                    bottom: 22 + bottomInset,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Add email configuration',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Connect an SMTP system for email campaigns.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 1. System name
                      _buildModalTextField(
                        controller: systemNameController,
                        hintText: 'System name',
                      ),
                      const SizedBox(height: 14),

                      // 2. Accounts (linked to Accounts page, using created accounts like Nyxora, Aniket)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Accounts',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF475569),
                            ),
                          ),
                          InkWell(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Scaffold(
                                    appBar: AppBar(
                                      title: const Text(
                                        'Accounts',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      backgroundColor: Colors.white,
                                      elevation: 0.5,
                                      leading: IconButton(
                                        icon: const Icon(
                                          Icons.arrow_back_rounded,
                                          color: Color(0xFF0F172A),
                                        ),
                                        onPressed: () => Navigator.pop(context),
                                      ),
                                    ),
                                    body: const AccountView(),
                                  ),
                                ),
                              );
                              _fetchUserAccounts();
                              setDialogState(() {});
                            },
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 2.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Accounts page',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF005F60),
                                    ),
                                  ),
                                  SizedBox(width: 3),
                                  Icon(
                                    Icons.open_in_new_rounded,
                                    size: 13,
                                    color: Color(0xFF005F60),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Builder(
                        builder: (context) {
                          final currentAccountOptions = [
                            'Select account',
                            ..._userAccounts,
                            '+ Add account in Accounts page',
                          ];
                          if (selectedAccount != null && !currentAccountOptions.contains(selectedAccount)) {
                            currentAccountOptions.insert(1, selectedAccount!);
                          }

                          return Container(
                            height: 42,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedAccount ?? 'Select account',
                                isExpanded: true,
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                  color: Color(0xFF64748B),
                                ),
                                style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
                                items: currentAccountOptions.map((item) {
                                  final isPlaceholder = item == 'Select account';
                                  final isAddAction = item == '+ Add account in Accounts page';
                                  return DropdownMenuItem<String>(
                                    value: item,
                                    child: isAddAction
                                        ? Row(
                                            children: const [
                                              Icon(
                                                Icons.add_circle_outline,
                                                size: 15,
                                                color: Color(0xFF005F60),
                                              ),
                                              SizedBox(width: 6),
                                              Text(
                                                'Add account in Accounts page',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF005F60),
                                                ),
                                              ),
                                            ],
                                          )
                                        : Text(
                                            item,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: isPlaceholder ? FontWeight.normal : FontWeight.w500,
                                              color: isPlaceholder
                                                  ? const Color(0xFF94A3B8)
                                                  : const Color(0xFF0F172A),
                                            ),
                                          ),
                                  );
                                }).toList(),
                                onChanged: (val) async {
                                  if (val == '+ Add account in Accounts page') {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Scaffold(
                                          appBar: AppBar(
                                            title: const Text(
                                              'Accounts',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF0F172A),
                                              ),
                                            ),
                                            backgroundColor: Colors.white,
                                            elevation: 0.5,
                                            leading: IconButton(
                                              icon: const Icon(
                                                Icons.arrow_back_rounded,
                                                color: Color(0xFF0F172A),
                                              ),
                                              onPressed: () => Navigator.pop(context),
                                            ),
                                          ),
                                          body: const AccountView(),
                                        ),
                                      ),
                                    );
                                    _fetchUserAccounts();
                                    setDialogState(() {});
                                  } else if (val != null) {
                                    setDialogState(() => selectedAccount = val);
                                  }
                                },
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),

                      // 3. smtp.gmail.com
                      _buildModalTextField(
                        controller: hostController,
                        hintText: 'smtp.gmail.com',
                      ),
                      const SizedBox(height: 14),

                      // 4. 587
                      _buildModalTextField(
                        controller: portController,
                        hintText: '587',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 14),

                      // 5. SMTP username
                      _buildModalTextField(
                        controller: usernameController,
                        hintText: 'SMTP username',
                      ),
                      const SizedBox(height: 14),

                      // 6. SMTP password
                      _buildModalTextField(
                        controller: passwordController,
                        hintText: 'SMTP password',
                        obscureText: true,
                      ),
                      const SizedBox(height: 14),

                      // 7. From email
                      _buildModalTextField(
                        controller: fromEmailController,
                        hintText: 'From email',
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 14),

                      // 8. Checkbox: Use secure TLS connection
                      Row(
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: Checkbox(
                              value: useTls,
                              activeColor: const Color(0xFF005F60),
                              side: const BorderSide(color: Color(0xFF94A3B8), width: 1.5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              onChanged: (val) => setDialogState(() => useTls = val ?? false),
                            ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: () => setDialogState(() => useTls = !useTls),
                            child: const Text(
                              'Use secure TLS connection',
                              style: TextStyle(fontSize: 12.5, color: Color(0xFF334155)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 18),

                      // Bottom actions: Cancel & Add system
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF334155),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () async {
                              final name = systemNameController.text.trim();
                              if (name.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Please enter a system name'),
                                    backgroundColor: Colors.orange,
                                  ),
                                );
                                return;
                              }

                              final host = hostController.text.trim().isNotEmpty
                                  ? hostController.text.trim()
                                  : 'smtp.gmail.com';
                              final port = portController.text.trim().isNotEmpty
                                  ? portController.text.trim()
                                  : '587';
                              final account = (selectedAccount != null &&
                                      selectedAccount != 'Select account' &&
                                      selectedAccount != '+ Add account in Accounts page')
                                  ? selectedAccount!
                                  : (_userAccounts.isNotEmpty ? _userAccounts.first : 'Nyxora');
                              final fromEmail = fromEmailController.text.trim().isNotEmpty
                                  ? fromEmailController.text.trim()
                                  : 'noreply@nyxora.com';
                              final username = usernameController.text.trim();
                              final password = passwordController.text.trim();

                              // Call API service
                              await ApiService.createEmailProvider(
                                name: name,
                                providerType: 'SMTP',
                              );

                              if (!context.mounted) return;

                              setState(() {
                                _configuredEmailSystems.add({
                                  'name': name,
                                  'account': account,
                                  'host': host,
                                  'port': port,
                                  'username': username,
                                  'password': password,
                                  'fromEmail': fromEmail,
                                  'status': 'Active',
                                  'useTls': useTls,
                                  'added': 'System',
                                  'edited': '-',
                                });
                              });
                              setModalState(() {});
                              Navigator.pop(dialogContext);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Email system configured successfully!'),
                                  backgroundColor: Color(0xFF005F60),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF005F60),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text(
                              'Add system',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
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

  void _openAudiencesModal() {
    final searchAudiencesController = TextEditingController();
    String selectedConfigFilter = 'All Email configuration';

    showDialog(
      context: context,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;

            final configOptions = <String>{'All Email configuration'};
            for (var sys in _configuredEmailSystems) {
              if (sys['name'] != null) {
                configOptions.add('${sys['name']} · ${sys['fromEmail']}');
              }
            }
            configOptions.add('Nyxora Office Email · sinhhkslkj@gmail.com');

            final filteredAudiences = _emailAudiences.where((aud) {
              final query = searchAudiencesController.text.trim().toLowerCase();
              final name = (aud['name'] ?? '').toString().toLowerCase();
              final desc = (aud['description'] ?? '').toString().toLowerCase();
              final cfg = (aud['config'] ?? '').toString().toLowerCase();

              if (query.isNotEmpty) {
                final matches = name.contains(query) || desc.contains(query);
                if (!matches) return false;
              }

              if (selectedConfigFilter != 'All Email configuration') {
                if (!cfg.contains(selectedConfigFilter.toLowerCase())) {
                  return false;
                }
              }

              return true;
            }).toList();

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: bottomInset > 0 ? 12 : 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 20,
                    bottom: 20 + bottomInset,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Title, Subtitle, Close Button
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Email Audiences',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Manage all saved audience records.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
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
                            child: const Text(
                              'Close',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF0F172A),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Left-aligned "+ Add audience" button
                      ElevatedButton.icon(
                        onPressed: () => _openAddAudienceDialog(setModalState),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text(
                          'Add audience',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF005F60),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Filters row: Search audiences & Email configuration
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 560;

                          final searchField = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Search audiences',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                height: 44,
                                child: TextField(
                                  controller: searchAudiencesController,
                                  onChanged: (_) => setModalState(() {}),
                                  style: const TextStyle(fontSize: 12.5),
                                  decoration: InputDecoration(
                                    hintText: 'Name or description',
                                    hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );

                          final configField = _buildFilterDropdownField(
                            label: 'Email configuration',
                            value: selectedConfigFilter,
                            options: configOptions.toList(),
                            onChanged: (val) {
                              if (val != null) setModalState(() => selectedConfigFilter = val);
                            },
                          );

                          if (isNarrow) {
                            return Column(
                              children: [
                                searchField,
                                const SizedBox(height: 12),
                                configField,
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(child: searchField),
                              const SizedBox(width: 14),
                              Expanded(child: configField),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 12),

                      // Audiences List
                      if (_emailAudiences.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36.0),
                          child: Center(
                            child: Text(
                              'No audiences added yet.',
                              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                            ),
                          ),
                        )
                      else if (filteredAudiences.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 30.0),
                          child: Center(
                            child: Column(
                              children: [
                                const Text(
                                  'No audiences match your filter criteria.',
                                  style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () {
                                    setModalState(() {
                                      searchAudiencesController.clear();
                                      selectedConfigFilter = 'All Email configuration';
                                    });
                                  },
                                  child: const Text(
                                    'Clear filters',
                                    style: TextStyle(
                                      color: Color(0xFF005F60),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredAudiences.length,
                          separatorBuilder: (_, _) => const Divider(height: 20, color: Color(0xFFF1F5F9)),
                          itemBuilder: (context, index) {
                            final aud = filteredAudiences[index];
                            final name = aud['name'] ?? 'Audience';
                            final desc = aud['description'] ?? '';
                            final cfg = aud['config'] ?? 'Nyxora Office Email · sinhhkslkj@gmail.com';
                            final addedStr = aud['added'] ?? 'System';
                            final editedStr = aud['edited'] ?? '-';

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name as String,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      if (desc.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          desc as String,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 4),
                                      Text(
                                        'Email configuration: $cfg',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF005F60),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'Added: $addedStr · Edited: $editedStr',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 19, color: Color(0xFF64748B)),
                                      onPressed: () {
                                        _openAddAudienceDialog(setModalState, aud, index);
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, size: 19, color: Color(0xFF64748B)),
                                      onPressed: () {
                                        setState(() {
                                          _emailAudiences.remove(aud);
                                        });
                                        setModalState(() {});
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('$name deleted'),
                                            backgroundColor: const Color(0xFF334155),
                                            duration: const Duration(seconds: 2),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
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

  void _openTemplatesModal() {
    final searchTemplatesController = TextEditingController();
    String selectedConfigFilter = 'All Email configuration';

    showDialog(
      context: context,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final configFilterOptions = <String>{'All Email configuration'};
            for (var sys in _configuredEmailSystems) {
              final name = sys['name'] ?? '';
              final fromEmail = sys['fromEmail'] ?? '';
              if (name.isNotEmpty && fromEmail.isNotEmpty) {
                configFilterOptions.add('$name · $fromEmail');
              } else if (name.isNotEmpty) {
                configFilterOptions.add(name);
              }
            }
            for (var t in _emailTemplates) {
              final cfg = t['config'];
              if (cfg != null && cfg.toString().isNotEmpty) {
                configFilterOptions.add(cfg.toString());
              }
            }

            final filteredTemplates = _emailTemplates.where((tpl) {
              final q = searchTemplatesController.text.trim().toLowerCase();
              final name = (tpl['name'] ?? '').toString().toLowerCase();
              final desc = (tpl['description'] ?? '').toString().toLowerCase();
              final cfg = (tpl['config'] ?? '').toString().toLowerCase();
              final blocks = tpl['blocks'] is List ? tpl['blocks'] as List : [];
              final blockContent = blocks.map((b) => (b['content'] ?? '').toString().toLowerCase()).join(' ');

              final matchesSearch = q.isEmpty ||
                  name.contains(q) ||
                  desc.contains(q) ||
                  cfg.contains(q) ||
                  blockContent.contains(q);

              final matchesConfig = selectedConfigFilter == 'All Email configuration' ||
                  (tpl['config'] ?? '') == selectedConfigFilter;

              return matchesSearch && matchesConfig;
            }).toList();

            final bottomInset = MediaQuery.of(context).viewInsets.bottom;

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: bottomInset > 0 ? 12 : 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 750),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Email Templates',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Manage all saved template records.',
                                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                ),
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
                            child: const Text(
                              'Close',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF334155),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Left-aligned "+ Add template" button
                      ElevatedButton.icon(
                        onPressed: () => _openAddTemplateDialog(setModalState),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text(
                          'Add template',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF005F60),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Filters row: Search templates & Email configuration
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 560;

                          final searchField = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Search templates',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                height: 44,
                                child: TextField(
                                  controller: searchTemplatesController,
                                  onChanged: (_) => setModalState(() {}),
                                  style: const TextStyle(fontSize: 12.5),
                                  decoration: InputDecoration(
                                    hintText: 'Name, description, or content',
                                    hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );

                          final configField = _buildFilterDropdownField(
                            label: 'Email configuration',
                            value: selectedConfigFilter,
                            options: configFilterOptions.toList(),
                            onChanged: (val) {
                              if (val != null) setModalState(() => selectedConfigFilter = val);
                            },
                          );

                          if (isNarrow) {
                            return Column(
                              children: [
                                searchField,
                                const SizedBox(height: 12),
                                configField,
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(child: searchField),
                              const SizedBox(width: 14),
                              Expanded(child: configField),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 12),

                      // Templates List
                      if (_emailTemplates.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36.0),
                          child: Center(
                            child: Text(
                              'No templates added yet.',
                              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                            ),
                          ),
                        )
                      else if (filteredTemplates.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 30.0),
                          child: Center(
                            child: Column(
                              children: [
                                const Text(
                                  'No templates match your filter criteria.',
                                  style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () {
                                    setModalState(() {
                                      searchTemplatesController.clear();
                                      selectedConfigFilter = 'All Email configuration';
                                    });
                                  },
                                  child: const Text(
                                    'Clear filters',
                                    style: TextStyle(
                                      color: Color(0xFF005F60),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredTemplates.length,
                          separatorBuilder: (_, _) => const Divider(height: 20, color: Color(0xFFF1F5F9)),
                          itemBuilder: (context, index) {
                            final tpl = filteredTemplates[index];
                            final originalIndex = _emailTemplates.indexOf(tpl);
                            final name = tpl['name'] ?? 'Template';
                            final desc = tpl['description'] ?? '';
                            final cfg = tpl['config'] ?? 'Nyxora Office Email · sinhhkslkj@gmail.com';
                            final addedStr = tpl['added'] ?? 'System';
                            final editedStr = tpl['edited'] ?? '-';

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name as String,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      if (desc.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          desc as String,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 4),
                                      Text(
                                        'Email configuration: $cfg',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF005F60),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'Added: $addedStr · Edited: $editedStr',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 19, color: Color(0xFF64748B)),
                                      onPressed: () {
                                        _openAddTemplateDialog(
                                          setModalState,
                                          existingTemplate: tpl,
                                          editIndex: originalIndex >= 0 ? originalIndex : index,
                                        );
                                      },
                                      tooltip: 'Edit template',
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, size: 19, color: Color(0xFF64748B)),
                                      onPressed: () {
                                        setState(() {
                                          if (originalIndex >= 0) {
                                            _emailTemplates.removeAt(originalIndex);
                                          } else {
                                            _emailTemplates.remove(tpl);
                                          }
                                        });
                                        setModalState(() {});
                                      },
                                      tooltip: 'Delete template',
                                    ),
                                  ],
                                ),
                              ],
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

  Widget _buildModalTextField({
    required TextEditingController controller,
    required String hintText,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 12.5),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
        ),
      ),
    );
  }

  // --- MODAL: Filter Email Campaigns Dialog (Matching screenshot) ---
  void _openFilterCampaignsModal() {
    final searchController = TextEditingController(text: _filterSearch);
    String selectedStatus = _filterStatus;
    String selectedProvider = _filterProvider;
    String selectedAudience = _filterAudience;
    String selectedTemplate = _filterTemplate;

    final statusOptions = ['All Status', 'Draft', 'Scheduled', 'Sending', 'Sent', 'Paused'];

    final providerOptions = <String>{'All Provider'};
    for (var s in _configuredEmailSystems) {
      if (s['name'] != null && s['name'].toString().isNotEmpty) {
        providerOptions.add(s['name'].toString());
      }
    }
    providerOptions.addAll(['SMTP Server', 'SendGrid', 'Mailgun', 'Amazon SES']);

    final audienceOptions = <String>{'All Audience'};
    for (var a in _emailAudiences) {
      if (a['name'] != null && a['name'].toString().isNotEmpty) {
        audienceOptions.add(a['name'].toString());
      }
    }
    audienceOptions.addAll(['All Subscribers', 'High Value Leads', 'Newsletter Members', 'Inactive Users']);

    final templateOptions = <String>{'All Template'};
    for (var t in _emailTemplates) {
      if (t['name'] != null && t['name'].toString().isNotEmpty) {
        templateOptions.add(t['name'].toString());
      }
    }
    templateOptions.addAll(['Welcome Email', 'Product Launch', 'Promotional Blast', 'Transactional Notice']);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: bottomInset > 0 ? 12 : 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 24,
                    right: 24,
                    top: 20,
                    bottom: 20 + bottomInset,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row: Title, Subtitle, Close icon
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Filter email campaigns',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Narrow the campaign register by delivery setup.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF94A3B8)),
                            onPressed: () => Navigator.pop(dialogContext),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // 1. Search Field
                      const Text(
                        'Search',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: searchController,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Campaign, subject, sender...',
                          hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 2. Status & Provider Row
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 450;
                          final statusField = _buildFilterDropdownField(
                            label: 'Status',
                            value: selectedStatus,
                            options: statusOptions,
                            onChanged: (val) {
                              if (val != null) setModalState(() => selectedStatus = val);
                            },
                          );
                          final providerField = _buildFilterDropdownField(
                            label: 'Provider',
                            value: selectedProvider,
                            options: providerOptions.toList(),
                            onChanged: (val) {
                              if (val != null) setModalState(() => selectedProvider = val);
                            },
                          );

                          if (isNarrow) {
                            return Column(
                              children: [
                                statusField,
                                const SizedBox(height: 16),
                                providerField,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: statusField),
                              const SizedBox(width: 14),
                              Expanded(child: providerField),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // 3. Audience & Template Row
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 450;
                          final audienceField = _buildFilterDropdownField(
                            label: 'Audience',
                            value: selectedAudience,
                            options: audienceOptions.toList(),
                            onChanged: (val) {
                              if (val != null) setModalState(() => selectedAudience = val);
                            },
                          );
                          final templateField = _buildFilterDropdownField(
                            label: 'Template',
                            value: selectedTemplate,
                            options: templateOptions.toList(),
                            onChanged: (val) {
                              if (val != null) setModalState(() => selectedTemplate = val);
                            },
                          );

                          if (isNarrow) {
                            return Column(
                              children: [
                                audienceField,
                                const SizedBox(height: 16),
                                templateField,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: audienceField),
                              const SizedBox(width: 14),
                              Expanded(child: templateField),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 24),

                      // 4. Footer: Reset filters & Apply filters
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              setModalState(() {
                                searchController.clear();
                                selectedStatus = 'All Status';
                                selectedProvider = 'All Provider';
                                selectedAudience = 'All Audience';
                                selectedTemplate = 'All Template';
                              });
                              setState(() {
                                _filterSearch = '';
                                _filterStatus = 'All Status';
                                _filterProvider = 'All Provider';
                                _filterAudience = 'All Audience';
                                _filterTemplate = 'All Template';
                              });
                              Navigator.pop(dialogContext);
                            },
                            child: const Text(
                              'Reset filters',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF334155),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _filterSearch = searchController.text.trim();
                                _filterStatus = selectedStatus;
                                _filterProvider = selectedProvider;
                                _filterAudience = selectedAudience;
                                _filterTemplate = selectedTemplate;
                              });
                              Navigator.pop(dialogContext);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF005F60),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Apply filters',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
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

  Widget _buildFilterDropdownField({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    final list = options.contains(value) ? options : [value, ...options];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
        ),
        const SizedBox(height: 6),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, size: 18, color: Color(0xFF94A3B8)),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: value,
                    isExpanded: true,
                    icon: const SizedBox.shrink(),
                    style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
                    items: list.map((item) {
                      return DropdownMenuItem<String>(
                        value: item,
                        child: Text(
                          item,
                          style: TextStyle(
                            fontSize: 13,
                            color: item.startsWith('All ') ? const Color(0xFF94A3B8) : const Color(0xFF0F172A),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: onChanged,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const tealColor = Color(0xFF005F60);

    final filteredCampaigns = _campaigns.where((item) {
      final name = (item['name'] ?? '').toString().toLowerCase();
      final subject = (item['subject'] ?? '').toString().toLowerCase();
      final sender = (item['sender'] ?? '').toString().toLowerCase();
      final status = (item['status'] ?? '').toString().toLowerCase();
      final audience = (item['audience'] ?? '').toString().toLowerCase();
      final template = (item['template'] ?? '').toString().toLowerCase();
      final provider = (item['provider'] ?? item['sender'] ?? '').toString().toLowerCase();

      final q = _filterSearch.trim().toLowerCase();
      final matchesSearch = q.isEmpty || name.contains(q) || subject.contains(q) || sender.contains(q);
      final matchesStatus = _filterStatus == 'All Status' || status == _filterStatus.toLowerCase();
      final matchesProvider = _filterProvider == 'All Provider' || provider.contains(_filterProvider.toLowerCase());
      final matchesAudience = _filterAudience == 'All Audience' || audience.contains(_filterAudience.toLowerCase());
      final matchesTemplate = _filterTemplate == 'All Template' || template.contains(_filterTemplate.toLowerCase());

      return matchesSearch && matchesStatus && matchesProvider && matchesAudience && matchesTemplate;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        elevation: 1,
        title: const Text(
          'Email Marketing',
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
                        Icon(Icons.mail_outline_rounded, size: 15, color: Color(0xFF0D9488)),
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
                      'Email Marketing',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Create targeted email campaigns, schedule delivery, and measure every response.',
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
                      label: 'Configure Email',
                      onPressed: _openConfigureEmailModal,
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
                        'Create email campaign',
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
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFunnelCard('Sent', '0', Icons.send_outlined, const Color(0xFF0284C7), const Color(0xFFF0F9FF)),
                  const SizedBox(width: 12),
                  _buildFunnelCard('Delivered', '0', Icons.check_circle_outline_rounded, const Color(0xFF10B981), const Color(0xFFECFDF5)),
                  const SizedBox(width: 12),
                  _buildFunnelCard('Opened', '0', Icons.mark_email_read_outlined, const Color(0xFF8B5CF6), const Color(0xFFF5F3FF)),
                  const SizedBox(width: 12),
                  _buildFunnelCard('Clicked', '0', Icons.ads_click_rounded, const Color(0xFFF59E0B), const Color(0xFFFFFBEB)),
                  const SizedBox(width: 12),
                  _buildFunnelCard('Bounced', '0', Icons.cancel_outlined, const Color(0xFFEF4444), const Color(0xFFFEF2F2)),
                  const SizedBox(width: 12),
                  _buildFunnelCard('Unsubscribed', '0', Icons.person_remove_outlined, const Color(0xFFEA580C), const Color(0xFFFFF7ED)),
                  const SizedBox(width: 12),
                  _buildFunnelCard('Converted', '0', Icons.bar_chart_rounded, const Color(0xFF0D9488), const Color(0xFFF0FDFA)),
                ],
              ),
            ),
            const SizedBox(height: 24),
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
                                'Email campaigns',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Select a campaign to inspect delivery and engagement results.',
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
                            Text(
                              _activeFilterCount == 0
                                  ? 'No filters applied'
                                  : '$_activeFilterCount filter${_activeFilterCount > 1 ? 's' : ''} applied',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: _activeFilterCount == 0 ? const Color(0xFF94A3B8) : const Color(0xFF005F60),
                                fontWeight: _activeFilterCount == 0 ? FontWeight.normal : FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: _openFilterCampaignsModal,
                              icon: const Icon(Icons.tune_rounded, size: 14),
                              label: const Text('Filters', style: TextStyle(fontSize: 12)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _activeFilterCount > 0 ? const Color(0xFF005F60) : const Color(0xFF334155),
                                backgroundColor: _activeFilterCount > 0 ? const Color(0xFFE6F4F1) : Colors.white,
                                side: BorderSide(color: _activeFilterCount > 0 ? const Color(0xFF005F60) : const Color(0xFFCBD5E1)),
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
                                Icons.mail_outline_rounded,
                                size: 28,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No email campaigns yet',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF334155),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Create your first campaign to track deliveries and open rates.',
                              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                    )
                        : filteredCampaigns.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 36.0),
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
                                          Icons.filter_alt_off_outlined,
                                          size: 28,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      const Text(
                                        'No campaigns match your filters',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF334155),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Try adjusting your search query or filter criteria.',
                                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                      ),
                                      const SizedBox(height: 12),
                                      TextButton(
                                        onPressed: () {
                                          setState(() {
                                            _filterSearch = '';
                                            _filterStatus = 'All Status';
                                            _filterProvider = 'All Provider';
                                            _filterAudience = 'All Audience';
                                            _filterTemplate = 'All Template';
                                          });
                                        },
                                        child: const Text('Clear all filters', style: TextStyle(color: Color(0xFF005F60), fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: filteredCampaigns.length,
                                separatorBuilder: (_, _) => const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  return _buildEmailCampaignCard(filteredCampaigns[index]);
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

  Widget _buildEmailCampaignCard(Map<String, dynamic> item) {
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
              _buildCardDetail(Icons.people_outline_rounded, 'Audience', item['audience'] ?? 'All'),
              _buildCardDetail(Icons.send_outlined, 'Sender', item['sender'] ?? 'Default'),
              _buildCardDetail(Icons.calendar_today_outlined, 'Schedule', item['schedule'] ?? 'Immediate'),
              _buildCardDetail(Icons.mark_email_read_outlined, 'Opened', '${item['opened'] ?? 0}%'),
              _buildCardDetail(Icons.ads_click_rounded, 'Clicked', '${item['clicked'] ?? 0}%'),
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

  Widget _buildFunnelCard(String title, String count, IconData icon, Color iconColor, Color iconBg) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(6)),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
          const SizedBox(height: 4),
          Text(count, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  static const double strokeWidth = 1.2;
  static const double dash = 5.0;
  static const double gap = 4.0;

  _DashedBorderPainter({
    this.color = const Color(0xFFCBD5E1),
    this.radius = 10.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(strokeWidth / 2, strokeWidth / 2, size.width - strokeWidth, size.height - strokeWidth),
      Radius.circular(radius),
    );

    final Path path = Path()..addRRect(rrect);
    final Path dashPath = Path();

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double len = (distance + dash < metric.length) ? dash : metric.length - distance;
        dashPath.addPath(metric.extractPath(distance, distance + len), Offset.zero);
        distance += dash + gap;
      }
    }
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}