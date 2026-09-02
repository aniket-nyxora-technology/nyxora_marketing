import 'package:flutter/material.dart';

// Filter Dimensions Model
class DashboardFilterData {
  String dateFrom;
  String dateTo;
  String branch;
  String campaign;
  String platform;
  String channel;
  String leadSource;
  String product;
  String country;
  String state;
  String city;
  String salesTeam;
  String salesperson;

  DashboardFilterData({
    this.dateFrom = '',
    this.dateTo = '',
    this.branch = 'All branches',
    this.campaign = 'All campaigns',
    this.platform = 'All platforms',
    this.channel = 'All channels',
    this.leadSource = 'All sources',
    this.product = 'All products',
    this.country = 'All countries',
    this.state = 'All states',
    this.city = 'All cities',
    this.salesTeam = 'All teams',
    this.salesperson = 'All salespeople',
  });

  int get activeCount {
    int count = 0;
    if (dateFrom.isNotEmpty) count++;
    if (dateTo.isNotEmpty) count++;
    if (branch != 'All branches') count++;
    if (campaign != 'All campaigns') count++;
    if (platform != 'All platforms') count++;
    if (channel != 'All channels') count++;
    if (leadSource != 'All sources') count++;
    if (product != 'All products') count++;
    if (country != 'All countries') count++;
    if (state != 'All states') count++;
    if (city != 'All cities') count++;
    if (salesTeam != 'All teams') count++;
    if (salesperson != 'All salespeople') count++;
    return count;
  }

  void reset() {
    dateFrom = '';
    dateTo = '';
    branch = 'All branches';
    campaign = 'All campaigns';
    platform = 'All platforms';
    channel = 'All channels';
    leadSource = 'All sources';
    product = 'All products';
    country = 'All countries';
    state = 'All states';
    city = 'All cities';
    salesTeam = 'All teams';
    salesperson = 'All salespeople';
  }
}

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  DashboardFilterData _filters = DashboardFilterData();

  void _openFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FilterPerformanceModal(
        initialFilters: _filters,
        onApply: (applied) {
          setState(() {
            _filters = applied;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const tealColor = Color(0xFF005F60);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Section
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.campaign_outlined, size: 16, color: Color(0xFF0D9488)),
                        SizedBox(width: 6),
                        Text(
                          'GROWTH INTELLIGENCE',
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
                      'Marketing Dashboard',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Measure the full journey from campaign spend to revenue and return.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.calendar_today_outlined, size: 13, color: Color(0xFF0D9488)),
                      SizedBox(width: 6),
                      Text(
                        'Reporting period: ',
                        style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                      ),
                      Text(
                        'This month',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Dashboard Filters Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6FFFA),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.filter_alt_outlined, size: 18, color: Color(0xFF0D9488)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 2,
                          children: [
                            const Text(
                              'Dashboard filters',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${_filters.activeCount} active',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Refine the data shown across your marketing dashboard',
                          style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _openFilterModal,
                    icon: const Icon(Icons.filter_alt_outlined, size: 15),
                    label: const Text('Open filters', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tealColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Marketing Performance Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'Marketing performance',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                Text(
                  'Live • 2:22:43 PM',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 6 Performance Metric Cards
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildMetricCard('Total Spend', '₹0', Icons.attach_money_rounded, const Color(0xFFF97316), const Color(0xFFFFF7ED)),
                  const SizedBox(width: 12),
                  _buildMetricCard('Leads Generated', '0', Icons.people_outline_rounded, const Color(0xFF3B82F6), const Color(0xFFEFF6FF)),
                  const SizedBox(width: 12),
                  _buildMetricCard('Qualified Leads', '0', Icons.adjust_rounded, const Color(0xFF0D9488), const Color(0xFFF0FDFA)),
                  const SizedBox(width: 12),
                  _buildMetricCard('Opportunities', '0', Icons.bar_chart_rounded, const Color(0xFF8B5CF6), const Color(0xFFF5F3FF)),
                  const SizedBox(width: 12),
                  _buildMetricCard('Sales', '0', Icons.trending_up_rounded, const Color(0xFF10B981), const Color(0xFFECFDF5)),
                  const SizedBox(width: 12),
                  _buildMetricCard('Revenue', '₹0', Icons.attach_money_rounded, const Color(0xFF10B981), const Color(0xFFECFDF5)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Efficiency & Return + Lifecycle Pulse
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 850;
                return Flex(
                  direction: isWide ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Efficiency & return
                    Expanded(
                      flex: isWide ? 6 : 0,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Text(
                                  'Efficiency & return',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                ),
                                Icon(Icons.north_east_rounded, size: 18, color: Color(0xFF0D9488)),
                              ],
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Unit economics for the selected view',
                              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                _buildUnitCard('Cost Per Lead', '₹0', 'Spend / generated leads'),
                                const SizedBox(width: 8),
                                _buildUnitCard('Cost Per Qualified Lead', '₹0', 'Spend / qualified leads'),
                                const SizedBox(width: 8),
                                _buildUnitCard('Customer Acquisition Cost', '₹0', 'Spend / sales'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _buildUnitCard('Conversion Rate', '0.0%', 'Leads converted to sales'),
                                const SizedBox(width: 8),
                                _buildUnitCard('ROAS', '0.00x', 'Revenue / marketing spend'),
                                const SizedBox(width: 8),
                                _buildUnitCard('ROI', '0.0%', 'Return after marketing spend'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!isWide) const SizedBox(height: 16) else const SizedBox(width: 16),

                    // Lifecycle pulse
                    Expanded(
                      flex: isWide ? 4 : 0,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFF060D1A),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Text(
                                  'Lifecycle pulse',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                Icon(Icons.north_east_rounded, size: 18, color: Colors.white54),
                              ],
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'What needs attention now',
                              style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                            ),
                            const SizedBox(height: 16),

                            _buildLifecycleTile(
                              icon: Icons.people_outline_rounded,
                              title: 'Pending Leads',
                              value: '0',
                              sub: 'Need follow-up',
                            ),
                            const SizedBox(height: 10),
                            _buildLifecycleTile(
                              icon: Icons.campaign_outlined,
                              title: 'Campaigns Running',
                              value: '0',
                              sub: 'Across all platforms',
                            ),
                            const SizedBox(height: 10),
                            _buildLifecycleTile(
                              icon: Icons.trending_up_rounded,
                              title: 'Pipeline Value',
                              value: '₹0',
                              sub: 'Open opportunities',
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
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color iconColor, Color iconBg) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(height: 16),
          Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
        ],
      ),
    );
  }

  Widget _buildUnitCard(String title, String value, String subtitle) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 9, color: Color(0xFF94A3B8)), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _buildLifecycleTile({
    required IconData icon,
    required String title,
    required String value,
    required String sub,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: Colors.white70),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, color: Colors.white)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
          Text(sub, style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
        ],
      ),
    );
  }
}

