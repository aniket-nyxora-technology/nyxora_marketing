import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';

// Campaign Data Model
class CampaignItem {
  final int id;
  final String name;
  final String code;
  String status;
  final String objective;
  final String campaignType;
  final String product;
  final String channel;
  final String startDate;
  String endDate;
  double allocatedBudget;
  double dailyBudget;
  double actualSpend;
  double expectedRevenue;
  double actualRevenue;
  final String owner;
  final String targetAudience;
  final String region;

  CampaignItem({
    this.id = 0,
    required this.name,
    required this.code,
    required this.status,
    required this.objective,
    required this.campaignType,
    required this.product,
    required this.channel,
    required this.startDate,
    required this.endDate,
    required this.allocatedBudget,
    required this.dailyBudget,
    required this.actualSpend,
    required this.expectedRevenue,
    required this.actualRevenue,
    required this.owner,
    required this.targetAudience,
    required this.region,
  });

  factory CampaignItem.fromJson(Map<String, dynamic> json) {
    return CampaignItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? 'CMP-${json['id'] ?? 0}',
      status: json['status'] ?? 'ACTIVE',
      objective: json['objective'] ?? 'Lead Generation',
      campaignType: json['campaignType'] ?? 'Search',
      product: json['product'] ?? 'Nyxora ERP',
      channel: json['channel'] ?? 'Google Search',
      startDate: json['startDate'] ?? '01-09-2026',
      endDate: json['endDate'] ?? '31-12-2026',
      allocatedBudget: (json['budget'] ?? json['allocatedBudget'] ?? 0).toDouble(),
      dailyBudget: (json['dailyBudget'] ?? 0).toDouble(),
      actualSpend: (json['actualSpend'] ?? 0).toDouble(),
      expectedRevenue: (json['expectedRevenue'] ?? 0).toDouble(),
      actualRevenue: (json['actualRevenue'] ?? 0).toDouble(),
      owner: json['owner'] ?? 'Harsh Vishwakarma (NYX-2026-001)',
      targetAudience: json['targetAudience'] ?? 'Mid-market technology leaders',
      region: json['region'] ?? 'North India',
    );
  }
}

class CampaignView extends StatefulWidget {
  const CampaignView({super.key});

  @override
  State<CampaignView> createState() => _CampaignViewState();
}

