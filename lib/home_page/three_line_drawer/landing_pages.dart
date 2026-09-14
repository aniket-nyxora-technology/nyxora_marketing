import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';

class LandingPagesView extends StatefulWidget {
  const LandingPagesView({super.key});

  @override
  State<LandingPagesView> createState() => _LandingPagesViewState();
}

class _LandingPagesViewState extends State<LandingPagesView> {
  String _selectedStatus = 'All statuses';
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = true;
  bool _showBackToTopButton = false;

  List<Map<String, dynamic>> _landingPages = [];

  final List<String> _campaignOptions = [
    'Select campaign',
    'Lead Generation',
    'Sales',
    'Brand Awareness',
    'Product Launch',
    'App Installation',
    'Website Traffic',
    'Event Registration',
    'Demo Booking',
    'Customer Retention',
  ];

  final List<String> _productOptions = [
    'Select product',
    'News Publishing Software',
    'Property Management Software',
    'Learning Management Software',
    'Gym Management Software',
    'Legal Case Management Software',
    'Library/LMS Software',
    'DevOps Software',
    'Endpoint Security Software',
    'Network Monitoring Software',
    'IT Asset Management Software',
    'IT Service Management Software',
    'Audit Management Software',
    'Compliance & Risk Management Software',
    'Expense Management Software',
    'FP&A Software',
    'Accounting Software',
    'Resource Allocation & Scheduling Software',
    'Task Management Software',
    'Agile & Scrum Tools',
    'Time & Attendance Software',
    'Employee Engagement Software',
    'Customer Support Software',
    'Marketing Automation Software',
    'Sales Management Software',
    'PMS Software',
    'HRM Software',
    'CRM Software',
    'ERP Software',
    'Facility Management Software',
    'Production Management Software',
    'Supply Chain Management (SCM) Software',
    'Inventory Management Software',
    'Document Management System (DMS)',
    'Payroll Management Software',
    'Accounting & Financial Management Software',
    'Performance Management Software',
    'Learning Management System',
    'Collaboration Tools',
    'Recruitment / Applicant Tracking System (ATS)',
    'Construction Management System',
    'Corporate Website',
    'Finance & Banking Application',
    'TOUR & TRAVEL BOOKING PORTAL',
    'Hospital Management System',
    'Hotel Management System',
    'Educational ERP',
    'E-Commerce Website',
  ];

  final List<String> _formOptions = [
    'Select capture form',
    'Website Lead Form',
  ];

  final List<String> _statusOptions = [
    'DRAFT',
    'PUBLISHED',
    'PAUSED',
  ];

