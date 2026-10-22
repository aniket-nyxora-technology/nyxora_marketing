import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/nyxora_marketing_api_service.dart';

class CaptureFormBuilderView extends StatefulWidget {
  const CaptureFormBuilderView({super.key});

  @override
  State<CaptureFormBuilderView> createState() => _CaptureFormBuilderViewState();
}

class _CaptureFormBuilderViewState extends State<CaptureFormBuilderView> {
  final NyxoraMarketingApiService _api = NyxoraMarketingApiService();
  bool _isBuildingForm = false;
  bool _isEditingForm = false;
  int? _editingFormIndex;

  // Form Builder state
  final TextEditingController _formTitleController = TextEditingController(text: 'Website Lead Form');
  final TextEditingController _customFieldController = TextEditingController();

  final List<Map<String, dynamic>> _formFields = [
    {'name': 'Name', 'required': true},
    {'name': 'Phone', 'required': true},
    {'name': 'WhatsApp', 'required': false},
    {'name': 'Email', 'required': true},
    {'name': 'Company', 'required': false},
    {'name': 'City', 'required': false},
    {'name': 'Product', 'required': false},
    {'name': 'Budget', 'required': false},
    {'name': 'Message', 'required': false},
  ];

  final List<String> _availablePresetFields = ['Name', 'Phone', 'WhatsApp', 'Email', 'Company', 'City', 'Product', 'Budget', 'Message'];