// 13-Dimension Filter Modal with Fixed Constraint Overflow Handling
class _FilterPerformanceModal extends StatefulWidget {
  final DashboardFilterData initialFilters;
  final ValueChanged<DashboardFilterData> onApply;

  const _FilterPerformanceModal({
    required this.initialFilters,
    required this.onApply,
  });

  @override
  State<_FilterPerformanceModal> createState() => _FilterPerformanceModalState();
}

class _FilterPerformanceModalState extends State<_FilterPerformanceModal> {
  late TextEditingController _dateFromCtrl;
  late TextEditingController _dateToCtrl;

  late String _branch;
  late String _campaign;
  late String _platform;
  late String _channel;
  late String _leadSource;
  late String _product;
  late String _country;
  late String _state;
  late String _city;
  late String _salesTeam;
  late String _salesperson;

  @override
  void initState() {
    super.initState();
    _dateFromCtrl = TextEditingController(text: widget.initialFilters.dateFrom);
    _dateToCtrl = TextEditingController(text: widget.initialFilters.dateTo);

    _branch = widget.initialFilters.branch;
    _campaign = widget.initialFilters.campaign;
    _platform = widget.initialFilters.platform;
    _channel = widget.initialFilters.channel;
    _leadSource = widget.initialFilters.leadSource;
    _product = widget.initialFilters.product;
    _country = widget.initialFilters.country;
    _state = widget.initialFilters.state;
    _city = widget.initialFilters.city;
    _salesTeam = widget.initialFilters.salesTeam;
    _salesperson = widget.initialFilters.salesperson;
  }

