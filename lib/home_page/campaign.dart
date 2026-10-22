import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';
import 'package:bazaar_flow/home_page/campaign_detail_page.dart';

// Campaign Data Model
class CampaignItem {
  final int id;
  final int objectiveId;
  final int productId;
  final int channelId;
  final int ownerId;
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
    this.objectiveId = 0,
    this.productId = 0,
    this.channelId = 0,
    this.ownerId = 0,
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
    String extractName(dynamic field, String fallback) {
      if (field is String) return field;
      if (field is Map) {
        return field['name']?.toString() ??
            field['title']?.toString() ??
            fallback;
      }
      return fallback;
    }

    int readId(dynamic value) => value is num
        ? value.toInt()
        : int.tryParse(value?.toString() ?? '') ?? 0;
    double readNumber(dynamic value) => value is num
        ? value.toDouble()
        : double.tryParse(value?.toString() ?? '') ?? 0;
    String readDate(dynamic value) {
      final parsed = DateTime.tryParse(value?.toString() ?? '');
      if (parsed == null) return value?.toString() ?? '';
      return '${parsed.day.toString().padLeft(2, '0')}-${parsed.month.toString().padLeft(2, '0')}-${parsed.year}';
    }

    return CampaignItem(
      id: readId(json['id']),
      objectiveId: readId(json['objectiveId']),
      productId: readId(json['productId']),
      channelId: readId(json['channelId']),
      ownerId: readId(json['ownerId']),
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? 'CMP-${json['id'] ?? 0}',
      status: json['status']?.toString() ?? 'DRAFT',
      objective: extractName(json['objective'], 'Lead Generation'),
      campaignType: json['campaignType']?.toString() ?? '',
      product: extractName(json['product'], ''),
      channel: extractName(json['channel'], ''),
      startDate: readDate(json['startDate']),
      endDate: readDate(json['endDate']),
      allocatedBudget: readNumber(json['budget'] ?? json['allocatedBudget']),
      dailyBudget: readNumber(json['dailyBudget']),
      actualSpend: readNumber(json['actualSpend']),
      expectedRevenue: readNumber(json['expectedRevenue']),
      actualRevenue: readNumber(json['actualRevenue']),
      owner: json['owner'] is Map
          ? (json['owner']['fullName']?.toString() ??
                json['owner']['name']?.toString() ??
                '')
          : extractName(json['owner'], ''),
      targetAudience: json['targetAudience']?.toString() ?? '',
      region: json['region']?.toString() ?? '',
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
  String? _loadError;
  bool _showBackToTopButton = false;

  final Map<String, List<CampaignAdSet>> _adSetsByCampaign = {};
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

  Future<void> _fetchCampaigns() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.getCampaigns();
      if (response != null && response['success'] == true) {
        final rawData = response['data'];
        final List<dynamic> list = rawData is List
            ? rawData
            : rawData is Map
            ? (rawData['campaigns'] ?? rawData['items'] ?? <dynamic>[])
                  as List<dynamic>
            : <dynamic>[];
        if (!mounted) return;
        setState(() {
          _campaignList = list
              .whereType<Map>()
              .map((e) => CampaignItem.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          _loadError = null;
          _isLoading = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _loadError =
              response?['message']?.toString() ?? 'Could not load campaigns.';
          _isLoading = false;
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load campaigns: $error';
        _isLoading = false;
      });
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

  void _openEditCampaignModal(CampaignItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CreateCampaignFormSheet(
        campaign: item,
        onCampaignCreated: _fetchCampaigns,
      ),
    );
  }

  String _apiDate(String value) {
    final parts = value.split('-');
    if (parts.length == 3 && parts[0].length <= 2) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (day != null && month != null && year != null) {
        return DateTime.utc(year, month, day).toIso8601String();
      }
    }
    return value;
  }

  Map<String, dynamic> _campaignUpdatePayload(
    CampaignItem item, {
    String? status,
    String? endDate,
    double? budget,
    double? dailyBudget,
  }) {
    return {
      'id': item.id,
      'name': item.name,
      'code': item.code,
      'targetAudience': item.targetAudience,
      'region': item.region,
      'startDate': _apiDate(item.startDate),
      'endDate': _apiDate(endDate ?? item.endDate),
      'budget': budget ?? item.allocatedBudget,
      'dailyBudget': dailyBudget ?? item.dailyBudget,
      'actualSpend': item.actualSpend,
      'expectedRevenue': item.expectedRevenue,
      'actualRevenue': item.actualRevenue,
      'objectiveId': item.objectiveId,
      'productId': item.productId,
      'channelId': item.channelId,
      'ownerId': item.ownerId,
      'campaignType': item.campaignType,
      'status': status ?? item.status,
    };
  }

  Future<void> _updateCampaign(
    CampaignItem item,
    Map<String, dynamic> payload,
  ) async {
    if (item.id <= 0 ||
        item.objectiveId <= 0 ||
        item.productId <= 0 ||
        item.channelId <= 0 ||
        item.ownerId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This campaign is missing required API IDs.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    try {
      final response = await ApiService.updateCampaign(payload);
      if (!mounted) return;
      if (response?['success'] == true) {
        await _fetchCampaigns();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response?['message']?.toString() ?? 'Campaign update failed.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Campaign update failed: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openCampaignDetails(CampaignItem item) {
    final campaignKey = item.id == 0 ? item.code : item.id.toString();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CampaignDetailPage(
          campaignId: item.id,
          campaignName: item.name,
          campaignCode: item.code,
          status: item.status,
          objective: item.objective,
          channel: item.channel,
          allocatedBudget: item.allocatedBudget,
          startDate: item.startDate,
          endDate: item.endDate,
          region: item.region,
          adSets: _adSetsByCampaign[campaignKey] ?? const [],
          onAdSetsChanged: (adSets) {
            setState(() => _adSetsByCampaign[campaignKey] = adSets);
          },
        ),
      ),
    );
  }

  Future<void> _completeCampaignEarly(CampaignItem item) async {
    final now = DateTime.now();
    final todayStr =
        '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';

    await _updateCampaign(
      item,
      _campaignUpdatePayload(
        item,
        status: 'COMPLETED',
        endDate: todayStr,
        dailyBudget: 0,
      ),
    );
  }

  Future<void> _togglePauseCampaign(CampaignItem item) async {
    await _updateCampaign(
      item,
      _campaignUpdatePayload(
        item,
        status: item.status == 'PAUSED' ? 'ACTIVE' : 'PAUSED',
      ),
    );
  }

  Future<void> _deleteCampaign(CampaignItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete campaign?'),
        content: Text('This will permanently delete ${item.name}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final response = await ApiService.deleteCampaign(item.id);
      if (!mounted) return;
      if (response?['success'] == true) {
        await _fetchCampaigns();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response?['message']?.toString() ?? 'Campaign deletion failed.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Campaign deletion failed: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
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
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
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
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: newEndDateCtrl,
                decoration: InputDecoration(
                  labelText: 'New End Date (dd-mm-yyyy)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final added = double.tryParse(addBudgetCtrl.text.trim());
              if (added == null ||
                  added <= 0 ||
                  newEndDateCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Enter a positive budget and end date.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }
              await _updateCampaign(
                item,
                _campaignUpdatePayload(
                  item,
                  budget: item.allocatedBudget + added,
                  endDate: newEndDateCtrl.text.trim(),
                  status: 'ACTIVE',
                ),
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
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
        onRefresh: _fetchCampaigns,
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
                                Icon(
                                  Icons.calendar_month_rounded,
                                  size: 16,
                                  color: Color(0xFF0D9488),
                                ),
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
                          label: const Text(
                            'Create',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tealColor,
                            foregroundColor: navyColor,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _metricBadge(
                          'Total Campaigns',
                          '${_campaignList.length}',
                        ),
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
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF0D9488),
                      ),
                    ),
                  )
                : _loadError != null
                ? SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _loadError!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFF64748B)),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: _fetchCampaigns,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : _campaignList.isEmpty
                ? const SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.campaign_outlined,
                            size: 54,
                            color: Color(0xFFCBD5E1),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'No campaigns yet',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          Text(
                            'Tap "Create" to launch your first drive.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) =>
                            _buildCampaignCard(_campaignList[index]),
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
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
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

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openCampaignDetails(item),
        borderRadius: BorderRadius.circular(12),
        child: Container(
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
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    mainAxisSize:
                        MainAxisSize.min, // Prevent taking extra space
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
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
                        icon: const Icon(
                          Icons.more_vert,
                          size: 20,
                          color: Color(0xFF64748B),
                        ),
                        onSelected: (String action) {
                          if (action == 'complete') {
                            _completeCampaignEarly(item);
                          } else if (action == 'pause_resume') {
                            _togglePauseCampaign(item);
                          } else if (action == 'scale') {
                            _openScaleModal(item);
                          } else if (action == 'edit') {
                            _openEditCampaignModal(item);
                          } else if (action == 'delete') {
                            _deleteCampaign(item);
                          }
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  'Edit campaign',
                                  style: TextStyle(fontSize: 12.5),
                                ),
                              ],
                            ),
                          ),
                          if (item.status != 'COMPLETED')
                            const PopupMenuItem(
                              value: 'complete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    size: 18,
                                    color: Color(0xFF10B981),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Mark Complete (Early Finish)',
                                    style: TextStyle(fontSize: 12.5),
                                  ),
                                ],
                              ),
                            ),
                          if (item.status != 'COMPLETED')
                            PopupMenuItem(
                              value: 'pause_resume',
                              child: Row(
                                children: [
                                  Icon(
                                    item.status == 'PAUSED'
                                        ? Icons.play_arrow_rounded
                                        : Icons.pause_circle_outline,
                                    size: 18,
                                    color: const Color(0xFFF59E0B),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    item.status == 'PAUSED'
                                        ? 'Resume Campaign'
                                        : 'Pause Campaign',
                                    style: const TextStyle(fontSize: 12.5),
                                  ),
                                ],
                              ),
                            ),
                          const PopupMenuItem(
                            value: 'scale',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.trending_up_rounded,
                                  size: 18,
                                  color: Color(0xFF2563EB),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Scale & Extend Budget',
                                  style: TextStyle(fontSize: 12.5),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                  color: Color(0xFFDC2626),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Delete campaign',
                                  style: TextStyle(fontSize: 12.5),
                                ),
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
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF64748B),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Divider(height: 18, color: Color(0xFFF1F5F9)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: _infoTile(
                      'Allocated Budget',
                      '₹${item.allocatedBudget.toStringAsFixed(0)}',
                    ),
                  ),
                  Expanded(
                    child: _infoTile(
                      'Expected Rev.',
                      '₹${item.expectedRevenue.toStringAsFixed(0)}',
                    ),
                  ),
                  Expanded(child: _infoTile('Region', item.region)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: _infoTile('Owner', item.owner)),
                  Expanded(
                    child: _infoTile(
                      'Timeline',
                      '${item.startDate} - ${item.endDate}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View campaign & ad sets',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0D9488),
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: Color(0xFF0D9488),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8)),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _CampaignChoice {
  final int id;
  final String name;
  final String code;
  final String label;

  const _CampaignChoice({
    required this.id,
    required this.name,
    this.code = '',
    String? label,
  }) : label = label ?? name;
}