  @override
  void initState() {
    super.initState();
    _fetchLandingPages();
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

  void _fetchLandingPages() async {
    setState(() => _isLoading = true);
    final response = await ApiService.getLandingPages();

    if (response != null && response['success'] == true) {
      final dynamic rawData = response['data'] ?? response['pages'];
      if (rawData is List) {
        setState(() {
          _landingPages = rawData.map<Map<String, dynamic>>((item) {
            return {
              'title': item['title'] ?? item['name'] ?? 'Landing Page',
              'slug': item['slug'] ?? item['url'] ?? 'page-slug',
              'campaign': item['campaign'] ?? 'Lead Generation',
              'product': item['product'] ?? 'CRM Software',
              'form': item['form'] ?? 'Website Lead Form',
              'status': item['status'] ?? 'DRAFT',
              'cta': item['cta'] ?? 'Get started',
              'seoTitle': item['seoTitle'] ?? '',
              'trackingId': item['trackingId'] ?? 'G-XXXXXXX',
              'seoDescription': item['seoDescription'] ?? '',
            };
          }).toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } else {
      setState(() {
        _landingPages = [
          {
            'title': 'CRM August Promotion',
            'slug': 'crm-august',
            'campaign': 'Lead Generation',
            'product': 'CRM Software',
            'form': 'Website Lead Form',
            'status': 'DRAFT',
            'cta': 'Get started',
            'seoTitle': 'CRM Software August Offer',
            'trackingId': 'G-XXXXXXX',
            'seoDescription': 'Special CRM promotion for August campaign tracking and lead captures.',
          },
        ];
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // --- MODAL: Add / Edit Landing Page ---
  void _openLandingPageModal({Map<String, dynamic>? existingPage, int? editIndex}) {
    final bool isEditing = existingPage != null && editIndex != null;

    final nameController = TextEditingController(text: existingPage?['title'] ?? '');
    final slugController = TextEditingController(text: existingPage?['slug'] ?? '');
    final ctaController = TextEditingController(text: existingPage?['cta'] ?? 'Get started');
    final seoTitleController = TextEditingController(text: existingPage?['seoTitle'] ?? '');
    final trackingController = TextEditingController(text: existingPage?['trackingId'] ?? 'G-XXXXXXX');
    final seoDescController = TextEditingController(text: existingPage?['seoDescription'] ?? '');

    String selectedCampaign = existingPage?['campaign'] ?? 'Select campaign';
    String selectedProduct = existingPage?['product'] ?? 'Select product';
    String selectedForm = existingPage?['form'] ?? 'Select capture form';
    String selectedStatus = existingPage?['status'] ?? 'DRAFT';
    bool isSubmitting = false;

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
                constraints: const BoxConstraints(maxWidth: 640),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isEditing ? 'Edit landing page' : 'Add landing page',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF64748B)),
                            onPressed: () => Navigator.pop(dialogContext),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Configure the campaign destination and metadata.',
                        style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 20),

                      // Row 1: Landing Page Name & URL Slug
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Landing Page Name', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                                const SizedBox(height: 6),
                                SizedBox(
                                  height: 42,
                                  child: TextField(
                                    controller: nameController,
                                    style: const TextStyle(fontSize: 13),
                                    decoration: InputDecoration(
                                      hintText: 'e.g. CRM Promotion',
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('URL Slug', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                                const SizedBox(height: 6),
                                SizedBox(
                                  height: 42,
                                  child: TextField(
                                    controller: slugController,
                                    style: const TextStyle(fontSize: 13),
                                    decoration: InputDecoration(
                                      hintText: 'crm-august',
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Row 2: Campaign & Product Dropdowns
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Campaign', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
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
                                      value: _campaignOptions.contains(selectedCampaign) ? selectedCampaign : 'Select campaign',
                                      isExpanded: true,
                                      menuMaxHeight: 250,
                                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                                      onChanged: (val) {
                                        if (val != null) setDialogState(() => selectedCampaign = val);
                                      },
                                      items: _campaignOptions.map((cmp) {
                                        return DropdownMenuItem(
                                          value: cmp,
                                          child: Text(
                                            cmp,
                                            style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155)),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Product', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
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
                                      value: _productOptions.contains(selectedProduct) ? selectedProduct : 'Select product',
                                      isExpanded: true,
                                      menuMaxHeight: 280,
                                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                                      onChanged: (val) {
                                        if (val != null) setDialogState(() => selectedProduct = val);
                                      },
                                      items: _productOptions.map((prod) {
                                        return DropdownMenuItem(
                                          value: prod,
                                          child: Text(
                                            prod,
                                            style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155)),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Row 3: Form & Status Dropdowns
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Form', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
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
                                      value: _formOptions.contains(selectedForm) ? selectedForm : 'Select capture form',
                                      isExpanded: true,
                                      menuMaxHeight: 250,
                                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                                      onChanged: (val) {
                                        if (val != null) setDialogState(() => selectedForm = val);
                                      },
                                      items: _formOptions.map((frm) {
                                        return DropdownMenuItem(
                                          value: frm,
                                          child: Text(
                                            frm,
                                            style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155)),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Status', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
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
                                      value: selectedStatus,
                                      isExpanded: true,
                                      menuMaxHeight: 250,
                                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                                      onChanged: (val) {
                                        if (val != null) setDialogState(() => selectedStatus = val);
                                      },
                                      items: _statusOptions.map((st) {
                                        return DropdownMenuItem(
                                          value: st,
                                          child: Text(
                                            st,
                                            style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155)),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Row 4: CTA
                      const Text('CTA', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 42,
                        child: TextField(
                          controller: ctaController,
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'Get started',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Row 5: SEO Title & Tracking ID
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('SEO Title', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                                const SizedBox(height: 6),
                                SizedBox(
                                  height: 42,
                                  child: TextField(
                                    controller: seoTitleController,
                                    style: const TextStyle(fontSize: 13),
                                    decoration: InputDecoration(
                                      hintText: 'Page SEO title',
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Tracking ID', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                                const SizedBox(height: 6),
                                SizedBox(
                                  height: 42,
                                  child: TextField(
                                    controller: trackingController,
                                    style: const TextStyle(fontSize: 13),
                                    decoration: InputDecoration(
                                      hintText: 'G-XXXXXXX',
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Row 6: SEO Description
                      const Text('SEO Description', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      const SizedBox(height: 6),
                      TextField(
                        controller: seoDescController,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Enter meta description...',
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Footer Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('Cancel', style: TextStyle(fontSize: 13, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: isSubmitting
                                ? null
                                : () async {
                              if (nameController.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please enter landing page name!'), backgroundColor: Colors.red),
                                );
                                return;
                              }

                              setDialogState(() => isSubmitting = true);

                              final response = await ApiService.createLandingPage(
                                name: nameController.text.trim(),
                                url: slugController.text.trim().isNotEmpty ? slugController.text.trim() : 'page-slug',
                                campaign: selectedCampaign != 'Select campaign' ? selectedCampaign : 'Lead Generation',
                                product: selectedProduct != 'Select product' ? selectedProduct : 'CRM Software',
                                form: selectedForm != 'Select capture form' ? selectedForm : 'Website Lead Form',
                                cta: ctaController.text.trim().isNotEmpty ? ctaController.text.trim() : 'Get started',
                                status: selectedStatus,
                                seoTitle: seoTitleController.text.trim(),
                                trackingId: trackingController.text.trim(),
                                seoDescription: seoDescController.text.trim(),
                              );

                              if (!context.mounted) return;

                              setDialogState(() => isSubmitting = false);

                              if (response != null && (response['success'] == true || response['status'] == 201 || response['id'] != null)) {
                                setState(() {
                                  final data = {
                                    'title': nameController.text.trim(),
                                    'slug': slugController.text.trim().isNotEmpty ? slugController.text.trim() : 'page-slug',
                                    'campaign': selectedCampaign != 'Select campaign' ? selectedCampaign : '',
                                    'product': selectedProduct,
                                    'form': selectedForm,
                                    'status': selectedStatus,
                                    'cta': ctaController.text.trim(),
                                    'seoTitle': seoTitleController.text.trim(),
                                    'trackingId': trackingController.text.trim(),
                                    'seoDescription': seoDescController.text.trim(),
                                  };
                                  if (isEditing) {
                                    _landingPages[editIndex] = data;
                                  } else {
                                    _landingPages.add(data);
                                  }
                                });

                                Navigator.pop(dialogContext);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Landing page saved successfully!'), backgroundColor: Color(0xFF10B981)),
                                );
                              } else {
                                final errorMsg = response != null && response['message'] != null ? response['message'] : 'Failed to save landing page.';
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF005F60),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: isSubmitting
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : Text(isEditing ? 'Save changes' : 'Save landing page', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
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

  // --- POPUP: Delete Confirmation Warning ---
  void _confirmDeleteLandingPage(int index) {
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
            'Remove this landing page from the workspace?',
            style: TextStyle(fontSize: 13, color: Color(0xFF334155)),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _landingPages.removeAt(index);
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

    final filteredPages = _landingPages.where((page) {
      final query = _searchController.text.toLowerCase();
      final matchesSearch = page['title'].toString().toLowerCase().contains(query) ||
          page['slug'].toString().toLowerCase().contains(query);
      final matchesStatus = _selectedStatus == 'All statuses' ||
          page['status'].toString().toUpperCase() == _selectedStatus.toUpperCase();
      return matchesSearch && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: darkNavy,
        elevation: 1,
        title: const Text(
          'Landing Pages',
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
                        Icon(Icons.web_stories_outlined, size: 15, color: Color(0xFF0D9488)),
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
                      'Landing Pages',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Create and manage campaign landing pages with forms, CTAs, SEO, and tracking.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _openLandingPageModal(),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text(
                    'Add landing page',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tealColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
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
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isSmallScreen = constraints.maxWidth < 650;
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
                                      'Landing page register',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${_landingPages.length} pages configured',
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
                                    ],
                                  ),
                              ],
                            ),
                            if (isSmallScreen) ...[
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(child: _buildSearchField()),
                                  const SizedBox(width: 8),
                                  _buildStatusDropdown(),
                                ],
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  if (filteredPages.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 56.0),
                      child: Center(
                        child: Text(
                          'No landing pages found.',
                          style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredPages.length,
                      separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                      itemBuilder: (context, index) {
                        final page = filteredPages[index];
                        final originalIndex = _landingPages.indexWhere((p) => p['title'] == page['title']);

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0F2FE).withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.web_stories_outlined,
                                  color: Color(0xFF0369A1),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      page['title'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${page['slug']} · ${page['status']}',
                                      style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF94A3B8)),
                                onPressed: () => _openLandingPageModal(existingPage: page, editIndex: originalIndex),
                                tooltip: 'Edit',
                                splashRadius: 18,
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFF94A3B8)),
                                onPressed: () => _confirmDeleteLandingPage(originalIndex),
                                tooltip: 'Delete',
                                splashRadius: 18,
                              ),
                            ],
                          ),
                        );
                      },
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

  Widget _buildSearchField({double? width}) {
    return SizedBox(
      width: width,
      height: 38,
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(fontSize: 12.5),
        decoration: InputDecoration(
          hintText: 'Search landing pages',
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
            DropdownMenuItem(value: 'ACTIVE', child: Text('Active')),
            DropdownMenuItem(value: 'INACTIVE', child: Text('Inactive')),
            DropdownMenuItem(value: 'DRAFT', child: Text('Draft')),
            DropdownMenuItem(value: 'PUBLISHED', child: Text('Published')),
            DropdownMenuItem(value: 'PAUSED', child: Text('Paused')),
          ],
        ),
      ),
    );
  }
}