  @override
  void dispose() {
    _dateFromCtrl.dispose();
    _dateToCtrl.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _dateFromCtrl.clear();
      _dateToCtrl.clear();
      _branch = 'All branches';
      _campaign = 'All campaigns';
      _platform = 'All platforms';
      _channel = 'All channels';
      _leadSource = 'All sources';
      _product = 'All products';
      _country = 'All countries';
      _state = 'All states';
      _city = 'All cities';
      _salesTeam = 'All teams';
      _salesperson = 'All salespeople';
    });
  }

  void _apply() {
    final updated = DashboardFilterData(
      dateFrom: _dateFromCtrl.text.trim(),
      dateTo: _dateToCtrl.text.trim(),
      branch: _branch,
      campaign: _campaign,
      platform: _platform,
      channel: _channel,
      leadSource: _leadSource,
      product: _product,
      country: _country,
      state: _state,
      city: _city,
      salesTeam: _salesTeam,
      salesperson: _salesperson,
    );
    widget.onApply(updated);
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
          // Header Bar wrapped with Expanded to prevent overflows
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Row(
                        children: [
                          Icon(Icons.filter_alt_outlined, size: 14, color: Color(0xFF0D9488)),
                          SizedBox(width: 4),
                          Text(
                            'REFINE DASHBOARD',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                              color: Color(0xFF0D9488),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Filter performance',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Choose dimensions for your marketing report.',
                        style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.close_rounded, size: 22, color: Color(0xFF94A3B8)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // 2-Column Responsive Form Fields
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Date from'),
                          _dateField(_dateFromCtrl),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Date to'),
                          _dateField(_dateToCtrl),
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
                          _fieldLabel('Branch'),
                          _dropdown(
                            value: _branch,
                            items: const ['All branches', 'Noida HQ', 'Bengaluru Hub', 'Mumbai Office'],
                            onChanged: (v) => setState(() => _branch = v!),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Campaign'),
                          _dropdown(
                            value: _campaign,
                            items: const ['All campaigns', 'Q4 Demand Generation', 'Brand Awareness', 'Diwali Boost'],
                            onChanged: (v) => setState(() => _campaign = v!),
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
                          _fieldLabel('Platform'),
                          _dropdown(
                            value: _platform,
                            items: const ['All platforms', 'Meta Ads', 'Google Ads', 'LinkedIn Ads', 'Direct'],
                            onChanged: (v) => setState(() => _platform = v!),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Channel'),
                          _dropdown(
                            value: _channel,
                            items: const ['All channels', 'Search', 'Display', 'Video', 'Social Feed'],
                            onChanged: (v) => setState(() => _channel = v!),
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
                          _fieldLabel('Lead Source'),
                          _dropdown(
                            value: _leadSource,
                            items: const ['All sources', 'Organic Search', 'Paid Ad', 'Referral', 'Email'],
                            onChanged: (v) => setState(() => _leadSource = v!),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Product'),
                          _dropdown(
                            value: _product,
                            items: const ['All products', 'Nyxora ERP', 'Bazaar Flow', 'CRM Pro'],
                            onChanged: (v) => setState(() => _product = v!),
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
                          _fieldLabel('Country'),
                          _dropdown(
                            value: _country,
                            items: const ['All countries', 'India', 'United States', 'UAE', 'Singapore'],
                            onChanged: (v) => setState(() => _country = v!),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('State'),
                          _dropdown(
                            value: _state,
                            items: const ['All states', 'Delhi NCR', 'Karnataka', 'Maharashtra', 'Jharkhand'],
                            onChanged: (v) => setState(() => _state = v!),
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
                          _fieldLabel('City'),
                          _dropdown(
                            value: _city,
                            items: const ['All cities', 'Noida', 'Bengaluru', 'Mumbai', 'Ranchi'],
                            onChanged: (v) => setState(() => _city = v!),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Sales Team'),
                          _dropdown(
                            value: _salesTeam,
                            items: const ['All teams', 'Enterprise Growth', 'Direct Inbound', 'SME Regional'],
                            onChanged: (v) => setState(() => _salesTeam = v!),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                _fieldLabel('Salesperson'),
                _dropdown(
                  value: _salesperson,
                  items: const ['All salespeople', 'Aniket Sharma', 'Priya Verma', 'Rohan Das'],
                  onChanged: (v) => setState(() => _salesperson = v!),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // Modal Footer Action Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh_rounded, size: 16, color: Color(0xFF64748B)),
                  label: const Text('Reset filters', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 13)),
                ),
                ElevatedButton(
                  onPressed: _apply,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005F60),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Apply filters', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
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
      padding: const EdgeInsets.only(bottom: 5.0),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
      ),
    );
  }

  Widget _dropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      isExpanded: true, // Prevents horizontal assertion errors with long strings
      value: items.contains(value) ? value : items.first,
      items: items.map((e) {
        return DropdownMenuItem(
          value: e,
          child: Text(
            e,
            style: const TextStyle(fontSize: 12.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: onChanged,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Color(0xFF64748B)),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
      ),
    );
  }

  Widget _dateField(TextEditingController ctrl) {
    return TextFormField(
      controller: ctrl,
      readOnly: true,
      style: const TextStyle(fontSize: 12.5),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2024),
          lastDate: DateTime(2030),
        );
        if (picked != null) {
          ctrl.text = '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
        }
      },
      decoration: InputDecoration(
        hintText: 'dd-mm-yyyy',
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
        suffixIcon: const Icon(Icons.calendar_today_outlined, size: 15, color: Color(0xFF64748B)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF005F60), width: 1.5)),
      ),
    );
  }
}