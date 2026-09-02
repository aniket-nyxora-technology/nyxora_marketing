import 'package:flutter/material.dart';

// Campaign Data Model
class CampaignItem {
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
}

class CampaignView extends StatefulWidget {
  const CampaignView({super.key});

  @override
  State<CampaignView> createState() => _CampaignViewState();
}

class _CampaignViewState extends State<CampaignView> {
  // Live List showing created campaigns
  final List<CampaignItem> _campaignList = [
    CampaignItem(
      name: 'Q4 Demand Generation',
      code: 'Q4-DEMAND-2026',
      status: 'ACTIVE',
      objective: 'Lead Generation',
      campaignType: 'Search',
      product: 'Nyxora ERP',
      channel: 'Google Search',
      startDate: '01-09-2026',
      endDate: '31-12-2026',
      allocatedBudget: 500000,
      dailyBudget: 16667,
      actualSpend: 420000,
      expectedRevenue: 1850000,
      actualRevenue: 950000,
      owner: 'Aniket Sharma',
      targetAudience: 'Mid-market technology leaders',
      region: 'North India',
    ),
  ];

  void _openCreateCampaignModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CreateCampaignFormSheet(
        onCampaignCreated: (newCampaign) {
          setState(() {
            _campaignList.insert(0, newCampaign);
          });
        },
      ),
    );
  }

  // Handle Complete Early Action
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

  // Handle Pause / Resume Action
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

  // Handle Scale & Extend Modal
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
        content: Column(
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
      body: CustomScrollView(
        slivers: [
          // Header Card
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

          // Campaign Cards
          _campaignList.isEmpty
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

// Vertical Bottom Sheet Form with Dropdown Safety
class _CreateCampaignFormSheet extends StatefulWidget {
  final ValueChanged<CampaignItem> onCampaignCreated;

  const _CreateCampaignFormSheet({required this.onCampaignCreated});

  @override
  State<_CreateCampaignFormSheet> createState() => _CreateCampaignFormSheetState();
}

class _CreateCampaignFormSheetState extends State<_CreateCampaignFormSheet> {
  final _formKey = GlobalKey<FormState>();

  // Text Controllers
  final _nameCtrl = TextEditingController(text: 'Q4 Demand Generation');
  final _codeCtrl = TextEditingController(text: 'Q4-DEMAND-2026');
  final _startDateCtrl = TextEditingController(text: '02-09-2026');
  final _endDateCtrl = TextEditingController(text: '31-12-2026');
  final _allocatedBudgetCtrl = TextEditingController(text: '500000');
  final _dailyBudgetCtrl = TextEditingController(text: '16667');
  final _actualSpendCtrl = TextEditingController(text: '420000');
  final _expectedRevenueCtrl = TextEditingController(text: '1850000');
  final _actualRevenueCtrl = TextEditingController(text: '0');
  final _targetAudienceCtrl = TextEditingController(text: 'Mid-market technology leaders');
  final _regionCtrl = TextEditingController(text: 'North India');

  // Dropdown States
  String _status = 'DRAFT';
  String? _objective;
  String? _campaignType;
  String? _product;
  String? _channel;
  String? _owner;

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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final created = CampaignItem(
      name: _nameCtrl.text.trim(),
      code: _codeCtrl.text.trim(),
      status: _status,
      objective: _objective ?? 'Unspecified',
      campaignType: _campaignType ?? 'Unspecified',
      product: _product ?? 'Unspecified',
      channel: _channel ?? 'Unspecified',
      startDate: _startDateCtrl.text.trim(),
      endDate: _endDateCtrl.text.trim(),
      allocatedBudget: double.tryParse(_allocatedBudgetCtrl.text) ?? 0.0,
      dailyBudget: double.tryParse(_dailyBudgetCtrl.text) ?? 0.0,
      actualSpend: double.tryParse(_actualSpendCtrl.text) ?? 0.0,
      expectedRevenue: double.tryParse(_expectedRevenueCtrl.text) ?? 0.0,
      actualRevenue: double.tryParse(_actualRevenueCtrl.text) ?? 0.0,
      owner: _owner ?? 'Unassigned',
      targetAudience: _targetAudienceCtrl.text.trim(),
      region: _regionCtrl.text.trim(),
    );

    widget.onCampaignCreated(created);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header Bar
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

          // Scrollable Vertical Form Body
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
                              items: const ['DRAFT', 'ACTIVE', 'PAUSED', 'COMPLETED'],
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
                    items: const ['Search', 'Display', 'Video Ads', 'Social Organic'],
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
                              items: const ['Nyxora ERP', 'Bazaar Flow', 'CRM Pro'],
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
                              items: const ['Google Search', 'Meta Ads', 'LinkedIn', 'YouTube'],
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
                              items: const ['Aniket Sharma', 'Priya Verma', 'Rohan Das'],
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

          // Bottom Footer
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
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D9488),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  child: const Text('Create campaign', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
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
      initialValue: validatedValue,
      hint: Text(
        hintText,
        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      ),
      items: uniqueItems.map((e) {
        return DropdownMenuItem<String>(
          value: e,
          child: Text(e, style: const TextStyle(fontSize: 13)),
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