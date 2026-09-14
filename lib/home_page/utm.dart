import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class UTMView extends StatefulWidget {
  const UTMView({super.key});

  @override
  State<UTMView> createState() => _UTMViewState();
}

class _UTMViewState extends State<UTMView> {
  final _urlController = TextEditingController(text: 'https://nyxora.com/product');
  final _sourceController = TextEditingController(text: 'google');
  final _mediumController = TextEditingController(text: 'cpc');
  final _campaignController = TextEditingController(text: 'q4_demand_gen');
  final _termController = TextEditingController();
  final _contentController = TextEditingController();

  // Scroll Controller for Scroll-to-Top feature
  final ScrollController _scrollController = ScrollController();
  bool _showBackToTopButton = false;

  final List<String> _sourcePresets = [
    'google',
    'facebook',
    'instagram',
    'linkedin',
    'twitter',
    'newsletter',
    'youtube',
    'bing',
  ];

  final List<String> _mediumPresets = [
    'cpc',
    'paid_social',
    'email',
    'organic_social',
    'referral',
    'banner',
    'affiliate',
  ];

  final List<String> _campaignPresets = [
    'q4_demand_gen',
    'brand_awareness',
    'black_friday_2026',
    'product_launch',
    'retargeting_leads',
  ];

  String _generatedUrl = '';

  @override
  void initState() {
    super.initState();
    _buildGeneratedUrl();

    _urlController.addListener(_buildGeneratedUrl);
    _sourceController.addListener(_buildGeneratedUrl);
    _mediumController.addListener(_buildGeneratedUrl);
    _campaignController.addListener(_buildGeneratedUrl);
    _termController.addListener(_buildGeneratedUrl);
    _contentController.addListener(_buildGeneratedUrl);

    // Listen to scroll position
    _scrollController.addListener(() {
      final show = _scrollController.offset > 100;
      if (show != _showBackToTopButton) {
        setState(() {
          _showBackToTopButton = show;
        });
      }
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    _sourceController.dispose();
    _mediumController.dispose();
    _campaignController.dispose();
    _termController.dispose();
    _contentController.dispose();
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

  void _buildGeneratedUrl() {
    final base = _urlController.text.trim();
    if (base.isEmpty) {
      setState(() => _generatedUrl = '');
      return;
    }

    final params = <String, String>{};
    if (_sourceController.text.trim().isNotEmpty) {
      params['utm_source'] = _sourceController.text.trim();
    }
    if (_mediumController.text.trim().isNotEmpty) {
      params['utm_medium'] = _mediumController.text.trim();
    }
    if (_campaignController.text.trim().isNotEmpty) {
      params['utm_campaign'] = _campaignController.text.trim();
    }
    if (_termController.text.trim().isNotEmpty) {
      params['utm_term'] = _termController.text.trim();
    }
    if (_contentController.text.trim().isNotEmpty) {
      params['utm_content'] = _contentController.text.trim();
    }

    if (params.isEmpty) {
      setState(() => _generatedUrl = base);
      return;
    }

    final queryString = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');

    final separator = base.contains('?') ? '&' : '?';
    setState(() {
      _generatedUrl = '$base$separator$queryString';
    });
  }

  void _copyToClipboard() {
    if (_generatedUrl.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _generatedUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('UTM link copied to clipboard!'),
        backgroundColor: Color(0xFF0F3966),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _resetForm() {
    setState(() {
      _urlController.text = 'https://nyxora.com';
      _sourceController.clear();
      _mediumController.clear();
      _campaignController.clear();
      _termController.clear();
      _contentController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    const navyColor = Color(0xFF0F3966);
    const tealColor = Color(0xFF0D9488);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        controller: _scrollController, // Attached scroll controller here
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'TRACKING PARAMETERS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                        color: tealColor,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'UTM Link Generator',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: _resetForm,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Reset', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF64748B),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: navyColor,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: navyColor.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.link_rounded, color: Color(0xFF2DD4BF), size: 18),
                          SizedBox(width: 6),
                          Text(
                            'Generated Destination URL',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: _copyToClipboard,
                        icon: const Icon(Icons.copy_rounded, color: Color(0xFF2DD4BF), size: 18),
                        tooltip: 'Copy Link',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                    ),
                    child: Text(
                      _generatedUrl.isEmpty ? 'Fill inputs to preview link' : _generatedUrl,
                      style: const TextStyle(
                        color: Color(0xFFE2E8F0),
                        fontSize: 12,
                        fontFamily: 'monospace',
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Website URL (Destination)', isRequired: true),
                  _buildSimpleTextField(
                    controller: _urlController,
                    hint: 'https://example.com/landing-page',
                    icon: Icons.language_rounded,
                  ),
                  const SizedBox(height: 18),

                  _fieldLabel('Campaign Source (utm_source)', isRequired: true),
                  _buildHybridInput(
                    controller: _sourceController,
                    hint: 'Type or pick source (e.g. google)',
                    presets: _sourcePresets,
                  ),
                  const SizedBox(height: 18),

                  _fieldLabel('Campaign Medium (utm_medium)', isRequired: true),
                  _buildHybridInput(
                    controller: _mediumController,
                    hint: 'Type or pick medium (e.g. cpc)',
                    presets: _mediumPresets,
                  ),
                  const SizedBox(height: 18),

                  _fieldLabel('Campaign Name (utm_campaign)', isRequired: true),
                  _buildHybridInput(
                    controller: _campaignController,
                    hint: 'Type or pick campaign (e.g. spring_sale)',
                    presets: _campaignPresets,
                  ),
                  const SizedBox(height: 18),

                  _fieldLabel('Campaign Term (utm_term)', isRequired: false),
                  _buildSimpleTextField(
                    controller: _termController,
                    hint: 'Identify paid search keywords (optional)',
                    icon: Icons.search_rounded,
                  ),
                  const SizedBox(height: 18),

                  _fieldLabel('Campaign Content (utm_content)', isRequired: false),
                  _buildSimpleTextField(
                    controller: _contentController,
                    hint: 'Use for A/B tests or creative tags (optional)',
                    icon: Icons.featured_play_list_outlined,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      // ChatGPT style Scroll-to-Top Floating Action Button
      floatingActionButton: _showBackToTopButton
          ? FloatingActionButton(
        mini: true,
        backgroundColor: const Color(0xFF005F60),
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: _scrollToTop,
        child: const Icon(Icons.arrow_upward_rounded, size: 20),
      )
          : null,
    );
  }

  Widget _fieldLabel(String label, {required bool isRequired}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          if (isRequired)
            const Text(
              ' *',
              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
            ),
        ],
      ),
    );
  }

  Widget _buildHybridInput({
    required TextEditingController controller,
    required String hint,
    required List<String> presets,
  }) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: controller,
            style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                borderSide: const BorderSide(color: Color(0xFF0D9488), width: 1.5),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: PopupMenuButton<String>(
            tooltip: 'Select Preset',
            icon: const Icon(Icons.arrow_drop_down_circle_outlined, color: Color(0xFF475569), size: 20),
            onSelected: (val) {
              setState(() {
                controller.text = val;
              });
            },
            itemBuilder: (context) => presets.map((preset) {
              return PopupMenuItem(
                value: preset,
                child: Text(preset, style: const TextStyle(fontSize: 13)),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSimpleTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
        prefixIcon: Icon(icon, size: 18, color: const Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
          borderSide: const BorderSide(color: Color(0xFF0D9488), width: 1.5),
        ),
      ),
    );
  }
}