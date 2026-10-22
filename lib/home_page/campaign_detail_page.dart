import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';

int _readInt(dynamic value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;

double _readDouble(dynamic value) => value is num
    ? value.toDouble()
    : double.tryParse(value?.toString() ?? '') ?? 0;

class CampaignAd {
  final int id;
  final String name;
  final String creativeUrl;
  final String status;
  final double spend;
  final int impressions;
  final int clicks;
  final int leads;
  final int conversions;
  final double revenue;

  const CampaignAd({
    required this.id,
    required this.name,
    required this.creativeUrl,
    required this.status,
    required this.spend,
    required this.impressions,
    required this.clicks,
    required this.leads,
    required this.conversions,
    required this.revenue,
  });

  factory CampaignAd.fromJson(Map<String, dynamic> json) => CampaignAd(
    id: _readInt(json['id']),
    name: json['name']?.toString() ?? '',
    creativeUrl: json['creativeUrl']?.toString() ?? '',
    status: json['status']?.toString() ?? 'ACTIVE',
    spend: _readDouble(json['spend']),
    impressions: _readInt(json['impressions']),
    clicks: _readInt(json['clicks']),
    leads: _readInt(json['leads']),
    conversions: _readInt(json['conversions']),
    revenue: _readDouble(json['revenue']),
  );
}

class CampaignAdSet {
  final int id;
  final String name;
  final double dailyBudget;
  final String status;
  final List<CampaignAd> ads;
  final String audience;
  final List<String> platforms;
  final String adName;
  final String adCopy;
  final String destinationUrl;

  const CampaignAdSet({
    this.id = 0,
    required this.name,
    required this.dailyBudget,
    this.status = 'ACTIVE',
    this.ads = const [],
    required this.audience,
    required this.platforms,
    required this.adName,
    required this.adCopy,
    required this.destinationUrl,
  });

  factory CampaignAdSet.fromJson(
    Map<String, dynamic> json, {
    List<CampaignAd> ads = const [],
  }) => CampaignAdSet(
    id: _readInt(json['id']),
    name: json['name']?.toString() ?? '',
    dailyBudget: _readDouble(json['budget']),
    status: json['status']?.toString() ?? 'ACTIVE',
    ads: ads,
    audience: '',
    platforms: const [],
    adName: '',
    adCopy: '',
    destinationUrl: '',
  );
}

class CampaignDetailPage extends StatefulWidget {
  final int campaignId;
  final String campaignName;
  final String campaignCode;
  final String status;
  final String objective;
  final String channel;
  final double allocatedBudget;
  final String startDate;
  final String endDate;
  final String region;
  final List<CampaignAdSet> adSets;
  final ValueChanged<List<CampaignAdSet>> onAdSetsChanged;

  const CampaignDetailPage({
    super.key,
    required this.campaignId,
    required this.campaignName,
    required this.campaignCode,
    required this.status,
    required this.objective,
    required this.channel,
    required this.allocatedBudget,
    required this.startDate,
    required this.endDate,
    required this.region,
    required this.adSets,
    required this.onAdSetsChanged,
  });

  @override
  State<CampaignDetailPage> createState() => _CampaignDetailPageState();
}

class _CampaignDetailPageState extends State<CampaignDetailPage> {
  late List<CampaignAdSet> _adSets;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _adSets = const [];
    _loadAdSets();
  }

  Future<void> _addAdSet() async {
    final adSet = await showModalBottomSheet<CampaignAdSet>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddAdSetSheet(),
    );

    if (adSet == null || !mounted) return;
    try {
      final response = await ApiService.createCampaignAdSet(
        campaignId: widget.campaignId,
        name: adSet.name,
        budget: adSet.dailyBudget,
      );
      if (!mounted) return;
      if (response?['success'] != true) {
        _showMessage(
          response?['message']?.toString() ?? 'Could not create ad set.',
        );
        return;
      }
      final rawCreated = response?['data'];
      final adSetId = _readInt(
        rawCreated is Map ? rawCreated['id'] : response?['id'],
      );
      if (adSet.adName.trim().isNotEmpty && adSetId <= 0) {
        await _loadAdSets();
        if (mounted) {
          _showMessage(
            'Ad set was created, but the API did not return its ID for the ad.',
          );
        }
        return;
      }
      if (adSetId > 0 && adSet.adName.trim().isNotEmpty) {
        final adResponse = await ApiService.createCampaignAd(
          adSetId: adSetId,
          name: adSet.adName,
          creativeUrl: adSet.destinationUrl,
        );
        if (!mounted) return;
        if (adResponse?['success'] != true) {
          await _loadAdSets();
          _showMessage(
            adResponse?['message']?.toString() ??
                'Ad set created, but its ad could not be created.',
          );
          return;
        }
      }
      await _loadAdSets();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${adSet.name} added to ${widget.campaignName}'),
          backgroundColor: const Color(0xFF0D9488),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (mounted) _showMessage('Could not create ad set: $error');
    }
  }

  int _readInt(dynamic value) =>
      value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;

  List<dynamic> _responseList(dynamic response) {
    if (response is List) return response;
    if (response is Map) {
      final data = response['data'];
      if (data is List) return data;
      if (data is Map) {
        for (final key in const ['items', 'adSets', 'ads', 'records']) {
          if (data[key] is List) return data[key] as List<dynamic>;
        }
      }
    }
    return const [];
  }

  Future<void> _loadAdSets() async {
    if (widget.campaignId <= 0) {
      setState(() {
        _isLoading = false;
        _loadError = 'This campaign has no valid API ID.';
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final response = await ApiService.getCampaignAdSets(widget.campaignId);
      if (!mounted) return;
      if (response?['success'] != true) {
        setState(() {
          _isLoading = false;
          _loadError =
              response?['message']?.toString() ?? 'Could not load ad sets.';
        });
        return;
      }
      final rawAdSets = _responseList(response);
      final loaded = <CampaignAdSet>[];
      for (final raw in rawAdSets.whereType<Map>()) {
        final adSetMap = Map<String, dynamic>.from(raw);
        final adResponse = await ApiService.getCampaignAds(
          adSetId: _readInt(adSetMap['id']),
        );
        if (adResponse?['success'] != true) {
          throw StateError(
            adResponse?['message']?.toString() ??
                'Could not load ads for ${adSetMap['name']}.',
          );
        }
        final ads = _responseList(adResponse)
            .whereType<Map>()
            .map((ad) => CampaignAd.fromJson(Map<String, dynamic>.from(ad)))
            .toList();
        loaded.add(CampaignAdSet.fromJson(adSetMap, ads: ads));
      }
      if (!mounted) return;
      setState(() {
        _adSets = loaded;
        _isLoading = false;
      });
      widget.onAdSetsChanged(loaded);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Could not load ad sets: $error';
      });
    }
  }

  Future<void> _addAd(int adSetId) async {
    final ad = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _AddAdDialog(),
    );
    if (ad == null || !mounted) return;
    try {
      final response = await ApiService.createCampaignAd(
        adSetId: adSetId,
        name: ad['name']!,
        creativeUrl: ad['creativeUrl']!,
      );
      if (!mounted) return;
      if (response?['success'] == true) {
        await _loadAdSets();
      } else {
        _showMessage(
          response?['message']?.toString() ?? 'Could not create ad.',
        );
      }
    } catch (error) {
      if (mounted) _showMessage('Could not create ad: $error');
    }
  }

  Future<void> _deleteAdSet(CampaignAdSet adSet) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete ad set?'),
        content: Text('Delete ${adSet.name} and all its ads?'),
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
      final response = await ApiService.deleteCampaignAdSet(adSet.id);
      if (!mounted) return;
      if (response?['success'] == true) {
        await _loadAdSets();
      } else {
        _showMessage(
          response?['message']?.toString() ?? 'Could not delete ad set.',
        );
      }
    } catch (error) {
      if (mounted) _showMessage('Could not delete ad set: $error');
    }
  }

  Future<void> _deleteAd(CampaignAd ad) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete ad?'),
        content: Text('Delete ${ad.name} and its performance history?'),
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
      final response = await ApiService.deleteCampaignAd(ad.id);
      if (!mounted) return;
      if (response?['success'] == true) {
        await _loadAdSets();
      } else {
        _showMessage(
          response?['message']?.toString() ?? 'Could not delete ad.',
        );
      }
    } catch (error) {
      if (mounted) _showMessage('Could not delete ad: $error');
    }
  }

  Future<void> _editAdMetrics(CampaignAd ad) async {
    final metrics = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _AdMetricsDialog(
        ad: ad,
        title: 'Update ad totals',
        includeDate: false,
      ),
    );
    if (metrics == null || !mounted) return;
    try {
      final response = await ApiService.updateCampaignAdMetrics(
        id: ad.id,
        spend: metrics['spend'] as double,
        impressions: metrics['impressions'] as int,
        clicks: metrics['clicks'] as int,
        leads: metrics['leads'] as int,
        conversions: metrics['conversions'] as int,
        revenue: metrics['revenue'] as double,
      );
      if (!mounted) return;
      if (response?['success'] == true) {
        await _loadAdSets();
      } else {
        _showMessage(
          response?['message']?.toString() ?? 'Could not update ad metrics.',
        );
      }
    } catch (error) {
      if (mounted) _showMessage('Could not update ad metrics: $error');
    }
  }

  Future<void> _openAdPerformance(CampaignAd ad) async {
    try {
      final response = await ApiService.getCampaignAdData(ad.id);
      if (!mounted) return;
      if (response?['success'] != true) {
        _showMessage(
          response?['message']?.toString() ?? 'Could not load ad performance.',
        );
        return;
      }
      final entries = _responseList(response);
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => _AdPerformanceSheet(
          ad: ad,
          entries: entries.whereType<Map>().toList(),
          onAddEntry: () => _addPerformanceEntry(ad),
        ),
      );
    } catch (error) {
      if (mounted) _showMessage('Could not load ad performance: $error');
    }
  }

  Future<void> _addPerformanceEntry(CampaignAd ad) async {
    final entry = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _AdMetricsDialog(
        ad: ad,
        title: 'Add daily performance',
        includeDate: true,
      ),
    );
    if (entry == null || !mounted) return;
    try {
      final response = await ApiService.addCampaignAdData(
        adId: ad.id,
        recordedDate: entry['recordedDate'] as DateTime,
        spend: entry['spend'] as double,
        impressions: entry['impressions'] as int,
        clicks: entry['clicks'] as int,
        leads: entry['leads'] as int,
        conversions: entry['conversions'] as int,
        revenue: entry['revenue'] as double,
      );
      if (!mounted) return;
      if (response?['success'] == true) {
        Navigator.of(context).pop();
        await _loadAdSets();
        if (!mounted) return;
        for (final updatedAd in _adSets.expand((adSet) => adSet.ads)) {
          if (updatedAd.id == ad.id) {
            await _openAdPerformance(updatedAd);
            break;
          }
        }
      } else {
        _showMessage(
          response?['message']?.toString() ??
              'Could not save performance entry.',
        );
      }
    } catch (error) {
      if (mounted) _showMessage('Could not save performance entry: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        title: const Text(
          'Campaign details',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildCampaignSummary(),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ad sets',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_adSets.length} ad set${_adSets.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: _addAdSet,
                icon: const Icon(Icons.add, size: 17),
                label: const Text('Add Ad Set'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D9488),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: CircularProgressIndicator(color: Color(0xFF0D9488)),
              ),
            )
          else if (_loadError != null)
            Center(
              child: Column(
                children: [
                  Text(
                    _loadError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF64748B)),
                  ),
                  TextButton(
                    onPressed: _loadAdSets,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          else if (_adSets.isEmpty)
            _buildEmptyAdSets()
          else
            ..._adSets.asMap().entries.map(
              (entry) => _buildAdSetCard(entry.key + 1, entry.value),
            ),
        ],
      ),
    );
  }

  Widget _buildCampaignSummary() {
    final statusColor = widget.status == 'ACTIVE'
        ? const Color(0xFF047857)
        : const Color(0xFF64748B);
    return Container(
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
            children: [
              Expanded(
                child: Text(
                  widget.campaignName,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            '${widget.campaignCode}  •  ${widget.objective}',
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          const Divider(height: 24, color: Color(0xFFF1F5F9)),
          Wrap(
            spacing: 20,
            runSpacing: 14,
            children: [
              _summaryValue(
                'Budget',
                '₹${widget.allocatedBudget.toStringAsFixed(0)}',
              ),
              _summaryValue('Channel', widget.channel),
              _summaryValue('Region', widget.region),
              _summaryValue(
                'Timeline',
                '${widget.startDate} - ${widget.endDate}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryValue(String label, String value) {
    return SizedBox(
      width: 135,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyAdSets() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Column(
        children: [
          Icon(Icons.layers_outlined, size: 38, color: Color(0xFF94A3B8)),
          SizedBox(height: 9),
          Text(
            'No ad sets yet',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF334155),
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Create an ad set, then add ads and their creative URLs.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  Widget _buildAdSetCard(int number, CampaignAdSet adSet) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFCCFBF1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.layers_rounded,
                  size: 18,
                  color: Color(0xFF0D9488),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      adSet.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'Ad set $number  •  ₹${adSet.dailyBudget.toStringAsFixed(0)} budget  •  ${adSet.status}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Delete ad set',
                onPressed: () => _deleteAdSet(adSet),
                icon: const Icon(
                  Icons.delete_outline,
                  color: Color(0xFFDC2626),
                ),
              ),
            ],
          ),
          const Divider(height: 22, color: Color(0xFFF1F5F9)),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Ads',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _addAd(adSet.id),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add ad'),
              ),
            ],
          ),
          if (adSet.ads.isEmpty)
            const Text(
              'No ads in this ad set yet.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            )
          else
            ...adSet.ads.map(
              (ad) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.campaign_outlined,
                  color: Color(0xFF0D9488),
                ),
                title: Text(
                  ad.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'Spend ₹${ad.spend.toStringAsFixed(0)} · ${ad.impressions} impressions · ${ad.clicks} clicks · ${ad.leads} leads · Revenue ₹${ad.revenue.toStringAsFixed(0)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => _openAdPerformance(ad),
                trailing: PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'metrics') _editAdMetrics(ad);
                    if (action == 'performance') _openAdPerformance(ad);
                    if (action == 'delete') _deleteAd(ad);
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'metrics',
                      child: Text('Update totals'),
                    ),
                    PopupMenuItem(
                      value: 'performance',
                      child: Text('Performance history'),
                    ),
                    PopupMenuItem(value: 'delete', child: Text('Delete ad')),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AddAdSetSheet extends StatefulWidget {
  const _AddAdSetSheet();

  @override
  State<_AddAdSetSheet> createState() => _AddAdSetSheetState();
}

class _AddAdSetSheetState extends State<_AddAdSetSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _budgetController = TextEditingController();
  final _adNameController = TextEditingController();
  final _urlController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _budgetController.dispose();
    _adNameController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      CampaignAdSet(
        name: _nameController.text.trim(),
        dailyBudget: double.parse(_budgetController.text.trim()),
        audience: '',
        platforms: const [],
        adName: _adNameController.text.trim(),
        adCopy: '',
        destinationUrl: _urlController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.9,
        decoration: const BoxDecoration(
          color: Color(0xFFF8FAFC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Create Ad Set',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Create an ad set and its first ad.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  children: [
                    _field(
                      controller: _nameController,
                      label: 'Ad set name',
                      hint: 'e.g. North India - Retargeting',
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter an ad set name'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    _field(
                      controller: _budgetController,
                      label: 'Budget (₹)',
                      hint: 'e.g. 2500',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        final budget = double.tryParse(value?.trim() ?? '');
                        return budget == null || budget <= 0
                            ? 'Enter a budget greater than zero'
                            : null;
                      },
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'First ad',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _field(
                      controller: _adNameController,
                      label: 'Ad name (optional)',
                      hint: 'e.g. ERP Demo - Video',
                    ),
                    const SizedBox(height: 14),
                    _field(
                      controller: _urlController,
                      label: 'Creative URL (optional)',
                      hint: 'https://example.com/creative',
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 14),
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Create Ad Set'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D9488),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF0D9488), width: 1.5),
        ),
      ),
    );
  }
}

class _AddAdDialog extends StatefulWidget {
  const _AddAdDialog();

  @override
  State<_AddAdDialog> createState() => _AddAdDialogState();
}

class _AddAdDialogState extends State<_AddAdDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _creativeUrlController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _creativeUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create ad'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Ad name'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter an ad name'
                  : null,
            ),
            TextFormField(
              controller: _creativeUrlController,
              decoration: const InputDecoration(
                labelText: 'Creative URL (optional)',
              ),
              keyboardType: TextInputType.url,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, {
              'name': _nameController.text.trim(),
              'creativeUrl': _creativeUrlController.text.trim(),
            });
          },
          child: const Text('Create ad'),
        ),
      ],
    );
  }
}