class _CreateCampaignFormSheet extends StatefulWidget {
  final VoidCallback onCampaignCreated;
  final CampaignItem? campaign;

  const _CreateCampaignFormSheet({
    required this.onCampaignCreated,
    this.campaign,
  });

  @override
  State<_CreateCampaignFormSheet> createState() =>
      _CreateCampaignFormSheetState();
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

  final List<_CampaignChoice> _objectives = [];
  final List<_CampaignChoice> _campaignTypes = [];
  final List<_CampaignChoice> _products = [];
  final List<_CampaignChoice> _channels = [];
  String _status = 'DRAFT';
  int? _objectiveId;
  String? _campaignType;
  int? _productId;
  int? _channelId;
  int? _currentOwnerId;
  bool _isLoading = false;
  bool _optionsLoading = true;
  String? _optionsError;

  @override
  void initState() {
    super.initState();
    final campaign = widget.campaign;
    if (campaign != null) {
      _nameCtrl.text = campaign.name;
      _codeCtrl.text = campaign.code;
      _startDateCtrl.text = campaign.startDate;
      _endDateCtrl.text = campaign.endDate;
      _allocatedBudgetCtrl.text = campaign.allocatedBudget.toString();
      _dailyBudgetCtrl.text = campaign.dailyBudget.toString();
      _actualSpendCtrl.text = campaign.actualSpend.toString();
      _expectedRevenueCtrl.text = campaign.expectedRevenue.toString();
      _actualRevenueCtrl.text = campaign.actualRevenue.toString();
      _targetAudienceCtrl.text = campaign.targetAudience;
      _regionCtrl.text = campaign.region;
      _status = campaign.status;
      _objectiveId = campaign.objectiveId;
      _campaignType = campaign.campaignType;
      _productId = campaign.productId;
      _channelId = campaign.channelId;
      _currentOwnerId = campaign.ownerId;
    }
    _loadOptions();
  }

