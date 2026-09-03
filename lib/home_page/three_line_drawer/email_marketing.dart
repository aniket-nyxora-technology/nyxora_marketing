import 'package:flutter/material.dart';

class EmailMarketingView extends StatefulWidget {
  const EmailMarketingView({super.key});

  @override
  State<EmailMarketingView> createState() => _EmailMarketingViewState();
}

class _EmailMarketingViewState extends State<EmailMarketingView> {
  final bool _showUnauthorizedBanner = true;

  // Dynamic email campaigns list
  final List<Map<String, dynamic>> _campaigns = [];

  // Dynamic configured email systems list
  final List<Map<String, dynamic>> _configuredEmailSystems = [];

  // Dynamic email audiences list
  final List<Map<String, dynamic>> _emailAudiences = [];

  // Dynamic email templates list
  final List<Map<String, dynamic>> _emailTemplates = [];

  // --- MODAL: Create Email Campaign Dialog ---
  void _openCreateCampaignDialog() {
    final nameController = TextEditingController();
    final subjectController = TextEditingController();
    final senderController = TextEditingController();
    final scheduleController = TextEditingController();

    String? selectedProvider;
    String? selectedAudience;
    String? selectedTemplate;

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
            // Function to pick date and time interactively
            Future<void> _pickScheduleDateTime() async {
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
                                _buildScheduleField(scheduleController, _pickScheduleDateTime),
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
                                  _buildScheduleField(scheduleController, _pickScheduleDateTime),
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
                            onPressed: () {
                              if (nameController.text.trim().isNotEmpty) {
                                setState(() {
                                  _campaigns.add({
                                    'name': nameController.text.trim(),
                                    'status': 'Draft',
                                    'audience': selectedAudience ?? 'All',
                                    'sender': senderController.text.trim().isNotEmpty ? senderController.text.trim() : 'Default',
                                    'schedule': scheduleController.text.trim().isNotEmpty ? scheduleController.text.trim() : 'Immediate',
                                    'opened': 0,
                                    'clicked': 0,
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
                            child: const Text('Save campaign', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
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

  // --- MODAL: Add Audience Dialog ---
  void _openAddAudienceDialog(StateSetter setModalState) {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    String? selectedConfig;

    final configOptions = _configuredEmailSystems.isNotEmpty
        ? _configuredEmailSystems.map((sys) => sys['name'].toString()).toList()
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('EMAIL MARKETING', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, letterSpacing: 0.8, color: Color(0xFF0D9488))),
                              SizedBox(height: 2),
                              Text('Add Audience', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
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
                            value: selectedConfig,
                            isExpanded: true,
                            hint: const Text('No email configurations available', style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8))),
                            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                            onChanged: configOptions.isEmpty ? null : (val) => setDialogState(() => selectedConfig = val),
                            items: configOptions.map((cfg) => DropdownMenuItem(value: cfg, child: Text(cfg, style: const TextStyle(fontSize: 12.5)))).toList(),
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
                                setState(() {
                                  _emailAudiences.add({
                                    'name': nameController.text.trim(),
                                    'config': selectedConfig ?? 'Default Configuration',
                                    'description': descriptionController.text.trim(),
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

  // --- MODAL: Add Template Dialog ---
  void _openAddTemplateDialog(StateSetter setModalState) {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    String? selectedConfig;

    final configOptions = _configuredEmailSystems.isNotEmpty
        ? _configuredEmailSystems.map((sys) => sys['name'].toString()).toList()
        : <String>[];

    final List<Map<String, dynamic>> canvasBlocks = [
      {'type': 'Heading', 'content': 'Your headline'},
      {'type': 'Text', 'content': 'Write your message here.'},
      {'type': 'Button', 'content': 'Learn more|https://'},
    ];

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
                constraints: const BoxConstraints(maxWidth: 550, maxHeight: 750),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('EMAIL MARKETING', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, letterSpacing: 0.8, color: Color(0xFF0D9488))),
                              SizedBox(height: 2),
                              Text('Add Template', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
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
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(22.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Name', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                            const SizedBox(height: 6),
                            _buildModalTextField(controller: nameController, hintText: 'template name'),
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
                                  value: selectedConfig,
                                  isExpanded: true,
                                  hint: const Text('No email configurations available', style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8))),
                                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                                  onChanged: configOptions.isEmpty ? null : (val) => setDialogState(() => selectedConfig = val),
                                  items: configOptions.map((cfg) => DropdownMenuItem(value: cfg, child: Text(cfg, style: const TextStyle(fontSize: 12.5)))).toList(),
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
                                hintText: 'Describe this template',
                                hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
                                contentPadding: const EdgeInsets.all(12),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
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
                            child: const Text('Cancel', style: TextStyle(fontSize: 13, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () {
                              if (nameController.text.trim().isNotEmpty) {
                                setState(() {
                                  _emailTemplates.add({
                                    'name': nameController.text.trim(),
                                    'config': selectedConfig ?? 'Default Configuration',
                                    'description': descriptionController.text.trim(),
                                    'blocksCount': canvasBlocks.length,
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

  // --- MODAL: Configured Email Systems ---
  void _openConfigureEmailModal() {
    final searchController = TextEditingController();
    String accountFilter = '';
    String statusFilter = '';

    showDialog(
      context: context,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredSystems = _configuredEmailSystems.where((system) {
              final query = searchController.text.toLowerCase();
              final matchesSearch = system['name'].toString().toLowerCase().contains(query) ||
                  system['host'].toString().toLowerCase().contains(query) ||
                  system['fromEmail'].toString().toLowerCase().contains(query);
              final matchesAccount = accountFilter.isEmpty ||
                  system['account'].toString().toLowerCase().contains(accountFilter.toLowerCase());
              final matchesStatus = statusFilter.isEmpty ||
                  system['status'].toString().toLowerCase().contains(statusFilter.toLowerCase());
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
                                Text('Configured email systems', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                SizedBox(height: 3),
                                Text('Manage SMTP providers available to email campaigns.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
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
                          onPressed: () => _openAddEmailConfigurationDialog(setModalState),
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
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 14),
                      if (filteredSystems.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36.0),
                          child: Center(
                            child: Text('No email systems configured yet.', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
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
                                        Text('${item['host']}:${item['port']} • ${item['fromEmail']}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFDC2626)),
                                    onPressed: () {
                                      setState(() {
                                        _configuredEmailSystems.removeAt(index);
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

  // --- MODAL: Add Email Configuration Dialog ---
  void _openAddEmailConfigurationDialog(StateSetter setModalState) {
    final systemNameController = TextEditingController();
    final hostController = TextEditingController(text: 'smtp.gmail.com');
    final portController = TextEditingController(text: '587');
    final fromEmailController = TextEditingController();
    bool useTls = true;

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
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Add email configuration', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      const SizedBox(height: 4),
                      const Text('Connect an SMTP system for email campaigns.', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
                      const SizedBox(height: 18),
                      _buildModalTextField(controller: systemNameController, hintText: 'System name'),
                      const SizedBox(height: 12),
                      _buildModalTextField(controller: hostController, hintText: 'smtp.gmail.com'),
                      const SizedBox(height: 12),
                      _buildModalTextField(controller: portController, hintText: '587', keyboardType: TextInputType.number),
                      const SizedBox(height: 12),
                      _buildModalTextField(controller: fromEmailController, hintText: 'From email', keyboardType: TextInputType.emailAddress),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Checkbox(
                            value: useTls,
                            activeColor: const Color(0xFF005F60),
                            onChanged: (val) => setDialogState(() => useTls = val ?? false),
                          ),
                          const Text('Use secure TLS connection', style: TextStyle(fontSize: 12.5, color: Color(0xFF334155))),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('Cancel', style: TextStyle(color: Color(0xFF334155))),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () {
                              if (systemNameController.text.trim().isNotEmpty) {
                                setState(() {
                                  _configuredEmailSystems.add({
                                    'name': systemNameController.text.trim(),
                                    'host': hostController.text.trim(),
                                    'port': portController.text.trim(),
                                    'fromEmail': fromEmailController.text.trim(),
                                    'status': 'Active',
                                  });
                                });
                                setModalState(() {});
                              }
                              Navigator.pop(dialogContext);
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF005F60), foregroundColor: Colors.white),
                            child: const Text('Add system'),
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

  // --- MODAL: Email Audiences List ---
  void _openAudiencesModal() {
    final searchController = TextEditingController();
    String configFilter = '';

    showDialog(
      context: context,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredAudiences = _emailAudiences.where((aud) {
              final query = searchController.text.toLowerCase();
              final matchesSearch = aud['name'].toString().toLowerCase().contains(query) ||
                  aud['description'].toString().toLowerCase().contains(query);
              final matchesConfig = configFilter.isEmpty ||
                  aud['config'].toString().toLowerCase().contains(configFilter.toLowerCase());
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
                                Text('Email Audiences', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                SizedBox(height: 3),
                                Text('Manage all saved audience records.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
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
                          label: const Text('Add audience', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF005F60),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 14),
                      if (filteredAudiences.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36.0),
                          child: Center(
                            child: Text('No audiences added yet.', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredAudiences.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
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
                                        Text('${aud['description']} • Config: ${aud['config']}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFDC2626)),
                                    onPressed: () {
                                      setState(() {
                                        _emailAudiences.removeAt(index);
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

  // --- MODAL: Email Templates List ---
  void _openTemplatesModal() {
    final searchController = TextEditingController();
    String configFilter = '';

    showDialog(
      context: context,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredTemplates = _emailTemplates.where((tpl) {
              final query = searchController.text.toLowerCase();
              final matchesSearch = tpl['name'].toString().toLowerCase().contains(query) ||
                  tpl['description'].toString().toLowerCase().contains(query);
              final matchesConfig = configFilter.isEmpty ||
                  tpl['config'].toString().toLowerCase().contains(configFilter.toLowerCase());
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
                                Text('Email Templates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                SizedBox(height: 3),
                                Text('Manage all saved template records.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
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
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 14),
                      if (filteredTemplates.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 36.0),
                          child: Center(
                            child: Text('No templates added yet.', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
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
                                        Text('${tpl['description']} • ${tpl['blocksCount']} blocks • Config: ${tpl['config']}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFDC2626)),
                                    onPressed: () {
                                      setState(() {
                                        _emailTemplates.removeAt(index);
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

  @override
  Widget build(BuildContext context) {
    const tealColor = Color(0xFF005F60);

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
                        : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _campaigns.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return _buildEmailCampaignCard(_campaigns[index]);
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