class _AdMetricsDialog extends StatefulWidget {
  final CampaignAd ad;
  final String title;
  final bool includeDate;

  const _AdMetricsDialog({
    required this.ad,
    required this.title,
    required this.includeDate,
  });

  @override
  State<_AdMetricsDialog> createState() => _AdMetricsDialogState();
}

class _AdMetricsDialogState extends State<_AdMetricsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _spend;
  late final TextEditingController _impressions;
  late final TextEditingController _clicks;
  late final TextEditingController _leads;
  late final TextEditingController _conversions;
  late final TextEditingController _revenue;
  late DateTime _recordedDate;

  @override
  void initState() {
    super.initState();
    _spend = TextEditingController(text: widget.ad.spend.toString());
    _impressions = TextEditingController(
      text: widget.ad.impressions.toString(),
    );
    _clicks = TextEditingController(text: widget.ad.clicks.toString());
    _leads = TextEditingController(text: widget.ad.leads.toString());
    _conversions = TextEditingController(
      text: widget.ad.conversions.toString(),
    );
    _revenue = TextEditingController(text: widget.ad.revenue.toString());
    final now = DateTime.now();
    _recordedDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _spend.dispose();
    _impressions.dispose();
    _clicks.dispose();
    _leads.dispose();
    _conversions.dispose();
    _revenue.dispose();
    super.dispose();
  }

  Widget _numberField(
    String label,
    TextEditingController controller, {
    bool integer = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        final parsed = integer
            ? int.tryParse(value?.trim() ?? '')
            : double.tryParse(value?.trim() ?? '');
        if (parsed == null || parsed < 0) return 'Enter a non-negative value';
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.includeDate)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Recorded date'),
                    subtitle: Text(
                      '${_recordedDate.year}-${_recordedDate.month.toString().padLeft(2, '0')}-${_recordedDate.day.toString().padLeft(2, '0')}',
                    ),
                    trailing: const Icon(Icons.calendar_today_outlined),
                    onTap: () async {
                      final selected = await showDatePicker(
                        context: context,
                        initialDate: _recordedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (selected != null) {
                        setState(
                          () => _recordedDate = DateTime(
                            selected.year,
                            selected.month,
                            selected.day,
                          ),
                        );
                      }
                    },
                  ),
                _numberField('Spend', _spend),
                _numberField('Impressions', _impressions, integer: true),
                _numberField('Clicks', _clicks, integer: true),
                _numberField('Leads', _leads, integer: true),
                _numberField('Conversions', _conversions, integer: true),
                _numberField('Revenue', _revenue),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, {
              if (widget.includeDate) 'recordedDate': _recordedDate,
              'spend': double.parse(_spend.text),
              'impressions': int.parse(_impressions.text),
              'clicks': int.parse(_clicks.text),
              'leads': int.parse(_leads.text),
              'conversions': int.parse(_conversions.text),
              'revenue': double.parse(_revenue.text),
            });
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _AdPerformanceSheet extends StatelessWidget {
  final CampaignAd ad;
  final List<Map> entries;
  final VoidCallback onAddEntry;

  const _AdPerformanceSheet({
    required this.ad,
    required this.entries,
    required this.onAddEntry,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.7,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFFF8FAFC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${ad.name} performance',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Spend ₹${ad.spend.toStringAsFixed(0)} · ${ad.impressions} impressions · ${ad.clicks} clicks · ${ad.leads} leads · ${ad.conversions} conversions · Revenue ₹${ad.revenue.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: onAddEntry,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add daily entry'),
              ),
            ),
            const Divider(),
            Expanded(
              child: entries.isEmpty
                  ? const Center(child: Text('No performance history yet.'))
                  : ListView.builder(
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            entry['recordedDate']?.toString() ??
                                entry['date']?.toString() ??
                                'Performance entry',
                          ),
                          subtitle: Text(
                            'Spend ${entry['spend'] ?? 0} · Impressions ${entry['impressions'] ?? 0} · Clicks ${entry['clicks'] ?? 0} · Leads ${entry['leads'] ?? 0} · Revenue ${entry['revenue'] ?? 0}',
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