  int? _readInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  int? _profileOwnerId(dynamic profile) {
    if (profile is! Map) return null;
    for (final key in const [
      'data',
      'employee',
      'marketingEmployee',
      'user',
      'profile',
      'employeeDetails',
      'employeeProfile',
    ]) {
      final id = _profileOwnerId(profile[key]);
      if (id != null) return id;
    }
    return _readInt(profile['ownerId']) ??
        _readInt(profile['userId']) ??
        _readInt(profile['id']);
  }

  List<dynamic> _responseList(dynamic response, List<String> keys) {
    if (response is List) return response;
    if (response is! Map) return const [];
    dynamic data = response['data'] ?? response;
    if (data is Map) {
      for (final key in keys) {
        if (data[key] is List) return data[key] as List<dynamic>;
      }
    }
    return data is List ? data : const [];
  }

  List<_CampaignChoice> _choices(
    dynamic response, {
    required List<String> listKeys,
    required List<String> nameKeys,
    String codeKey = 'code',
    bool includeCategory = false,
  }) {
    return _responseList(response, listKeys)
        .whereType<Map>()
        .map((item) {
          final id = _readInt(
            item['id'] ?? item['userId'] ?? item['productId'],
          );
          String? name;
          for (final key in nameKeys) {
            final value = item[key];
            if (value != null && value.toString().trim().isNotEmpty) {
              name = value.toString().trim();
              break;
            }
          }
          if (name == null && item['firstName'] != null) {
            name = [
              item['firstName'],
              item['lastName'],
            ].where((part) => part != null).join(' ').trim();
          }
          if (id == null || name == null) return null;
          final code = item[codeKey]?.toString() ?? '';
          final category = item['category']?.toString();
          return _CampaignChoice(
            id: id,
            name: name,
            code: code,
            label: includeCategory && category != null
                ? '$category · $name'
                : name,
          );
        })
        .whereType<_CampaignChoice>()
        .toList();
  }

