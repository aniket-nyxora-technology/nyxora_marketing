import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/nyxora_models.dart';
import '../../services/nyxora_marketing_api_service.dart';
import 'employee_data_service.dart';

// ─────────────────────────────────────────────────────────────
// DATA MODELS
// ─────────────────────────────────────────────────────────────
enum VisitStatus { pending, checkedIn, captured, submitted }

class LocationVisit {
  final String id;
  final String clientName;
  final String clientAddress;
  final String clientBusiness;
  final String assignedBy;
  final String visitDate;
  final String visitTime;
  VisitStatus status;
  List<CapturedContent> capturedContent;
  String? checkInTime;
  String? checkOutTime;

  LocationVisit({
    required this.id,
    required this.clientName,
    required this.clientAddress,
    required this.clientBusiness,
    required this.assignedBy,
    required this.visitDate,
    required this.visitTime,
    this.status = VisitStatus.pending,
    this.capturedContent = const [],
    this.checkInTime,
    this.checkOutTime,
  });
}

class CapturedContent {
  final String id;
  final String type; // 'photo' | 'video' | 'reel'
  final String caption;
  final List<String> platforms;
  final List<String> tags;
  final String scheduledTime;
  final String previewEmoji;

  CapturedContent({
    required this.id,
    required this.type,
    required this.caption,
    required this.platforms,
    required this.tags,
    required this.scheduledTime,
    required this.previewEmoji,
  });
}

// ─────────────────────────────────────────────────────────────
// MAIN PAGE
// ─────────────────────────────────────────────────────────────
class LocationVisitPage extends StatefulWidget {
  const LocationVisitPage({super.key});

  @override
  State<LocationVisitPage> createState() => _LocationVisitPageState();
}

