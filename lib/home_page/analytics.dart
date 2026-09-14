import 'package:flutter/material.dart';
import 'package:bazaar_flow/services/api_service.dart';

class AnalyticsView extends StatefulWidget {
  const AnalyticsView({super.key});

  @override
  State<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends State<AnalyticsView> {
  late Future<Map<String, dynamic>?> _analyticsFuture;
  String _selectedAttributionModel = 'FIRST_TOUCH';

  // Scroll Controller & Visibility Flag for Scroll-to-Top Button
  final ScrollController _scrollController = ScrollController();
  bool _showBackToTopButton = false;

  @override
  void initState() {
    super.initState();
    _loadAnalyticsData();

    _scrollController.addListener(() {
      bool show = _scrollController.offset > 100;
      if (show != _showBackToTopButton) {
        setState(() {
          _showBackToTopButton = show;
        });
      }
    });
  }

  void _loadAnalyticsData() {
    _analyticsFuture = ApiService.getAnalytics();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _analyticsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(40.0),
                child: CircularProgressIndicator(color: Color(0xFF0D9488)),
              ),
            );
          }

          bool hasError = snapshot.hasError || snapshot.data == null || snapshot.data!['success'] != true;

          // Extract data map safely with defaults
          final Map<String, dynamic> resData = hasError ? {} : (snapshot.data!['data'] ?? {});

          final int visitors = resData['visitors'] ?? 0;
          final int sessions = resData['sessions'] ?? 0;
          final int formViews = resData['formViews'] ?? 0;
          final int formStarts = resData['formStarts'] ?? 0;
          final int formSubmissions = resData['formSubmissions'] ?? 0;
          final num conversionRate = resData['conversionRate'] ?? 0;
          final num bounceRate = resData['bounceRate'] ?? 0;

          final String attributionModel = resData['attributionModel'] ?? 'FIRST_TOUCH';
          final List modelsList = resData['attributionModels'] ?? ['FIRST_TOUCH'];
          final List attributionSources = resData['attributionSources'] ?? [];

          final Map<String, dynamic> leadQuality = resData['leadQuality'] ?? {
            'total': 0,
            'valid': 0,
            'qualified': 0,
            'hot': 0,
            'sales': 0,
          };

          // Sync local dropdown state if server provides it
          if (modelsList.contains(attributionModel) && !_selectedAttributionModel.contains(attributionModel)) {
            _selectedAttributionModel = attributionModel;
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _loadAnalyticsData();
              });
            },
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- 1. Top Section Header ---
                  Row(
                    children: const [
                      Icon(Icons.show_chart_rounded, size: 14, color: Color(0xFF0D9488)),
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
                    'Landing Page Analytics',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Understand visitor behavior from first view to submitted lead.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 14),

                  // --- Error Notification Banner (if failed) ---
                  if (hasError) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFFEE2E2)),
                      ),
                      child: const Text(
                        'Unable to load analytics data from server',
                        style: TextStyle(color: Color(0xFFEF4444), fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // --- 2. Top Metrics Grid ---
                  Row(
                    children: [
                      Expanded(child: _metricCard('Visitors', '$visitors', Icons.people_outline_rounded, const Color(0xFF0D9488))),
                      const SizedBox(width: 10),
                      Expanded(child: _metricCard('Unique Visitors', '$visitors', Icons.group_outlined, const Color(0xFF0D9488))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _metricCard('Sessions', '$sessions', Icons.show_chart_rounded, const Color(0xFF0D9488))),
                      const SizedBox(width: 10),
                      Expanded(child: _metricCard('Form Views', '$formViews', Icons.visibility_outlined, const Color(0xFF0D9488))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _metricCard('Form Starts', '$formStarts', Icons.ads_click_rounded, const Color(0xFF0D9488))),
                      const SizedBox(width: 10),
                      Expanded(child: _metricCard('Form Submissions', '$formSubmissions', Icons.send_rounded, const Color(0xFF0D9488))),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // --- 3. Attribution Model Card ---
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Attribution model',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Choose how visitor sources receive credit.',
                                    style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: modelsList.contains(_selectedAttributionModel) ? _selectedAttributionModel : modelsList.first,
                                  items: modelsList.map((e) {
                                    return DropdownMenuItem(value: e.toString(), child: Text(e.toString(), style: const TextStyle(fontSize: 11)));
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _selectedAttributionModel = val);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Source credit breakdown',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 4),
                        attributionSources.isEmpty
                            ? const Text(
                          'No attribution data recorded yet.',
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        )
                            : Column(
                          children: attributionSources.map((src) {
                            return ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(src['source'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
                              trailing: Text('${src['visitors']} visitors', style: const TextStyle(color: Color(0xFF0D9488), fontWeight: FontWeight.w600)),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Available models',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'First Touch and Last Touch are active. Linear, Position Based, Time Decay, and Campaign Specific are supported.',
                                style: TextStyle(fontSize: 11, color: Color(0xFF64748B), height: 1.35),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // --- 4. Lead Quality Section ---
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Lead quality',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Measure useful leads, not only acquisition volume.',
                                    style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE6FFFA),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Quality funnel',
                                style: TextStyle(color: Color(0xFF0D9488), fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 68,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            children: [
                              _qualitySubTile('Total Leads', '${leadQuality['total'] ?? 0}', Colors.black87),
                              _qualitySubTile('Valid Leads', '${leadQuality['valid'] ?? 0}', const Color(0xFF2563EB)),
                              _qualitySubTile('Qualified', '${leadQuality['qualified'] ?? 0}', const Color(0xFF0D9488)),
                              _qualitySubTile('Hot', '${leadQuality['hot'] ?? 0}', const Color(0xFFF97316)),
                              _qualitySubTile('Sales', '${leadQuality['sales'] ?? 0}', const Color(0xFF10B981)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // --- 5. Conversion Health Card ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Conversion health',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE6FFFA),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Conversion Rate', style: TextStyle(fontSize: 11, color: Color(0xFF0D9488))),
                                    const SizedBox(height: 4),
                                    Text('$conversionRate%', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0D9488))),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF7ED),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Bounce Rate', style: TextStyle(fontSize: 11, color: Color(0xFFEA580C))),
                                    const SizedBox(height: 4),
                                    Text('$bounceRate%', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFEA580C))),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // --- 6. Traffic Source Card ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Traffic Source Overview',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 10),
                        attributionSources.isEmpty
                            ? const Text(
                          'No traffic data recorded yet.',
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        )
                            : Column(
                          children: attributionSources.map((src) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(src['source'] ?? 'Direct', style: const TextStyle(fontSize: 13, color: Color(0xFF334155))),
                                Text('${src['visitors']} visits', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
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

  Widget _metricCard(String label, String value, IconData icon, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(14),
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
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
        ],
      ),
    );
  }

  Widget _qualitySubTile(String label, String value, Color indicatorColor) {
    return Container(
      width: 105,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: indicatorColor),
          ),
        ],
      ),
    );
  }
}