  Future<void> _loadOptions() async {
    setState(() {
      _optionsLoading = true;
      _optionsError = null;
    });
    try {
      final responses = await Future.wait([
        ApiService.getObjectives(),
        ApiService.getCampaignTypes(),
        ApiService.getProducts(),
        ApiService.getChannels(),
        ApiService.getProfile(),
      ]);
      if (!mounted) return;
      setState(() {
        _objectives
          ..clear()
          ..addAll(
            _choices(
              responses[0],
              listKeys: ['objectives', 'items'],
              nameKeys: ['name'],
            ),
          );
        _campaignTypes
          ..clear()
          ..addAll(
            _choices(
              responses[1],
              listKeys: ['campaignTypes', 'items'],
              nameKeys: ['name'],
              includeCategory: true,
            ),
          );
        _products
          ..clear()
          ..addAll(
            _choices(
              responses[2],
              listKeys: ['products', 'items'],
              nameKeys: ['name', 'productName', 'title'],
            ),
          );
        _channels
          ..clear()
          ..addAll(
            _choices(
              responses[3],
              listKeys: ['channels', 'items'],
              nameKeys: ['name'],
            ),
          );
        _currentOwnerId ??= _profileOwnerId(responses[4]);
        _optionsLoading = false;
        final noOptions = <String>[
          if (_objectives.isEmpty) 'objectives',
          if (_campaignTypes.isEmpty) 'campaign types',
          if (_products.isEmpty) 'products',
          if (_channels.isEmpty) 'channels',
          if (_currentOwnerId == null || _currentOwnerId! <= 0)
            'your signed-in employee profile',
        ];
        if (noOptions.isNotEmpty) {
          _optionsError =
              'No ${noOptions.join(', ')} are available from the API.';
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _optionsLoading = false;
        _optionsError = 'Could not load campaign options: $error';
      });
    }
  }

  String _apiDate(String value) {
    final parts = value.split('-');
    if (parts.length == 3 && parts[0].length <= 2) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (day != null && month != null && year != null) {
        return DateTime.utc(year, month, day).toIso8601String();
      }
    }
    return value;
  }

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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    DateTime? parseCampaignDate(String value) {
      final parts = value.split('-');
      if (parts.length != 3) return DateTime.tryParse(value);
      if (parts[0].length <= 2) {
        final day = int.tryParse(parts[0]);
        final month = int.tryParse(parts[1]);
        final year = int.tryParse(parts[2]);
        if (day == null || month == null || year == null) return null;
        return DateTime(year, month, day);
      }
      return DateTime.tryParse(value);
    }