class _LocationVisitPageState extends State<LocationVisitPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final NyxoraMarketingApiService _marketingApi = NyxoraMarketingApiService();
  final List<LocationVisit> _visits = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadVisits();
  }

  Future<void> _loadVisits() async {
    try {
      final visits = await _marketingApi.getVisits();
      if (!mounted) return;
      setState(() {
        _visits
          ..clear()
          ..addAll(visits.map(_toLocationVisit));
      });
      await _loadCapturedContent();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Visits could not be loaded: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _loadCapturedContent() async {
    try {
      final contentItems = await _marketingApi.getContentList();
      if (!mounted) return;
      setState(() {
        for (final content in contentItems) {
          final visit = _visits.cast<LocationVisit?>().firstWhere(
            (item) => item?.id == content.notes,
            orElse: () => null,
          );
          if (visit == null) continue;
          final type = content.mediaType ?? 'photo';
          final tags = (content.hashtags ?? '')
              .split(RegExp(r'[\s,#]+'))
              .where((tag) => tag.isNotEmpty)
              .toList();
          visit.capturedContent = [
            ...visit.capturedContent,
            CapturedContent(
              id: content.id,
              type: type,
              caption: content.caption ?? content.title,
              platforms: content.targetPlatforms,
              tags: tags,
              scheduledTime: content.publishedAt ?? content.createdAt,
              previewEmoji: switch (type) {
                'video' => '🎬',
                'reel' => '🎞️',
                _ => '📷',
              },
            ),
          ];
        }
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Captured content could not be loaded: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  LocationVisit _toLocationVisit(FieldVisit visit) {
    final status = visit.status.toUpperCase().replaceAll('-', '_');
    final visitStatus = switch (status) {
      'IN_PROGRESS' || 'CHECKED_IN' => VisitStatus.checkedIn,
      'CAPTURED' => VisitStatus.captured,
      'SUBMITTED' || 'VERIFIED' || 'COMPLETED' => VisitStatus.submitted,
      _ => VisitStatus.pending,
    };
    final date = visit.scheduledDate ?? '';
    return LocationVisit(
      id: visit.id,
      clientName: visit.clientName,
      clientAddress: visit.location,
      clientBusiness: visit.purpose ?? 'Field visit',
      assignedBy: 'Employee Portal',
      visitDate: date.isEmpty ? 'Date not set' : date.split('T').first,
      visitTime: '',
      status: visitStatus,
    );
  }

  Future<bool> _createVisit({
    required String clientName,
    required String business,
    required String address,
  }) async {
    final now = DateTime.now();
    try {
      final visit = await _marketingApi.createVisit(
        FieldVisit(
          id: '',
          clientName: clientName,
          location: address,
          purpose: business,
          scheduledDate: now.toIso8601String(),
        ),
      );
      if (visit.id.isEmpty) {
        throw const FormatException(
          'The server did not return an ID for the created visit.',
        );
      }
      if (!mounted) return false;
      setState(() => _visits.insert(0, _toLocationVisit(visit)));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Visit created for $clientName.'),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return true;
    } catch (error) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Visit could not be created: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<LocationVisit> get _todayVisits => _visits.where((visit) {
    if (visit.visitDate.contains('Today')) return true;
    final scheduledDate = DateTime.tryParse(visit.visitDate);
    final now = DateTime.now();
    return scheduledDate != null &&
        scheduledDate.year == now.year &&
        scheduledDate.month == now.month &&
        scheduledDate.day == now.day;
  }).toList();

  List<LocationVisit> get _pendingVisits =>
      _visits.where((v) => v.status == VisitStatus.pending).toList();

  List<LocationVisit> get _submittedVisits =>
      _visits.where((v) => v.status == VisitStatus.submitted).toList();

  int get _totalCaptured =>
      _visits.fold(0, (sum, v) => sum + v.capturedContent.length);

  int get _totalSubmitted => _submittedVisits.length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3966),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Location Visit & Content',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Client visits & social media content creation',
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add_location_alt_rounded,
              color: Color(0xFF2DD4BF),
            ),
            tooltip: 'New Visit Assignment',
            onPressed: () => _showNewVisitSheet(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF2DD4BF),
          indicatorWeight: 3,
          labelColor: const Color(0xFF2DD4BF),
          unselectedLabelColor: const Color(0xFF64748B),
          labelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
          tabs: const [
            Tab(text: "Today's Visits"),
            Tab(text: 'Pending'),
            Tab(text: 'Submitted'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildStatsBanner(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildVisitList(_visits),
                _buildVisitList(
                  _pendingVisits,
                  emptyMessage: 'No pending visits',
                ),
                _buildVisitList(
                  _submittedVisits,
                  emptyMessage: 'No submitted visits yet',
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF2DD4BF),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.photo_camera_rounded),
        label: const Text(
          'Capture Content',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () {
          final active = _visits
              .where((v) => v.status == VisitStatus.checkedIn)
              .toList();
          if (active.isNotEmpty) {
            _openCaptureSheet(context, active.first);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Check in to a client location first to capture content.',
                ),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Color(0xFF0F3966),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildStatsBanner() {
    return Container(
      color: Colors.white12,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Row(
        children: [
          _buildStat(
            '${_todayVisits.length}',
            "Today's\nVisits",
            Icons.place_rounded,
            const Color(0xFF2DD4BF),
          ),
          _buildStatDivider(),
          _buildStat(
            '${_pendingVisits.length}',
            'Pending\nVisits',
            Icons.access_time_rounded,
            const Color(0xFFFDE047),
          ),
          _buildStatDivider(),
          _buildStat(
            '$_totalCaptured',
            'Content\nCaptured',
            Icons.photo_library_rounded,
            const Color(0xFFC084FC),
          ),
          _buildStatDivider(),
          _buildStat(
            '$_totalSubmitted',
            'Visits\nSubmitted',
            Icons.check_circle_outline_rounded,
            const Color(0xFF6EE7B7),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 9,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() => Container(
    width: 1,
    height: 40,
    color: const Color(0xFF1E3A5F),
    margin: const EdgeInsets.symmetric(horizontal: 4),
  );

  Widget _buildVisitList(
    List<LocationVisit> visits, {
    String emptyMessage = 'No visits',
  }) {
    if (visits.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.location_off_rounded,
              color: Color(0xFF94A3B8),
              size: 52,
            ),
            const SizedBox(height: 12),
            Text(
              emptyMessage,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: visits.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _buildVisitCard(visits[i]),
    );
  }

  Widget _buildVisitCard(LocationVisit visit) {
    final statusInfo = _statusInfo(visit.status);
    final isActive = visit.status == VisitStatus.checkedIn;

    return GestureDetector(
      onTap: () => _openVisitDetailSheet(context, visit),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isActive
                ? const Color(0xFF2DD4BF).withValues(alpha: 0.5)
                : const Color(0xFFE2E8F0),
            width: isActive ? 1.5 : 1,
          ),
          boxShadow: [
            if (isActive)
              BoxShadow(
                color: const Color(0xFF2DD4BF).withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 4),
              )
            else
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: statusInfo.$3.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(statusInfo.$2, color: statusInfo.$3, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                visit.clientName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: statusInfo.$3.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                statusInfo.$1,
                                style: TextStyle(
                                  color: statusInfo.$3,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          visit.clientBusiness,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF2DD4BF),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                children: [
                  _miniInfoRow(
                    Icons.location_on_rounded,
                    visit.clientAddress,
                    const Color(0xFF64748B),
                  ),
                  const SizedBox(height: 4),
                  _miniInfoRow(
                    Icons.schedule_rounded,
                    '${visit.visitDate} at ${visit.visitTime}',
                    const Color(0xFF64748B),
                  ),
                  if (visit.checkInTime != null)
                    _miniInfoRow(
                      Icons.login_rounded,
                      'Checked in at ${visit.checkInTime}${visit.checkOutTime != null ? " • Out: ${visit.checkOutTime}" : ""}',
                      const Color(0xFF10B981),
                    ),
                  _miniInfoRow(
                    Icons.person_outline_rounded,
                    'Assigned by: ${visit.assignedBy}',
                    const Color(0xFF94A3B8),
                  ),
                ],
              ),
            ),
            if (visit.capturedContent.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Text(
                  'CAPTURED CONTENT',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  itemCount: visit.capturedContent.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) =>
                      _buildContentThumbnail(visit.capturedContent[i]),
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                children: [
                  if (visit.status == VisitStatus.pending)
                    Expanded(
                      child: _actionButton(
                        icon: Icons.login_rounded,
                        label: 'Check In',
                        color: const Color(0xFF10B981),
                        onTap: () => _checkIn(visit),
                      ),
                    ),
                  if (visit.status == VisitStatus.checkedIn) ...[
                    Expanded(
                      child: _actionButton(
                        icon: Icons.photo_camera_rounded,
                        label: 'Capture',
                        color: const Color(0xFF2DD4BF),
                        onTap: () => _openCaptureSheet(context, visit),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _actionButton(
                        icon: Icons.send_rounded,
                        label: 'Submit',
                        color: const Color(0xFF3B82F6),
                        onTap: () => _submitVisit(context, visit),
                      ),
                    ),
                  ],
                  if (visit.status == VisitStatus.submitted ||
                      visit.status == VisitStatus.captured)
                    Expanded(
                      child: _actionButton(
                        icon: Icons.visibility_rounded,
                        label: 'View Details',
                        color: const Color(0xFF8B5CF6),
                        onTap: () => _openVisitDetailSheet(context, visit),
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

  Widget _miniInfoRow(IconData icon, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 11, color: color, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentThumbnail(CapturedContent content) {
    final typeColor = content.type == 'reel'
        ? const Color(0xFFEC4899)
        : content.type == 'video'
        ? const Color(0xFFF59E0B)
        : const Color(0xFF2DD4BF);
    final typeIcon = content.type == 'reel'
        ? Icons.video_camera_back_rounded
        : content.type == 'video'
        ? Icons.videocam_rounded
        : Icons.photo_camera_rounded;

    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: typeColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: typeColor.withValues(alpha: 0.3)),
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              content.previewEmoji,
              style: const TextStyle(fontSize: 26),
            ),
          ),
          Positioned(
            bottom: 4,
            right: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: typeColor,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(typeIcon, size: 8, color: Colors.white),
                  const SizedBox(width: 2),
                  Text(
                    content.type.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 7,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  (String, IconData, Color) _statusInfo(VisitStatus s) => switch (s) {
    VisitStatus.pending => (
      'Pending',
      Icons.access_time_rounded,
      const Color(0xFFF59E0B),
    ),
    VisitStatus.checkedIn => (
      'Active',
      Icons.my_location_rounded,
      const Color(0xFF10B981),
    ),
    VisitStatus.captured => (
      'Captured',
      Icons.photo_library_rounded,
      const Color(0xFF8B5CF6),
    ),
    VisitStatus.submitted => (
      'Submitted',
      Icons.check_circle_rounded,
      const Color(0xFF3B82F6),
    ),
  };

  void _checkIn(LocationVisit visit) {
    setState(() {
      visit.status = VisitStatus.checkedIn;
      visit.checkInTime = _currentTime();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '✅ Checked in at ${visit.clientName} — ${visit.checkInTime}',
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submitVisit(BuildContext context, LocationVisit visit) async {
    if (visit.capturedContent.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            '⚠️ Please capture at least one photo or video before submitting.',
          ),
          backgroundColor: Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.send_rounded, color: Color(0xFF3B82F6), size: 22),
            SizedBox(width: 8),
            Text(
              'Submit Visit?',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          'Submit visit to ${visit.clientName} with ${visit.capturedContent.length} piece(s) of content for social media publishing?',
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 13,
            height: 1.4,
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
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              if (visit.id.isEmpty) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'This visit has no server ID and cannot be submitted.',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }
              try {
                final response = await _marketingApi.submitAndVerifyVisit(
                  id: visit.id,
                  status: 'SUBMITTED',
                  outcomeNotes: visit.capturedContent
                      .map((content) => content.caption)
                      .join('\n'),
                  verifiedLocation: visit.clientAddress,
                );
                if (response['success'] == false) {
                  throw StateError(
                    response['message']?.toString() ??
                        'The server rejected this visit.',
                  );
                }
              } catch (error) {
                if (!ctx.mounted || !context.mounted) return;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Visit could not be submitted: $error'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }
              if (!ctx.mounted || !context.mounted) return;
              Navigator.pop(ctx);
              setState(() {
                visit.status = VisitStatus.submitted;
                visit.checkOutTime = _currentTime();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Visit submitted with ${visit.capturedContent.length} content item(s).',
                  ),
                  backgroundColor: const Color(0xFF3B82F6),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text(
              'Submit',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  String _currentTime() {
    final now = DateTime.now();
    final h = now.hour > 12 ? now.hour - 12 : now.hour;
    final m = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  // ─────────────────────────────────────────────────────────
  // CAPTURE CONTENT SHEET
  // ─────────────────────────────────────────────────────────
  void _openCaptureSheet(BuildContext context, LocationVisit visit) {
    String selectedType = 'photo';
    final captionCtrl = TextEditingController();
    final tagCtrl = TextEditingController();
    final List<String> selectedPlatforms = ['Instagram'];
    final List<String> addedTags = [];
    bool hasMedia = false;
    String mediaLabel = '';
    String mediaEmoji = '';
    String? mediaPath;

    final allPlatforms = [
      'Instagram',
      'Facebook',
      'WhatsApp',
      'YouTube',
      'Twitter/X',
      'LinkedIn',
    ];
    final platformIcons = {
      'Instagram': (Icons.camera_alt_rounded, const Color(0xFFE1306C)),
      'Facebook': (Icons.facebook_rounded, const Color(0xFF1877F2)),
      'WhatsApp': (Icons.chat_rounded, const Color(0xFF25D366)),
      'YouTube': (Icons.smart_display_rounded, const Color(0xFFFF0000)),
      'Twitter/X': (Icons.alternate_email_rounded, const Color(0xFF1DA1F2)),
      'LinkedIn': (Icons.work_rounded, const Color(0xFF0A66C2)),
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            // Helper function to handle media picking based on content type & source
            Future<void> handleMediaSelection(String source) async {
              final picker = ImagePicker();
              XFile? file;
              String emoji = '📷';
              String label = '';

              try {
                if (selectedType == 'photo') {
                  if (source == 'camera') {
                    file = await picker.pickImage(
                      source: ImageSource.camera,
                      imageQuality: 85,
                    );
                    emoji = '📷';
                    label = 'Camera Photo';
                  } else if (source == 'gallery') {
                    file = await picker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 85,
                    );
                    emoji = '🖼️';
                    label = 'Gallery Photo';
                  }
                } else if (selectedType == 'video') {
                  if (source == 'camera') {
                    file = await picker.pickVideo(source: ImageSource.camera);
                    emoji = '🎬';
                    label = 'Camera Video';
                  } else if (source == 'gallery') {
                    file = await picker.pickVideo(source: ImageSource.gallery);
                    emoji = '🎥';
                    label = 'Gallery Video';
                  }
                } else if (selectedType == 'reel') {
                  // For Reel: Strictly Camera with max duration restriction (e.g., 60 seconds)
                  file = await picker.pickVideo(
                    source: ImageSource.camera,
                    maxDuration: const Duration(seconds: 60),
                  );
                  emoji = '🎞️';
                  label = 'Reel Video (Max 60s)';
                }

                if (file != null) {
                  setSheet(() {
                    hasMedia = true;
                    mediaEmoji = emoji;
                    mediaLabel = '$label  •  ${file!.name}';
                    mediaPath = file.path;
                  });
                }
              } catch (e) {
                debugPrint('Media pick error: $e');
              }
            }

            return Container(
              height: MediaQuery.of(ctx).size.height * 0.92,
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Stack(
                children: [
                  Column(
                    children: [
                      const SizedBox(height: 10),
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2DD4BF)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.photo_camera_rounded,
                                color: Color(0xFF2DD4BF),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Capture Content',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  Text(
                                    'For ${visit.clientBusiness}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF2DD4BF),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Color(0xFF64748B),
                              ),
                              onPressed: () => Navigator.pop(ctx),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 20, color: Color(0xFFE2E8F0)),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _SectionLabel('Content Type'),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _typeChip(
                                    'Photo',
                                    'photo',
                                    Icons.photo_camera_rounded,
                                    const Color(0xFF2DD4BF),
                                    selectedType,
                                    (v) => setSheet(() {
                                      selectedType = v;
                                      hasMedia = false;
                                      mediaPath = null;
                                      mediaLabel = '';
                                      mediaEmoji = '';
                                    }),
                                  ),
                                  const SizedBox(width: 8),
                                  _typeChip(
                                    'Video',
                                    'video',
                                    Icons.videocam_rounded,
                                    const Color(0xFFF59E0B),
                                    selectedType,
                                    (v) => setSheet(() {
                                      selectedType = v;
                                      hasMedia = false;
                                      mediaPath = null;
                                      mediaLabel = '';
                                      mediaEmoji = '';
                                    }),
                                  ),
                                  const SizedBox(width: 8),
                                  _typeChip(
                                    'Reel',
                                    'reel',
                                    Icons.video_camera_back_rounded,
                                    const Color(0xFFEC4899),
                                    selectedType,
                                    (v) => setSheet(() {
                                      selectedType = v;
                                      hasMedia = false;
                                      mediaPath = null;
                                      mediaLabel = '';
                                      mediaEmoji = '';
                                    }),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              const _SectionLabel('Media File'),
                              const SizedBox(height: 8),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                height: 140,
                                decoration: BoxDecoration(
                                  color: hasMedia
                                      ? const Color(0xFF0F3966)
                                            .withValues(alpha: 0.05)
                                      : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: hasMedia
                                        ? const Color(0xFF2DD4BF)
                                        : const Color(0xFFE2E8F0),
                                    width: hasMedia ? 1.5 : 1,
                                  ),
                                ),
                                child: hasMedia
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const SizedBox(width: 16),
                                          Text(
                                            mediaEmoji,
                                            style: const TextStyle(
                                              fontSize: 44,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 3,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFF2DD4BF,
                                                    ).withValues(alpha: 0.12),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
                                                  ),
                                                  child: const Text(
                                                    '✅ MEDIA READY',
                                                    style: TextStyle(
                                                      color: Color(0xFF2DD4BF),
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  mediaLabel,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Color(0xFF0F172A),
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                GestureDetector(
                                                  onTap: () => setSheet(() {
                                                    hasMedia = false;
                                                    mediaLabel = '';
                                                    mediaEmoji = '';
                                                  }),
                                                  child: const Text(
                                                    'Remove',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: Color(0xFFEF4444),
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                        ],
                                      )
                                    : const Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.perm_media_rounded,
                                              color: Color(0xFFCBD5E1),
                                              size: 34,
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'No media selected yet',
                                              style: TextStyle(
                                                color: Color(0xFF94A3B8),
                                                fontSize: 13,
                                              ),
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              'Tap the bottom-right camera button to add media ↘',
                                              style: TextStyle(
                                                color: Color(0xFFCBD5E1),
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                              ),
                              const SizedBox(height: 20),
                              const _SectionLabel('Post To Platforms'),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: allPlatforms.map((p) {
                                  final selected = selectedPlatforms.contains(
                                    p,
                                  );
                                  final info = platformIcons[p]!;
                                  return GestureDetector(
                                    onTap: () => setSheet(() {
                                      if (selected) {
                                        selectedPlatforms.remove(p);
                                      } else {
                                        selectedPlatforms.add(p);
                                      }
                                    }),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? info.$2.withValues(alpha: 0.12)
                                            : const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: selected
                                              ? info.$2
                                              : const Color(0xFFE2E8F0),
                                          width: selected ? 1.5 : 1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            info.$1,
                                            size: 14,
                                            color: selected
                                                ? info.$2
                                                : const Color(0xFF94A3B8),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            p,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: selected
                                                  ? info.$2
                                                  : const Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 20),
                              const _SectionLabel('Caption / Post Text'),
                              const SizedBox(height: 8),
                              TextField(
                                controller: captionCtrl,
                                maxLines: 4,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF0F172A),
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Write your post caption here...\n\nInclude hashtags at the end.',
                                  hintStyle: const TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                  filled: true,
                                  fillColor: const Color(0xFFF8FAFC),
                                  contentPadding: const EdgeInsets.all(14),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF2DD4BF),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildAiCaptionSuggestions(
                                captionCtrl,
                                setSheet,
                                visit,
                              ),
                              const SizedBox(height: 20),
                              const _SectionLabel('Hashtags & Tags'),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: tagCtrl,
                                      style: const TextStyle(fontSize: 13),
                                      decoration: InputDecoration(
                                        hintText: 'Add hashtag (without #)',
                                        hintStyle: const TextStyle(
                                          color: Color(0xFFCBD5E1),
                                          fontSize: 12,
                                        ),
                                        prefixText: '# ',
                                        prefixStyle: const TextStyle(
                                          color: Color(0xFF2DD4BF),
                                          fontWeight: FontWeight.bold,
                                        ),
                                        filled: true,
                                        fillColor: const Color(0xFFF8FAFC),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 12,
                                            ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Color(0xFFE2E8F0),
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF2DD4BF),
                                          ),
                                        ),
                                      ),
                                      onSubmitted: (v) {
                                        if (v.trim().isNotEmpty) {
                                          setSheet(() {
                                            addedTags.add(v.trim());
                                            tagCtrl.clear();
                                          });
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () {
                                      if (tagCtrl.text.trim().isNotEmpty) {
                                        setSheet(() {
                                          addedTags.add(tagCtrl.text.trim());
                                          tagCtrl.clear();
                                        });
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2DD4BF),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.add_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (addedTags.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: addedTags
                                      .map(
                                        (t) => Chip(
                                          label: Text(
                                            '#$t',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF2DD4BF),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          backgroundColor: const Color(
                                            0xFF2DD4BF,
                                          ).withValues(alpha: 0.10),
                                          side: const BorderSide(
                                            color: Color(0xFF2DD4BF),
                                          ),
                                          deleteIconColor: const Color(
                                            0xFF2DD4BF,
                                          ),
                                          onDeleted: () => setSheet(
                                            () => addedTags.remove(t),
                                          ),
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF2DD4BF),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: 0,
                                  ),
                                  icon: const Icon(
                                    Icons.cloud_upload_rounded,
                                    size: 20,
                                  ),
                                  label: const Text(
                                    'Save Content',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  onPressed: () async {
                                    if (!hasMedia) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            '⚠️ Please add media first using the camera button.',
                                          ),
                                          backgroundColor: Color(0xFFEF4444),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                      return;
                                    }
                                    final caption =
                                        captionCtrl.text.trim().isEmpty
                                        ? 'Great visit to ${visit.clientBusiness}!'
                                        : captionCtrl.text.trim();
                                    final now = DateTime.now()
                                        .toIso8601String();
                                    try {
                                      final uploaded = selectedType == 'photo'
                                          ? null
                                          : await _marketingApi
                                                .uploadVideoMultipart(
                                                  filePath: mediaPath!,
                                                  title: caption,
                                                  isReel:
                                                      selectedType == 'reel',
                                                  platforms: selectedPlatforms,
                                                );
                                      final saved = await _marketingApi
                                          .createContent(
                                            MarketingStudioContent(
                                              id: '',
                                              title: visit.clientBusiness,
                                              status: 'DRAFT',
                                              targetPlatforms:
                                                  selectedPlatforms,
                                              mediaName: mediaLabel,
                                              mediaType: selectedType,
                                              mediaUrl: uploaded?.mediaUrl,
                                              location: visit.clientAddress,
                                              capturedBy: EmployeeDataService
                                                  .employeeName,
                                              captureDate: now,
                                              caption: caption,
                                              hashtags: addedTags.join(' '),
                                              description: caption,
                                              notes: visit.id,
                                              createdAt: now,
                                              updatedAt: now,
                                            ),
                                          );
                                      if (!ctx.mounted || !context.mounted)
                                        return;
                                      final typeEmojis = {
                                        'photo': '📷',
                                        'video': '🎬',
                                        'reel': '🎞️',
                                      };
                                      final newContent = CapturedContent(
                                        id: saved.id,
                                        type: selectedType,
                                        caption: saved.caption ?? caption,
                                        platforms: saved.targetPlatforms,
                                        tags: List.from(addedTags),
                                        scheduledTime:
                                            saved.publishedAt ??
                                            saved.createdAt,
                                        previewEmoji: mediaEmoji.isNotEmpty
                                            ? mediaEmoji
                                            : (typeEmojis[selectedType] ??
                                                  '📷'),
                                      );
                                      setState(() {
                                        visit.capturedContent = [
                                          ...visit.capturedContent,
                                          newContent,
                                        ];
                                      });
                                      Navigator.pop(ctx);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Content saved for ${selectedPlatforms.join(", ")}.',
                                          ),
                                          backgroundColor: const Color(
                                            0xFF2DD4BF,
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    } catch (error) {
                                      if (!ctx.mounted || !context.mounted)
                                        return;
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Content could not be saved: $error',
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Bottom-Right Camera Speed Dial Floating Menu Button (Dynamic based on type)
                  Positioned(
                    bottom: 16,
                    right: 16,
                    child: _AnimatedCameraMenu(
                      contentType: selectedType,
                      onSourceSelected: (source) {
                        handleMediaSelection(source);
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAiCaptionSuggestions(
    TextEditingController captionCtrl,
    StateSetter setSheet,
    LocationVisit visit,
  ) {
    final suggestions = [
      '🔥 New arrivals at ${visit.clientBusiness}! Don\'t miss out on amazing deals. 🛍️',
      '✨ Experience the best service at ${visit.clientBusiness}! Visit us today. 📍',
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF2DD4BF).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFF2DD4BF),
                size: 14,
              ),
              SizedBox(width: 6),
              Text(
                'AI Caption Suggestions',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F8C6E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...suggestions.map(
            (s) => GestureDetector(
              onTap: () => setSheet(() => captionCtrl.text = s),
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        s,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF374151),
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.content_copy_rounded,
                      size: 14,
                      color: Color(0xFF2DD4BF),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openVisitDetailSheet(BuildContext context, LocationVisit visit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final statusInfo = _statusInfo(visit.status);
        return Container(
          height: MediaQuery.of(ctx).size.height * 0.88,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            visit.clientName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            visit.clientBusiness,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF2DD4BF),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusInfo.$3.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(statusInfo.$2, size: 13, color: statusInfo.$3),
                          const SizedBox(width: 4),
                          Text(
                            statusInfo.$1,
                            style: TextStyle(
                              color: statusInfo.$3,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(
                height: 24,
                indent: 20,
                endIndent: 20,
                color: Color(0xFFE2E8F0),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _detailInfoCard(visit),
                      if (visit.capturedContent.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(
                          'CAPTURED CONTENT (${visit.capturedContent.length})',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF94A3B8),
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...visit.capturedContent.map(
                          (c) => _contentDetailCard(c),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailInfoCard(LocationVisit visit) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          _detailRow(
            Icons.badge_rounded,
            'Visit ID',
            visit.id,
            const Color(0xFF2DD4BF),
          ),
          _detailRow(
            Icons.location_on_rounded,
            'Address',
            visit.clientAddress,
            const Color(0xFF3B82F6),
          ),
          _detailRow(
            Icons.schedule_rounded,
            'Scheduled',
            '${visit.visitDate} at ${visit.visitTime}',
            const Color(0xFF8B5CF6),
          ),
          _detailRow(
            Icons.person_rounded,
            'Assigned By',
            visit.assignedBy,
            const Color(0xFF64748B),
          ),
          if (visit.checkInTime != null)
            _detailRow(
              Icons.login_rounded,
              'Check In',
              visit.checkInTime!,
              const Color(0xFF10B981),
            ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 8),
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contentDetailCard(CapturedContent content) {
    final typeColor = content.type == 'reel'
        ? const Color(0xFFEC4899)
        : content.type == 'video'
        ? const Color(0xFFF59E0B)
        : const Color(0xFF2DD4BF);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    content.previewEmoji,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: typeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        content.type.toUpperCase(),
                        style: TextStyle(
                          color: typeColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Scheduled: ${content.scheduledTime}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text(
              content.caption,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF374151),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showNewVisitSheet(BuildContext context) {
    final clientNameCtrl = TextEditingController();
    final businessCtrl = TextEditingController();
    final addressCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 16,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Icon(
                      Icons.add_location_alt_rounded,
                      color: Color(0xFF2DD4BF),
                      size: 22,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'New Visit Assignment',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _formField(
                  'Client Name',
                  clientNameCtrl,
                  Icons.person_rounded,
                  'e.g. Arjun Mehta',
                ),
                const SizedBox(height: 12),
                _formField(
                  'Business Name',
                  businessCtrl,
                  Icons.storefront_rounded,
                  'e.g. Mehta Electronics',
                ),
                const SizedBox(height: 12),
                _formField(
                  'Visit Address',
                  addressCtrl,
                  Icons.location_on_rounded,
                  'e.g. Shop 12, Noida',
                  maxLines: 2,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2DD4BF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(
                      'Add Visit',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    onPressed: () async {
                      if (clientNameCtrl.text.trim().isEmpty ||
                          businessCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please fill client name and business name.',
                            ),
                            backgroundColor: Color(0xFFEF4444),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      final created = await _createVisit(
                        clientName: clientNameCtrl.text.trim(),
                        business: businessCtrl.text.trim(),
                        address: addressCtrl.text.trim(),
                      );
                      if (!created || !ctx.mounted) return;
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _formField(
    String label,
    TextEditingController ctrl,
    IconData icon,
    String hint, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
            prefixIcon: Icon(icon, size: 18, color: const Color(0xFF94A3B8)),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF2DD4BF)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _typeChip(
    String label,
    String value,
    IconData icon,
    Color color,
    String selected,
    ValueChanged<String> onSelect,
  ) {
    final isSelected = selected == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onSelect(value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withValues(alpha: 0.12)
                : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? color : const Color(0xFFE2E8F0),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? color : const Color(0xFF94A3B8),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? color : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// ANIMATED SPEED DIAL CAMERA MENU WIDGET (DYNAMIC BASED ON CONTENT TYPE)
// ─────────────────────────────────────────────────────────────
class _AnimatedCameraMenu extends StatefulWidget {
  final String contentType; // 'photo', 'video', 'reel'
  final ValueChanged<String> onSourceSelected;
  const _AnimatedCameraMenu({
    required this.contentType,
    required this.onSourceSelected,
  });

  @override
  State<_AnimatedCameraMenu> createState() => _AnimatedCameraMenuState();
}

class _AnimatedCameraMenuState extends State<_AnimatedCameraMenu>
    with SingleTickerProviderStateMixin {
  bool _isOpen = false;
  late AnimationController _controller;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    // If 'reel' is selected, clicking the floating button directly triggers camera reel recording (no menu needed)
    if (widget.contentType == 'reel') {
      widget.onSourceSelected('camera');
      return;
    }

    setState(() {
      _isOpen = !_isOpen;
      if (_isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // If reel is selected, we only show direct camera action
    if (widget.contentType == 'reel') {
      return FloatingActionButton(
        backgroundColor: const Color(0xFFEC4899),
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: () => widget.onSourceSelected('camera'),
        child: const Icon(Icons.video_camera_back_rounded, size: 26),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizeTransition(
          sizeFactor: _expandAnimation,
          child: FadeTransition(
            opacity: _expandAnimation,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _menuItem(
                    'Camera',
                    Icons.camera_alt_rounded,
                    const Color(0xFF2DD4BF),
                    'camera',
                  ),
                  const SizedBox(height: 6),
                  _menuItem(
                    'Gallery',
                    Icons.photo_library_rounded,
                    const Color(0xFF3B82F6),
                    'gallery',
                  ),
                ],
              ),
            ),
          ),
        ),
        FloatingActionButton(
          backgroundColor: const Color(0xFF2DD4BF),
          foregroundColor: Colors.white,
          elevation: 4,
          onPressed: _toggleMenu,
          child: AnimatedRotation(
            turns: _isOpen ? 0.125 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: Icon(
              _isOpen ? Icons.close_rounded : Icons.camera_alt_rounded,
              size: 26,
            ),
          ),
        ),
      ],
    );
  }

  Widget _menuItem(String label, IconData icon, Color color, String sourceKey) {
    return GestureDetector(
      onTap: () {
        _toggleMenu();
        widget.onSourceSelected(sourceKey);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 14, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.8,
        color: Color(0xFF64748B),
      ),
    );
  }
}