class _CampaignViewState extends State<CampaignView> {
  List<CampaignItem> _campaignList = [];
  bool _isLoading = true;
  bool _hasFetched = false;
  bool _showBackToTopButton = false;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchCampaigns();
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
      _fetchCampaigns();
    }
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

  void _fetchCampaigns() async {
    setState(() => _isLoading = true);
    final response = await ApiService.getCampaigns();

    if (response != null && response['success'] == true) {
      final dynamic rawData = response['data'];
      List list = [];

      if (rawData is List) {
        list = rawData;
      } else if (rawData is Map) {
        list = rawData['campaigns'] ?? rawData['items'] ?? [];
      }

      setState(() {
        _campaignList = list.map((e) => CampaignItem.fromJson(e)).toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _openCreateCampaignModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CreateCampaignFormSheet(
        onCampaignCreated: () {
          _fetchCampaigns();
        },
      ),
    );
  }

  void _completeCampaignEarly(CampaignItem item) {
    final now = DateTime.now();
    final todayStr =
        '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';

    setState(() {
      item.status = 'COMPLETED';
      item.endDate = todayStr;
      item.dailyBudget = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.name} marked completed as of $todayStr'),
        backgroundColor: const Color(0xFF0F3966),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _togglePauseCampaign(CampaignItem item) {
    setState(() {
      item.status = item.status == 'PAUSED' ? 'ACTIVE' : 'PAUSED';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.name} set to ${item.status}'),
        backgroundColor: const Color(0xFF0F3966),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openScaleModal(CampaignItem item) {
    final addBudgetCtrl = TextEditingController(text: '100000');
    final newEndDateCtrl = TextEditingController(text: item.endDate);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Scale & Extend Campaign',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Campaign hit its targets early? Increase budget and expand timeline:',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: addBudgetCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Add Budget (₹)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: newEndDateCtrl,
                decoration: InputDecoration(
                  labelText: 'New End Date (dd-mm-yyyy)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () {
              final added = double.tryParse(addBudgetCtrl.text) ?? 0.0;
              setState(() {
                item.allocatedBudget += added;
                item.endDate = newEndDateCtrl.text.trim();
                item.status = 'ACTIVE';
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Updated budget for ${item.name}'),
                  backgroundColor: const Color(0xFF0D9488),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D9488),
              foregroundColor: Colors.white,
            ),
            child: const Text('Apply Changes'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const navyColor = Color(0xFF0F3966);
    const tealColor = Color(0xFF2DD4BF);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: RefreshIndicator(
        onRefresh: () async {
          _fetchCampaigns();
        },
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.calendar_month_rounded, size: 16, color: Color(0xFF0D9488)),
                                SizedBox(width: 6),
                                Text(
                                  'CAMPAIGN PLANNING',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.1,
                                    color: Color(0xFF0D9488),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Active Campaigns',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          onPressed: _openCreateCampaignModal,
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Create', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tealColor,
                            foregroundColor: navyColor,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _metricBadge('Total Campaigns', '${_campaignList.length}'),
                        const SizedBox(width: 8),
                        _metricBadge(
                          'Total Allocated',
                          '₹${_campaignList.fold<double>(0, (sum, item) => sum + item.allocatedBudget).toStringAsFixed(0)}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            _isLoading
                ? const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator(color: Color(0xFF0D9488))),
            )
                : _campaignList.isEmpty
                ? const SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.campaign_outlined, size: 54, color: Color(0xFFCBD5E1)),
                    SizedBox(height: 8),
                    Text('No campaigns yet', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                    Text('Tap "Create" to launch your first drive.', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                  ],
                ),
              ),
            )
                : SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildCampaignCard(_campaignList[index]),
                  childCount: _campaignList.length,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _showBackToTopButton
          ? FloatingActionButton(
        mini: true,
        backgroundColor: const Color(0xFF0D9488),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          ],
        ),
      ),
    );
  }

  Widget _buildCampaignCard(CampaignItem item) {
    Color statusBg = const Color(0xFFF1F5F9);
    Color statusColor = const Color(0xFF475569);

    if (item.status == 'ACTIVE') {
      statusBg = const Color(0xFFDEF7EC);
      statusColor = const Color(0xFF03543F);
    } else if (item.status == 'COMPLETED') {
      statusBg = const Color(0xFFE0E7FF);
      statusColor = const Color(0xFF3730A3);
    } else if (item.status == 'PAUSED') {
      statusBg = const Color(0xFFFEF3C7);
      statusColor = const Color(0xFF92400E);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.more_vert, size: 20, color: Color(0xFF64748B)),
                    onSelected: (String action) {
                      if (action == 'complete') {
                        _completeCampaignEarly(item);
                      } else if (action == 'pause_resume') {
                        _togglePauseCampaign(item);
                      } else if (action == 'scale') {
                        _openScaleModal(item);
                      }
                    },
                    itemBuilder: (ctx) => [
                      if (item.status != 'COMPLETED')
                        const PopupMenuItem(
                          value: 'complete',
                          child: Row(
                            children: [
                              Icon(Icons.check_circle_outline, size: 18, color: Color(0xFF10B981)),
                              SizedBox(width: 8),
                              Text('Mark Complete (Early Finish)', style: TextStyle(fontSize: 12.5)),
                            ],
                          ),
                        ),
                      if (item.status != 'COMPLETED')
                        PopupMenuItem(
                          value: 'pause_resume',
                          child: Row(
                            children: [
                              Icon(
                                item.status == 'PAUSED' ? Icons.play_arrow_rounded : Icons.pause_circle_outline,
                                size: 18,
                                color: const Color(0xFFF59E0B),
                              ),
                              const SizedBox(width: 8),
                              Text(item.status == 'PAUSED' ? 'Resume Campaign' : 'Pause Campaign', style: const TextStyle(fontSize: 12.5)),
                            ],
                          ),
                        ),
                      const PopupMenuItem(
                        value: 'scale',
                        child: Row(
                          children: [
                            Icon(Icons.trending_up_rounded, size: 18, color: Color(0xFF2563EB)),
                            SizedBox(width: 8),
                            Text('Scale & Extend Budget', style: TextStyle(fontSize: 12.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${item.code} • ${item.channel}',
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
          ),
          const Divider(height: 18, color: Color(0xFFF1F5F9)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _infoTile('Allocated Budget', '₹${item.allocatedBudget.toStringAsFixed(0)}'),
              _infoTile('Expected Rev.', '₹${item.expectedRevenue.toStringAsFixed(0)}'),
              _infoTile('Region', item.region),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _infoTile('Owner', item.owner),
              _infoTile('Timeline', '${item.startDate} - ${item.endDate}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8))),
        const SizedBox(height: 1),
        Text(
          value,
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
        ),
      ],
    );
  }
}

// Vertical Bottom Sheet Form with Dropdown Safety & Live API POST Integration
class _CreateCampaignFormSheet extends StatefulWidget {
  final VoidCallback onCampaignCreated;

  const _CreateCampaignFormSheet({required this.onCampaignCreated});

  @override
  State<_CreateCampaignFormSheet> createState() => _CreateCampaignFormSheetState();
}

class _CreateCampaignFormSheetState extends State<_CreateCampaignFormSheet> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController(text: '');
  final _codeCtrl = TextEditingController(text: '');
  final _startDateCtrl = TextEditingController(text: '');
  final _endDateCtrl = TextEditingController(text: '');
  final _allocatedBudgetCtrl = TextEditingController(text: '');
  final _dailyBudgetCtrl = TextEditingController(text: '');
  final _actualSpendCtrl = TextEditingController(text: '');
  final _expectedRevenueCtrl = TextEditingController(text: '');
  final _actualRevenueCtrl = TextEditingController(text: '');
  final _targetAudienceCtrl = TextEditingController(text: '');
  final _regionCtrl = TextEditingController(text: '');

  String _status = 'ACTIVE';
  String? _objective = 'Lead Generation';
  String? _campaignType = 'Search';
  String? _product = 'Nyxora ERP';
  String? _channel = 'Youtube c/n';
  String? _owner = 'Harsh Vishwakarma (NYX-2026-001)';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _startDateCtrl.dispose();
    _endDateCtrl.dispose();
    _allocatedBudgetCtrl.dispose();
    _dailyBudgetCtrl.dispose();
    _actualSpendCtrl.dispose();
    _expectedRevenueCtrl.dispose();
    _actualRevenueCtrl.dispose();
    _targetAudienceCtrl.dispose();
    _regionCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final response = await ApiService.createCampaign(
      name: _nameCtrl.text.trim(),
      code: _codeCtrl.text.trim(),
      status: _status,
      objective: _objective ?? 'Lead Generation',
      campaignType: _campaignType ?? 'Search',
      product: _product ?? 'Nyxora ERP',
      channel: _channel ?? 'Youtube c/n',
      startDate: _startDateCtrl.text.trim(),
      endDate: _endDateCtrl.text.trim(),
      budget: double.tryParse(_allocatedBudgetCtrl.text) ?? 0.0,
      dailyBudget: double.tryParse(_dailyBudgetCtrl.text) ?? 0.0,
      actualSpend: double.tryParse(_actualSpendCtrl.text) ?? 0.0,
      expectedRevenue: double.tryParse(_expectedRevenueCtrl.text) ?? 0.0,
      actualRevenue: double.tryParse(_actualRevenueCtrl.text) ?? 0.0,
      owner: _owner ?? 'Harsh Vishwakarma (NYX-2026-001)',
      targetAudience: _targetAudienceCtrl.text.trim(),
      region: _regionCtrl.text.trim(),
      adAccountId: 2,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (response != null && (response['success'] == true || response['id'] != null)) {
      widget.onCampaignCreated();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Campaign created successfully'),
          backgroundColor: Color(0xFF0D9488),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      final errorMessage = response != null && response['message'] != null
          ? response['message']
          : 'Failed to create campaign. Please check details.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final availableHeight = MediaQuery.of(context).size.height - bottomInset;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        height: availableHeight * 0.90,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CAMPAIGN PLANNING',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        color: Color(0xFF0D9488),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Create campaign',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 22, color: Color(0xFF64748B)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                children: [
                  _fieldLabel('Campaign Name'),
                  _textField(_nameCtrl, 'Q4 Demand Generation'),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Campaign Code'),
                            _textField(_codeCtrl, 'Q4-DEMAND-2026'),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Status'),
                            _dropdown(
                              value: _status,
                              hintText: 'Status',
                              items: const ['DRAFT', 'SCHEDULED', 'PAUSED', 'COMPLETED', 'CANCELLED'],
                              onChanged: (val) => setState(() => _status = val ?? 'DRAFT'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel('Objective'),
                  _dropdown(
                    value: _objective,
                    hintText: 'Select objective',
                    items: const ['Lead Generation', 'Brand Awareness', 'Conversion', 'App Installs'],
                    onChanged: (val) => setState(() => _objective = val),
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel('Campaign type'),
                  _dropdown(
                    value: _campaignType,
                    hintText: 'Select campaign type',
                    items: const [
                      'DIRECT · Email', 'DIRECT · SMS', 'DIRECT · WhatsApp',
                      'OFFLINE · Events', 'OFFLINE · Exhibitions', 'OFFLINE · Outdoor', 'OFFLINE · Print',
                      'ORGANIC · Blog', 'ORGANIC · Community', 'ORGANIC · SEO', 'ORGANIC · Social media',
                      'PAID · Google Ads', 'PAID · LinkedIn Ads', 'PAID · Meta Ads', 'PAID · YouTube Ads'
                    ],
                    onChanged: (val) => setState(() => _campaignType = val),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Product'),
                            _dropdown(
                              value: _product,
                              hintText: 'Select product',
                              items: const [
                                'Learning Management Software', 'Gym Management Software', 'Legal Case Management Software',
                                'Library/LMS Software', 'DevOps Software', 'Endpoint Security Software', 'Network Monitoring Software',
                                'IT Asset Management Software', 'IT Service Management Software', 'Audit Management Software',
                                'Compliance & Risk Management Software', 'Expense Management Software', 'FP&A Software',
                                'Accounting Software', 'Resource Allocation & Scheduling Software', 'Task Management Software',
                                'Agile & Scrum Tools', 'Time & Attendance Software', 'Employee Engagement Software',
                                'Customer Support Software', 'Marketing Automation Software', 'Sales Management Software',
                                'PMS Software', 'HRM Software', 'CRM Software', 'ERP Software', 'Facility Management Software',
                                'Production Management Software', 'Supply Chain Management (SCM) Software', 'Inventory Management Software',
                                'Document Management System (DMS)', 'Payroll Management Software', 'Accounting & Financial Management Software',
                                'Performance Management Software', 'Collaboration Tools', 'Recruitment / Applicant Tracking System (ATS)',
                                'Construction Management System', 'Corporate Website', 'Finance & Banking Application',
                                'TOUR & TRAVEL BOOKING PORTAL', 'Hospital Management System', 'Hotel Management System',
                                'Educational ERP', 'E-Commerce Website'
                              ],
                              onChanged: (val) => setState(() => _product = val),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Channel'),
                            _dropdown(
                              value: _channel,
                              hintText: 'Select channel',
                              items: const ['Youtube c/n'],
                              onChanged: (val) => setState(() => _channel = val),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Start Date'),
                            _datePickerField(_startDateCtrl),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('End Date'),
                            _datePickerField(_endDateCtrl),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Allocated Budget'),
                            _textField(_allocatedBudgetCtrl, '500000', isNumber: true),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Daily Budget'),
                            _textField(_dailyBudgetCtrl, '16667', isNumber: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Actual Spend'),
                            _textField(_actualSpendCtrl, '420000', isNumber: true),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Expected Revenue'),
                            _textField(_expectedRevenueCtrl, '1850000', isNumber: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Actual Revenue'),
                            _textField(_actualRevenueCtrl, '0', isNumber: true),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Owner'),
                            _dropdown(
                              value: _owner,
                              hintText: 'Select owner',
                              items: const ['Harsh Vishwakarma (NYX-2026-001)', 'Priya Verma', 'Rohan Das'],
                              onChanged: (val) => setState(() => _owner = val),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel('Target Audience'),
                  _textField(_targetAudienceCtrl, 'Mid-market technology leaders'),
                  const SizedBox(height: 14),
                  _fieldLabel('Region'),
                  _textField(_regionCtrl, 'North India'),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D9488),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                      : const Text('Create campaign', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
      ),
    );
  }

  Widget _textField(TextEditingController ctrl, String hint, {bool isNumber = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(fontSize: 13),
      validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
      ),
    );
  }

  Widget _dropdown({
    required String? value,
    required String hintText,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final uniqueItems = items.toSet().toList();
    final validatedValue = uniqueItems.contains(value) ? value : null;

    return DropdownButtonFormField<String>(
      key: ValueKey(validatedValue ?? hintText),
      isExpanded: true,
      initialValue: validatedValue,
      hint: Text(
        hintText,
        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      ),
      items: uniqueItems.map((e) {
        return DropdownMenuItem<String>(
          value: e,
          child: Text(
            e,
            style: const TextStyle(fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
      ),
    );
  }

  Widget _datePickerField(TextEditingController ctrl) {
    return TextFormField(
      controller: ctrl,
      readOnly: true,
      style: const TextStyle(fontSize: 13),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2024),
          lastDate: DateTime(2030),
        );
        if (picked != null) {
          ctrl.text =
          '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
        }
      },
      decoration: InputDecoration(
        hintText: 'dd-mm-yyyy',
        suffixIcon: const Icon(Icons.calendar_today_outlined, size: 16, color: Color(0xFF64748B)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
      ),
    );
  }
}