    final startDate = parseCampaignDate(_startDateCtrl.text.trim());
    final endDate = parseCampaignDate(_endDateCtrl.text.trim());
    if (startDate == null || endDate == null || endDate.isBefore(startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter valid dates and ensure end date is not before start date.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_objectiveId == null ||
        _productId == null ||
        _channelId == null ||
        _currentOwnerId == null ||
        _currentOwnerId! <= 0 ||
        _campaignType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Campaign options or your signed-in employee profile are missing.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    Map<String, dynamic>? response;
    try {
      if (widget.campaign == null) {
        response = await ApiService.createCampaign(
          name: _nameCtrl.text.trim(),
          code: _codeCtrl.text.trim(),
          status: _status,
          objectiveId: _objectiveId!,
          campaignType: _campaignType!,
          productId: _productId!,
          channelId: _channelId!,
          startDate: _apiDate(_startDateCtrl.text.trim()),
          endDate: _apiDate(_endDateCtrl.text.trim()),
          budget: double.parse(_allocatedBudgetCtrl.text.trim()),
          dailyBudget: double.parse(_dailyBudgetCtrl.text.trim()),
          actualSpend: double.parse(_actualSpendCtrl.text.trim()),
          expectedRevenue: double.parse(_expectedRevenueCtrl.text.trim()),
          actualRevenue: double.parse(_actualRevenueCtrl.text.trim()),
          ownerId: _currentOwnerId!,
          targetAudience: _targetAudienceCtrl.text.trim(),
          region: _regionCtrl.text.trim(),
        );
      } else {
        response = await ApiService.updateCampaign({
          'id': widget.campaign!.id,
          'name': _nameCtrl.text.trim(),
          'code': _codeCtrl.text.trim(),
          'targetAudience': _targetAudienceCtrl.text.trim(),
          'region': _regionCtrl.text.trim(),
          'startDate': _apiDate(_startDateCtrl.text.trim()),
          'endDate': _apiDate(_endDateCtrl.text.trim()),
          'budget': double.parse(_allocatedBudgetCtrl.text.trim()),
          'dailyBudget': double.parse(_dailyBudgetCtrl.text.trim()),
          'actualSpend': double.parse(_actualSpendCtrl.text.trim()),
          'expectedRevenue': double.parse(_expectedRevenueCtrl.text.trim()),
          'actualRevenue': double.parse(_actualRevenueCtrl.text.trim()),
          'objectiveId': _objectiveId,
          'productId': _productId,
          'channelId': _channelId,
          'ownerId': _currentOwnerId,
          'campaignType': _campaignType,
          'status': _status,
        });
      }
    } catch (error) {
      response = {'success': false, 'message': error.toString()};
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (response?['success'] == true) {
      widget.onCampaignCreated();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.campaign == null
                ? 'Campaign created successfully'
                : 'Campaign updated successfully',
          ),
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
                  Column(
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
                        widget.campaign == null
                            ? 'Create campaign'
                            : 'Edit campaign',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      size: 22,
                      color: Color(0xFF64748B),
                    ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  children: [
                    if (_optionsLoading)
                      const LinearProgressIndicator(color: Color(0xFF0D9488)),
                    if (_optionsError != null) ...[
                      Text(
                        _optionsError!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFB91C1C),
                        ),
                      ),
                      TextButton(
                        onPressed: _optionsLoading ? null : _loadOptions,
                        child: const Text('Reload options'),
                      ),
                    ],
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
                                items: const [
                                  'DRAFT',
                                  'SCHEDULED',
                                  'ACTIVE',
                                  'PAUSED',
                                  'COMPLETED',
                                  'CANCELLED',
                                ],
                                onChanged: (val) =>
                                    setState(() => _status = val ?? 'DRAFT'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _fieldLabel('Objective'),
                    _choiceDropdown(
                      choices: _objectives,
                      keyOf: (choice) => choice.id.toString(),
                      value: _objectiveId?.toString(),
                      hintText: 'Select objective',
                      onChanged: (choice) =>
                          setState(() => _objectiveId = choice?.id),
                    ),
                    const SizedBox(height: 14),
                    _fieldLabel('Campaign type'),
                    _choiceDropdown(
                      choices: _campaignTypes,
                      keyOf: (choice) => choice.code,
                      value: _campaignType,
                      hintText: 'Select campaign type',
                      onChanged: (choice) =>
                          setState(() => _campaignType = choice?.code),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Product'),
                              _choiceDropdown(
                                choices: _products,
                                keyOf: (choice) => choice.id.toString(),
                                value: _productId?.toString(),
                                hintText: 'Select product',
                                onChanged: (choice) =>
                                    setState(() => _productId = choice?.id),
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
                              _choiceDropdown(
                                choices: _channels,
                                keyOf: (choice) => choice.id.toString(),
                                value: _channelId?.toString(),
                                hintText: 'Select channel',
                                onChanged: (choice) =>
                                    setState(() => _channelId = choice?.id),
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
                              _textField(
                                _allocatedBudgetCtrl,
                                '500000',
                                isNumber: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Daily Budget'),
                              _textField(
                                _dailyBudgetCtrl,
                                '16667',
                                isNumber: true,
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
                              _fieldLabel('Actual Spend'),
                              _textField(
                                _actualSpendCtrl,
                                '420000',
                                isNumber: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Expected Revenue'),
                              _textField(
                                _expectedRevenueCtrl,
                                '1850000',
                                isNumber: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _fieldLabel('Actual Revenue'),
                    _textField(_actualRevenueCtrl, '0', isNumber: true),
                    const SizedBox(height: 14),
                    _fieldLabel('Target Audience'),
                    _textField(
                      _targetAudienceCtrl,
                      'Mid-market technology leaders',
                    ),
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
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isLoading || _optionsLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D9488),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            widget.campaign == null
                                ? 'Create campaign'
                                : 'Save changes',
                            style: const TextStyle(fontWeight: FontWeight.bold),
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

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Color(0xFF334155),
        ),
      ),
    );
  }

  Widget _textField(
    TextEditingController ctrl,
    String hint, {
    bool isNumber = false,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumber
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      style: const TextStyle(fontSize: 13),
      validator: (val) {
        if (val == null || val.trim().isEmpty) return 'Required';
        if (isNumber) {
          final number = double.tryParse(val.trim());
          if (number == null || number < 0) {
            return 'Enter a valid non-negative number';
          }
        }
        return null;
      },
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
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

  Widget _choiceDropdown({
    required List<_CampaignChoice> choices,
    required String? value,
    required String hintText,
    required String Function(_CampaignChoice) keyOf,
    required ValueChanged<_CampaignChoice?> onChanged,
  }) {
    final available = choices
        .where((choice) => keyOf(choice).isNotEmpty)
        .toList();
    final current = available.any((choice) => keyOf(choice) == value)
        ? value
        : null;
    return DropdownButtonFormField<String>(
      key: ValueKey('$hintText:$current:${available.length}'),
      isExpanded: true,
      initialValue: current,
      hint: Text(
        hintText,
        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      ),
      validator: (selected) =>
          selected == null ? 'Select $hintText'.toLowerCase() : null,
      items: available.map((choice) {
        return DropdownMenuItem<String>(
          value: keyOf(choice),
          child: Text(
            choice.label,
            style: const TextStyle(fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: (selected) {
        onChanged(
          selected == null
              ? null
              : available
                    .where((choice) => keyOf(choice) == selected)
                    .firstOrNull,
        );
      },
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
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
      validator: (value) =>
          value == null || value.trim().isEmpty ? 'Required' : null,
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
        suffixIcon: const Icon(
          Icons.calendar_today_outlined,
          size: 16,
          color: Color(0xFF64748B),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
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