  // Saved forms list
  String _selectedStatus = 'All statuses';
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _savedForms = [
    {
      'title': 'Website Lead Form',
      'fields': 9,
      'status': 'ACTIVE',
      'url': 'Open /forms/website-lead-form-1787638500908',
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchForms();
  }

  void _fetchForms() async {
    try {
      final forms = await _api.getLeadForms();
      if (forms.isNotEmpty && mounted) {
        setState(() {
          _savedForms = forms.map((f) => {
            'id': f.id,
            'title': f.name,
            'fields': f.fields.length,
            'status': f.status,
            'url': 'Open /forms/${f.slug}',
          }).toList();
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchController.dispose();
    _formTitleController.dispose();
    _customFieldController.dispose();
    super.dispose();
  }

  void _openAddForm() {
    setState(() {
      _isEditingForm = false;
      _editingFormIndex = null;
      _formTitleController.text = 'New Lead Capture Form';
      _formFields.clear();
      _formFields.addAll([
        {'name': 'Name', 'required': true},
        {'name': 'Email', 'required': true},
        {'name': 'Phone', 'required': false},
      ]);
      _isBuildingForm = true;
    });
  }

  void _openEditForm(int index) {
    final form = _savedForms[index];
    setState(() {
      _isEditingForm = true;
      _editingFormIndex = index;
      _formTitleController.text = form['title'];
      _isBuildingForm = true;
    });
  }

  // --- POPUP: Add Field Dialog (Triggered by Round Plus Button) ---
  void _openAddFieldPopup() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text(
                'Add Form Field',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select a preset field or create a custom one.',
                        style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _availablePresetFields.map((preset) {
                          final exists = _formFields.any((f) => f['name'] == preset);
                          return ActionChip(
                            label: Text(preset, style: TextStyle(fontSize: 12, color: exists ? const Color(0xFF94A3B8) : const Color(0xFF334155))),
                            backgroundColor: exists ? const Color(0xFFF1F5F9) : Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0xFFCBD5E1))),
                            onPressed: exists
                                ? null
                                : () {
                              setState(() {
                                _formFields.add({'name': preset, 'required': false});
                              });
                              Navigator.pop(dialogContext);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      const Text('Custom field', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 38,
                              child: TextField(
                                controller: _customFieldController,
                                style: const TextStyle(fontSize: 12.5),
                                decoration: InputDecoration(
                                  hintText: 'Field name',
                                  hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60))),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            onPressed: () {
                              final custom = _customFieldController.text.trim();
                              if (custom.isNotEmpty) {
                                setState(() {
                                  _formFields.add({'name': custom, 'required': false});
                                  _customFieldController.clear();
                                });
                                Navigator.pop(dialogContext);
                              }
                            },
                            icon: const Icon(Icons.add, size: 18),
                            style: IconButton.styleFrom(backgroundColor: const Color(0xFF005F60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Close', style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- POPUP: Delete Confirmation Warning ---
  void _confirmDeleteForm(int index) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text(
            'www.nyxoratechnology.com says',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          content: const Text(
            'Remove this form from the workspace?',
            style: TextStyle(fontSize: 13, color: Color(0xFF334155)),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _savedForms.removeAt(index);
                });
                Navigator.pop(dialogContext);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF38BDF8),
                foregroundColor: const Color(0xFF0F172A),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pop(dialogContext),
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFF0369A1),
                foregroundColor: Colors.white,
                side: BorderSide.none,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const tealColor = Color(0xFF005F60);
    const darkNavy = Color(0xFF0F3966);

    // If user clicked Add Form or Edit Form, render the Form Builder View with Floating Action Button
    if (_isBuildingForm) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: darkNavy,
          elevation: 1,
          title: const Text(
            'Capture Form Builder',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
            onPressed: () => setState(() => _isBuildingForm = false),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _openAddFieldPopup,
          backgroundColor: tealColor,
          elevation: 4,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, color: Colors.white, size: 28),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Action Bar wrapped in Wrap to prevent overflow
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditingForm ? 'Edit form' : 'Build a form',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Drag fields to set the order visitors will see.',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () => setState(() => _isBuildingForm = false),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Cancel', style: TextStyle(fontSize: 13, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final title = _formTitleController.text.trim().isNotEmpty
                              ? _formTitleController.text.trim()
                              : 'Untitled Form';
                          final slug = title.toLowerCase().replaceAll(RegExp(r'\s+'), '-');

                          final fieldsPayload = _formFields.map((f) {
                            final fieldName = (f['name'] ?? 'field').toString();
                            final fieldId = fieldName.toLowerCase().replaceAll(RegExp(r'\s+'), '-');
                            return {
                              'id': fieldId,
                              'label': fieldName,
                              'type': 'text',
                              'required': f['required'] == true,
                            };
                          }).toList();

                          try {
                            if (_isEditingForm && _editingFormIndex != null && _savedForms[_editingFormIndex!]['id'] != null) {
                              await _api.updateLeadForm({
                                'id': _savedForms[_editingFormIndex!]['id'],
                                'name': title,
                                'fields': fieldsPayload,
                                'status': 'ACTIVE',
                              });
                            } else {
                              await _api.createLeadForm({
                                'name': title,
                                'fields': fieldsPayload,
                              });
                            }
                            _fetchForms();
                          } catch (_) {}

                          setState(() {
                            if (_isEditingForm && _editingFormIndex != null) {
                              _savedForms[_editingFormIndex!] = {
                                ..._savedForms[_editingFormIndex!],
                                'title': title,
                                'fields': _formFields.length,
                              };
                            } else {
                              _savedForms.add({
                                'title': title,
                                'fields': _formFields.length,
                                'status': 'ACTIVE',
                                'url': 'Open /forms/$slug-${DateTime.now().millisecondsSinceEpoch}',
                              });
                            }
                            _isBuildingForm = false;
                          });
                        },
                        icon: const Icon(Icons.save_alt_rounded, size: 16),
                        label: const Text('Save form', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: tealColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Form Title & Fields List
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: TextField(
                  controller: _formTitleController,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
                ),
              ),
              const SizedBox(height: 12),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _formFields.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final field = _formFields[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.drag_indicator_rounded, size: 18, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            field['name'] + (field['required'] == true ? ' *' : ''),
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: field['required'] as bool,
                              activeColor: tealColor,
                              onChanged: (val) {
                                setState(() {
                                  field['required'] = val ?? false;
                                });
                              },
                            ),
                            const Text('Required', style: TextStyle(fontSize: 12, color: Color(0xFF334155))),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, size: 17, color: Color(0xFF94A3B8)),
                              onPressed: () {
                                setState(() {
                                  _formFields.removeAt(index);
                                });
                              },
                              splashRadius: 16,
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
      );
    }

    // Default Saved Forms List View
    final filteredForms = _savedForms.where((form) {
      final query = _searchController.text.toLowerCase();
      final matchesSearch = form['title'].toString().toLowerCase().contains(query) ||
          form['url'].toString().toLowerCase().contains(query);
      final matchesStatus = _selectedStatus == 'All statuses' ||
          form['status'].toString().toUpperCase() == _selectedStatus.toUpperCase();
      return matchesSearch && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: darkNavy,
        elevation: 1,
        title: const Text(
          'Capture Form Builder',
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
            // 1. Back link to Lead Capture
            InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.arrow_back_rounded, size: 15, color: Color(0xFF005F60)),
                    SizedBox(width: 6),
                    Text(
                      'Lead Capture',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF005F60),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 2. Header & Subtitle
            Row(
              children: const [
                Icon(Icons.podcasts_outlined, size: 15, color: Color(0xFF0D9488)),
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
              'Lead Capture Form Builder',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Create forms, add custom fields, and drag fields into the order visitors should see.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 24),

            // 3. Saved Forms Card Container
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Card Header: Title & Controls
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isSmallScreen = constraints.maxWidth < 750;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Saved forms',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Open a public URL or create a new lead capture form.',
                                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                    ),
                                  ],
                                ),
                                if (!isSmallScreen)
                                  Row(
                                    children: [
                                      _buildSearchField(width: 220),
                                      const SizedBox(width: 10),
                                      _buildStatusDropdown(),
                                      const SizedBox(width: 10),
                                      _buildAddButton(tealColor),
                                    ],
                                  ),
                              ],
                            ),
                            if (isSmallScreen) ...[
                              const SizedBox(height: 14),
                              _buildSearchField(),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(child: _buildStatusDropdown()),
                                  const SizedBox(width: 10),
                                  _buildAddButton(tealColor),
                                ],
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),

                  // Forms List View
                  if (filteredForms.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48.0),
                      child: Center(
                        child: Text(
                          'No saved forms found.',
                          style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredForms.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final form = filteredForms[index];
                          final originalIndex = _savedForms.indexWhere((f) => f['title'] == form['title']);

                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final isWrap = constraints.maxWidth < 600;
                                if (isWrap) {
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        form['title'] as String,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${form['fields']} fields · ${form['status']}',
                                        style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: InkWell(
                                              onTap: () {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    content: Text('Opening URL: ${form['url']}'),
                                                    behavior: SnackBarBehavior.floating,
                                                    duration: const Duration(seconds: 2),
                                                  ),
                                                );
                                              },
                                              child: Text(
                                                form['url'] as String,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: Color(0xFF005F60),
                                                  decoration: TextDecoration.underline,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.edit_outlined, size: 17, color: Color(0xFF94A3B8)),
                                                onPressed: () => _openEditForm(originalIndex),
                                                padding: EdgeInsets.zero,
                                                constraints: const BoxConstraints(),
                                                splashRadius: 16,
                                              ),
                                              const SizedBox(width: 8),
                                              IconButton(
                                                icon: const Icon(Icons.delete_outline_rounded, size: 17, color: Color(0xFF94A3B8)),
                                                onPressed: () => _confirmDeleteForm(originalIndex),
                                                padding: EdgeInsets.zero,
                                                constraints: const BoxConstraints(),
                                                splashRadius: 16,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  );
                                }
                                return Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          form['title'] as String,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${form['fields']} fields · ${form['status']}',
                                          style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        InkWell(
                                          onTap: () {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text('Opening URL: ${form['url']}'),
                                                behavior: SnackBarBehavior.floating,
                                                duration: const Duration(seconds: 2),
                                              ),
                                            );
                                          },
                                          child: Text(
                                            form['url'] as String,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0xFF005F60),
                                              decoration: TextDecoration.underline,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined, size: 17, color: Color(0xFF94A3B8)),
                                          onPressed: () => _openEditForm(originalIndex),
                                          padding: const EdgeInsets.symmetric(horizontal: 4),
                                          constraints: const BoxConstraints(),
                                          splashRadius: 16,
                                        ),
                                        const SizedBox(width: 6),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline_rounded, size: 17, color: Color(0xFF94A3B8)),
                                          onPressed: () => _confirmDeleteForm(originalIndex),
                                          padding: const EdgeInsets.symmetric(horizontal: 4),
                                          constraints: const BoxConstraints(),
                                          splashRadius: 16,
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              },
                            ),
                          );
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

  Widget _buildSearchField({double? width}) {
    return SizedBox(
      width: width,
      height: 38,
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(fontSize: 12.5),
        decoration: InputDecoration(
          hintText: 'Search forms',
          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
          prefixIcon: const Icon(Icons.search_rounded, size: 16, color: Color(0xFF94A3B8)),
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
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
            borderSide: const BorderSide(color: Color(0xFF005F60)),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusDropdown() {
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
          value: _selectedStatus,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF64748B)),
          style: const TextStyle(fontSize: 12, color: Color(0xFF334155), fontWeight: FontWeight.w500),
          onChanged: (newValue) {
            if (newValue != null) setState(() => _selectedStatus = newValue);
          },
          items: const [
            DropdownMenuItem(value: 'All statuses', child: Text('All statuses')),
            DropdownMenuItem(value: 'ACTIVE', child: Text('ACTIVE')),
            DropdownMenuItem(value: 'INACTIVE', child: Text('INACTIVE')),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton(Color color) {
    return ElevatedButton.icon(
      onPressed: _openAddForm,
      icon: const Icon(Icons.add, size: 16),
      label: const Text(
        'Add Form',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}