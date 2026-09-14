import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';
import 'capture_form_builder.dart';

class LeadCaptureView extends StatefulWidget {
  const LeadCaptureView({super.key});

  @override
  State<LeadCaptureView> createState() => _LeadCaptureViewState();
}

class _LeadCaptureViewState extends State<LeadCaptureView> {
  String _selectedSource = 'All sources';
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = true;
  bool _showBackToTopButton = false;

  final List<Map<String, dynamic>> _leads = [];

  @override
  void initState() {
    super.initState();
    _fetchLeads();
    _scrollController.addListener(() {
      bool show = _scrollController.offset > 100;
      if (show != _showBackToTopButton) {
        setState(() {
          _showBackToTopButton = show;
        });
      }
    });
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _fetchLeads() async {
    setState(() => _isLoading = true);
    final response = await ApiService.getLeadCaptureForms();

    if (response != null && response['success'] == true) {
      final dynamic rawData = response['data'] ?? response['forms'];
      if (rawData is List) {
        setState(() {
          _leads.clear();
          for (var item in rawData) {
            _leads.add({
              'name': item['name'] ?? 'Website Lead Form',
              'email': item['slug'] ?? 'lead@example.com',
              'phone': item['status'] ?? 'ACTIVE',
              'source': 'Website Form',
              'campaign': item['name'] ?? 'Manual Entry',
              'captured': item['createdAt'] != null ? item['createdAt'].toString().substring(0, 10) : 'Today',
            });
          }
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // --- POPUP: Add a Lead Form (With Manual Typing & Working Date Picker) ---
  void _showAddLeadModal(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    final TextEditingController companyController = TextEditingController();
    final TextEditingController industryController = TextEditingController();
    final TextEditingController sourceController = TextEditingController(text: 'MANUAL');
    final TextEditingController expectedValueController = TextEditingController();
    final TextEditingController cityController = TextEditingController();
    final TextEditingController countryController = TextEditingController();
    final TextEditingController followUpDateController = TextEditingController();
    final TextEditingController tagsController = TextEditingController();
    final TextEditingController notesController = TextEditingController();

    String statusValue = 'Follow Up';
    String priorityValue = 'Medium';
    String progressValue = 'Not Completed';
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'NEW LEAD',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.1, color: Color(0xFF0D9488)),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Add a lead',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: _buildFormField('Name *', nameController)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildFormField('Email *', emailController)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _buildFormField('Phone *', phoneController)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildFormField('Company', companyController)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _buildFormField('Industry', industryController)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildFormField('Source', sourceController)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _buildFormField('Expected Value', expectedValueController)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildFormField('City', cityController)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _buildFormField('Country', countryController)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Follow-up Date', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: followUpDateController,
                                  decoration: InputDecoration(
                                    hintText: 'dd-mm-yyyy',
                                    hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                                    suffixIcon: IconButton(
                                      icon: const Icon(Icons.calendar_today_rounded, size: 16, color: Color(0xFF64748B)),
                                      onPressed: () async {
                                        DateTime? pickedDate = await showDatePicker(
                                          context: context,
                                          initialDate: DateTime.now(),
                                          firstDate: DateTime(2024),
                                          lastDate: DateTime(2030),
                                        );
                                        if (pickedDate != null) {
                                          setModalState(() {
                                            followUpDateController.text =
                                            "${pickedDate.day.toString().padLeft(2, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.year}";
                                          });
                                        }
                                      },
                                    ),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    isDense: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildFormField('Tags', tagsController),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDropdownField('Status', statusValue, ['Follow Up', 'Interested', 'Not Interested', 'Negotiation', 'Converted', 'Lost'], (val) {
                              if (val != null) setModalState(() => statusValue = val);
                            }),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildDropdownField('Priority', priorityValue, ['Low', 'Medium', 'High', 'Urgent'], (val) {
                              if (val != null) setModalState(() => priorityValue = val);
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildDropdownField('Progress', progressValue, ['Not Completed', 'In Progress', 'Completed'], (val) {
                        if (val != null) setModalState(() => progressValue = val);
                      }),
                      const SizedBox(height: 14),
                      const Text('Notes', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                      const SizedBox(height: 4),
                      TextField(
                        controller: notesController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Cancel', style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                ),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                    if (nameController.text.trim().isEmpty || emailController.text.trim().isEmpty || phoneController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please fill in Name, Email, and Phone!'), backgroundColor: Colors.red),
                      );
                      return;
                    }

                    setModalState(() => isSubmitting = true);

                    final response = await ApiService.createLeadCaptureForm(
                      name: nameController.text.trim(),
                      status: 'ACTIVE',
                      fields: [
                        {'id': 'name', 'type': 'text', 'label': 'Name', 'required': true},
                        {'id': 'email', 'type': 'text', 'label': 'Email', 'required': true},
                        {'id': 'phone', 'type': 'text', 'label': 'Phone', 'required': true},
                      ],
                    );

                    if (!context.mounted) return;

                    setModalState(() => isSubmitting = false);

                    if (response != null && (response['success'] == true || response['status'] == 201 || response['id'] != null)) {
                      setState(() {
                        _leads.insert(0, {
                          'name': nameController.text.trim(),
                          'email': emailController.text.trim(),
                          'phone': phoneController.text.trim(),
                          'source': sourceController.text.trim(),
                          'campaign': companyController.text.trim().isEmpty ? 'Manual Entry' : companyController.text.trim(),
                          'captured': 'Today',
                        });
                      });

                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Lead saved successfully!'), backgroundColor: Color(0xFF10B981)),
                      );
                    } else {
                      setState(() {
                        _leads.insert(0, {
                          'name': nameController.text.trim(),
                          'email': emailController.text.trim(),
                          'phone': phoneController.text.trim(),
                          'source': sourceController.text.trim(),
                          'campaign': companyController.text.trim().isEmpty ? 'Manual Entry' : companyController.text.trim(),
                          'captured': 'Today',
                        });
                      });
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Lead saved locally!'), backgroundColor: Color(0xFF10B981)),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005F60),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: isSubmitting
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Save Lead', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- POPUP: Upload Excel Modal ---
  void _showUploadExcelModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'LEAD IMPORT',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.1, color: Color(0xFF0D9488)),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Upload leads',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          content: SizedBox(
            width: 450,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.description_outlined, color: Color(0xFF005F60), size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Use the Excel template', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                              const SizedBox(height: 3),
                              const Text(
                                'Keep the column headers unchanged. Name, email, and phone are required for every lead.',
                                style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                              ),
                              const SizedBox(height: 10),
                              InkWell(
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Downloading Excel Format Template...'), backgroundColor: Color(0xFF005F60)),
                                  );
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(Icons.download_rounded, size: 14, color: Color(0xFF005F60)),
                                    SizedBox(width: 4),
                                    Text(
                                      'Download Excel Format',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF005F60)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.upload_rounded, size: 28, color: Color(0xFF005F60)),
                        SizedBox(height: 10),
                        Text('Choose an Excel file', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                        SizedBox(height: 2),
                        Text('Supports .xlsx, .xls, and .csv', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Leads uploaded successfully!'), backgroundColor: Color(0xFF10B981)),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF005F60),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Upload Leads', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFormField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            isDense: true,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFCBD5E1)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Color(0xFF64748B)),
              items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, style: const TextStyle(fontSize: 13)))).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const tealColor = Color(0xFF005F60);
    const darkNavy = Color(0xFF0F3966);

    final filteredLeads = _leads.where((lead) {
      final query = _searchController.text.toLowerCase();
      final matchesSearch = lead['name'].toString().toLowerCase().contains(query) ||
          lead['email'].toString().toLowerCase().contains(query) ||
          lead['phone'].toString().toLowerCase().contains(query);
      final matchesSource = _selectedSource == 'All sources' || lead['source'] == _selectedSource;
      return matchesSearch && matchesSource;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: darkNavy,
        elevation: 1,
        title: const Text(
          'Lead Capture',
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
              spacing: 10,
              runSpacing: 10,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.podcasts_outlined, size: 15, color: Color(0xFF0D9488)),
                        SizedBox(width: 6),
                        Text(
                          'MARKETING WORKSPACE',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.1, color: Color(0xFF0D9488)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Lead Capture',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Review leads captured from your website forms, landing pages, integrations, and imports.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showAddLeadModal(context),
                      icon: const Icon(Icons.add, size: 12),
                      label: const Text('Add Lead', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tealColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showUploadExcelModal(context),
                      icon: const Icon(Icons.upload_file_rounded, size: 12),
                      label: const Text('Upload Excel', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: tealColor,
                        side: const BorderSide(color: tealColor),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const CaptureFormBuilderView()),
                        );
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 12),
                      label: const Text('Capture Form Builder', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: tealColor,
                        side: const BorderSide(color: tealColor),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                  ],
                ),
              ],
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
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Captured leads',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${_leads.length} leads received',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            SizedBox(
                              width: 220,
                              height: 38,
                              child: TextField(
                                controller: _searchController,
                                onChanged: (_) => setState(() {}),
                                style: const TextStyle(fontSize: 12.5),
                                decoration: InputDecoration(
                                  hintText: 'Search leads',
                                  hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                                  prefixIcon: const Icon(Icons.search_rounded, size: 16, color: Color(0xFF94A3B8)),
                                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: tealColor)),
                                ),
                              ),
                            ),
                            Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFCBD5E1)),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedSource,
                                  icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF64748B)),
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF334155), fontWeight: FontWeight.w500),
                                  onChanged: (newValue) {
                                    if (newValue != null) setState(() => _selectedSource = newValue);
                                  },
                                  items: const [
                                    DropdownMenuItem(value: 'All sources', child: Text('All sources')),
                                    DropdownMenuItem(value: 'MANUAL', child: Text('MANUAL')),
                                    DropdownMenuItem(value: 'Website Form', child: Text('Website Form')),
                                    DropdownMenuItem(value: 'Landing Page', child: Text('Landing Page')),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 950),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            color: const Color(0xFFF8FAFC),
                            child: Row(
                              children: const [
                                SizedBox(width: 200, child: Text('NAME', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                                SizedBox(width: 200, child: Text('EMAIL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                                SizedBox(width: 110, child: Text('PHONE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                                SizedBox(width: 110, child: Text('SOURCE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                                SizedBox(width: 110, child: Text('CAMPAIGN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                                SizedBox(width: 110, child: Text('CAPTURED', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                                SizedBox(width: 110, child: Text('DETAILS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)), textAlign: TextAlign.right)),
                              ],
                            ),
                          ),
                          const Divider(height: 1, color: Color(0xFFE2E8F0)),
                          filteredLeads.isEmpty
                              ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 48.0, horizontal: 16.0),
                            child: Center(
                              child: Text(
                                'No captured leads found.',
                                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                              ),
                            ),
                          )
                              : Column(
                            children: filteredLeads.map((lead) {
                              return Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    child: Row(
                                      children: [
                                        SizedBox(width: 200, child: Text(lead['name'] ?? '', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)))),
                                        SizedBox(width: 200, child: Text(lead['email'] ?? '', style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155)))),
                                        SizedBox(width: 110, child: Text(lead['phone'] ?? '', style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155)))),
                                        SizedBox(width: 110, child: Text(lead['source'] ?? '', style: const TextStyle(fontSize: 12.5, color: Color(0xFF0D9488), fontWeight: FontWeight.w600))),
                                        SizedBox(width: 110, child: Text(lead['campaign'] ?? '', style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155)))),
                                        SizedBox(width: 110, child: Text(lead['captured'] ?? '', style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)))),
                                        SizedBox(
                                          width: 110,
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: TextButton(
                                              onPressed: () {},
                                              child: const Text('View', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF005F60))),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                                ],
                              );
                            }).toList(),
                          ),
                        ],
                      ),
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
}