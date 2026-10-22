import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../services/user_profile_manager.dart';

class EmployeeIdCard extends StatefulWidget {
  final Map<String, dynamic> employee;

  const EmployeeIdCard({super.key, required this.employee});

  @override
  State<EmployeeIdCard> createState() => _EmployeeIdCardState();
}

class _EmployeeIdCardState extends State<EmployeeIdCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );
  final GlobalKey _exportBoundaryKey = GlobalKey();
  bool _isDownloading = false;

  String _value(List<String> keys) {
    for (final key in keys) {
      final value = widget.employee[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return '—';
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_flip.isAnimating) return;
    if (_flip.value >= 0.5) {
      _flip.reverse();
    } else {
      _flip.forward();
    }
  }

  Future<void> _downloadBothSides() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary = _exportBoundaryKey.currentContext?.findRenderObject();
      if (boundary is! RenderRepaintBoundary) {
        throw StateError('Employee ID card is not ready to export.');
      }
      final image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) {
        throw StateError('Could not generate the employee ID card image.');
      }

      Directory directory;
      if (Platform.isAndroid) {
        var status = await Permission.manageExternalStorage.status;
        if (!status.isGranted) {
          status = await Permission.manageExternalStorage.request();
        }
        directory = status.isGranted
            ? Directory('/storage/emulated/0/Download')
            : await getApplicationDocumentsDirectory();
      } else {
        directory = await getApplicationDocumentsDirectory();
      }
      await directory.create(recursive: true);

      final safeCode = _value(['emp_id'])
          .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final file = File('${directory.path}/employee_id_$safeCode.png');
      await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Front and back saved to ${file.path}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ID card download failed: $error'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final employeeCode = _value(['emp_id']);
    final currentAddress = _value([
      'current_residential_address',
      'address',
      'permanent_address',
    ]);
    final avatarUrl = UserProfileManager.resolveAvatarUrl(
      widget.employee['avatar_url'],
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: AspectRatio(
              aspectRatio: 0.68,
              child: AnimatedBuilder(
                animation: _flip,
                builder: (context, _) {
                  final angle = _flip.value * math.pi;
                  final showingBack = _flip.value >= 0.5;
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(angle),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(showingBack ? -math.pi : 0),
                      child: _card(
                        showingBack
                            ? _back(employeeCode, currentAddress)
                            : _front(employeeCode, avatarUrl),
                        showingBack,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        Positioned(
          left: -10000,
          top: 0,
          child: RepaintBoundary(
            key: _exportBoundaryKey,
            child: Material(
              color: Colors.white,
              child: SizedBox(
                width: 390,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AspectRatio(
                      aspectRatio: 0.68,
                      child: _card(
                        _front(employeeCode, avatarUrl),
                        false,
                        includeControls: false,
                      ),
                    ),
                    const SizedBox(height: 18),
                    AspectRatio(
                      aspectRatio: 0.68,
                      child: _card(
                        _back(employeeCode, currentAddress),
                        true,
                        includeControls: false,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _card(Widget face, bool showingBack, {bool includeControls = true}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFD5E0E8)),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x260F3966),
              blurRadius: 12,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(child: face),
            if (includeControls) ...[
              Positioned(
                right: 5,
                bottom: 3,
                child: IconButton(
                  onPressed: _toggle,
                  tooltip: showingBack
                      ? 'Show front of ID card'
                      : 'Flip ID card',
                  icon: const Icon(
                    Icons.flip_rounded,
                    color: Color(0xFF008D9C),
                    size: 20,
                  ),
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints.tightFor(
                    width: 34,
                    height: 34,
                  ),
                ),
              ),
              if (!showingBack)
                Positioned(
                  left: 5,
                  bottom: 3,
                  child: IconButton(
                    onPressed: _isDownloading ? null : _downloadBothSides,
                    tooltip: 'Download both sides',
                    icon: _isDownloading
                        ? const SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.download_rounded,
                            color: Color(0xFF008D9C),
                            size: 20,
                          ),
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints.tightFor(
                      width: 34,
                      height: 34,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _front(String employeeCode, String? avatarUrl) {
    return Column(
      children: [
        _header(
          title: 'NYXORA TECHNOLOGY PVT LTD',
          subtitle: 'OFFICIAL EMPLOYEE IDENTITY CARD',
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: constraints.maxWidth - 40,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _photo(avatarUrl),
                      const SizedBox(height: 9),
                      Text(
                        _value(['full_legal_name', 'name']),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF12313A),
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _value(['role']),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF008D9C),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _employeeCode(employeeCode),
                      const SizedBox(height: 15),
                      _organizationDetails(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        _footer(left: 'PROPERTY OF NYXORA TECHNOLOGY'),
      ],
    );
  }

  Widget _back(String employeeCode, String currentAddress) {
    return Column(
      children: [
        _header(
          title: 'IDENTITY & VERIFICATION',
          subtitle: 'Secure employee record',
          compact: true,
          back: true,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 44),
            child: Column(
              children: [
                Expanded(
                  flex: 5,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FAFC),
                      border: Border.all(color: const Color(0xFFDCE5ED)),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'EMPLOYEE DETAILS',
                                style: TextStyle(
                                  color: Color(0xFF506783),
                                  fontSize: 12,
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _backDetail('PHONE', _value(['phone'])),
                              const SizedBox(width: 10),
                              Container(height: 1, color: const Color(0xFFDCE5ED)),
                              const SizedBox(height: 10),
                              _backDetail('ADDRESS', currentAddress, lines: 4),
                              const SizedBox(width: 10),
                              Container(height: 1, color: const Color(0xFFDCE5ED)),
                              const SizedBox(height: 10),
                              _backDetail(
                                'BLOOD GROUP',
                                _value(['blood_group']),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(width: 1, color: const Color(0xFFDCE5ED)),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 3,
                          child: Column(
                            children: [
                              const Text(
                                'Verification QR',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF008D9C),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 20),
                              QrImageView(
                                data: employeeCode == '—'
                                    ? 'employee'
                                    : employeeCode,
                                version: QrVersions.auto,
                                size: 100,
                                backgroundColor: Colors.white,
                                padding: const EdgeInsets.all(4),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                employeeCode,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF345067),
                                  fontSize: 11,
                                ),
                              ),
                              const Spacer(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    border: Border.all(color: const Color(0xFFFCD34D)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ID CARD POLICY:',
                        style: TextStyle(
                          color: Color(0xFF92400E),
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Wear this card visibly on company premises and during official duty. This card remains company property. If found, return it to Nyxora Technology.',
                        style: TextStyle(
                          color: Color(0xFF713F12),
                          fontSize: 10,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        _footer(
          left: 'Nyxora Technology Pvt Ltd',
          back: true,
        ),
      ],
    );
  }

  Widget _header({
    required String title,
    required String subtitle,
    bool compact = false,
    bool back = false,
  }) {
    return Container(
      height: compact ? 64 : 94,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: back
              ? const [Color(0xFF07505A), Color(0xFF008F83)]
              : const [Color(0xFF07505A), Color(0xFF07988D)],
        ),
        border: const Border(
          bottom: BorderSide(color: Color(0xFF2DD4BF), width: 3),
        ),
      ),
      child: compact
          ? Row(
              children: [
                const SizedBox(width: 14),
                _logo(38),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(right: 15),
                  child: Icon(
                    Icons.verified_user_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _logo(43),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.65,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _logo(double size) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(1),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/nyxora_marketing.png',
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _photo(String? avatarUrl) {
    const radius = 51.0;
    final placeholder = CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFE7F1F2),
      child: const Icon(
        Icons.person_rounded,
        color: Color(0xFF07505A),
        size: 48,
      ),
    );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: avatarUrl == null
          ? placeholder
          : ClipOval(
              child: Image.network(
                avatarUrl,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
              ),
            ),
    );
  }

  Widget _employeeCode(String code) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFE9FBFC),
        border: Border.all(color: const Color(0xFF8EE9EE)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.badge_outlined, size: 13, color: Color(0xFF008D9C)),
          const SizedBox(width: 6),
          Text(
            code,
            style: const TextStyle(
              color: Color(0xFF12313A),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _organizationDetails() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        border: Border.all(color: const Color(0xFFDCE5ED)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text(
            'ORGANIZATION  DETAILS',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF506783),
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _organizationField(
                  'BRANCH',
                  _value(['branch_location']),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _organizationField(
                  'DEPARTMENT',
                  _value(['department']),
                  alignEnd: true,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Divider(height: 1, color: Color(0xFFDCE5ED)),
          ),
          Row(
            children: [
              Expanded(
                child: _organizationField(
                  'DATE JOINED',
                  _value(['date_of_joining']),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _organizationField(
                  'WORK LOCATION',
                  _value(['work_location', 'branch_location']),
                  alignEnd: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _organizationField(
    String label,
    String value, {
    bool alignEnd = false,
  }) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF506783),
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: alignEnd ? TextAlign.end : TextAlign.start,
          style: const TextStyle(color: Color(0xFF172033), fontSize: 10),
        ),
      ],
    );
  }

  Widget _backDetail(String label, String value, {int lines = 2}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF506783),
              fontSize: 9,
              letterSpacing: 0.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: lines,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF172033),
              fontSize: 11,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer({required String left, String right = '', bool back = false}) {
    return Container(
      height: back ? 58 : 36,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(back ? 14 : 40, 5, back ? 30 : 40, 7),
      decoration: BoxDecoration(
        color: back ? const Color(0xFFF7FAFC) : Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFDCE5ED))),
      ),
      child: back
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  left,
                  style: const TextStyle(
                    color: Color(0xFF12313A),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Ketari Bagan, Lower Chutia, Ranchi, Jharkhand, 834010',
                  style: TextStyle(color: Color(0xFF506783), fontSize: 9),
                ),
                const SizedBox(height: 2),
              ],
            )
          : Center(
              child: Text(
                left,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF506783),
                  fontSize: 7,
                  letterSpacing: 0.4,
                ),
              ),
            ),
    );
  }
}
