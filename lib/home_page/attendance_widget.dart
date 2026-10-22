import 'dart:async';

import 'package:flutter/material.dart';

import 'attendance_service.dart';
import 'face_scanner_screen.dart';
import 'notification_service.dart';

class AttendanceHeaderPill extends StatelessWidget {
  final AttendanceService service = AttendanceService();

  AttendanceHeaderPill({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final state = service.shiftState;

        Color pillColor;
        Color borderColor;
        Color textColor;
        String labelText;
        String? subText;
        IconData iconData;

        if (state == AttendanceShiftState.shiftCompletedLocked) {
          pillColor = const Color(0xFF334155).withValues(alpha: 0.25);
          borderColor = const Color(0xFF475569);
          textColor = const Color(0xFF94A3B8);
          labelText = 'DAY CLOSED';
          subText = 'Shift Done';
          iconData = Icons.lock_outline_rounded;
        } else if (state == AttendanceShiftState.punchedIn) {
          pillColor = const Color(0xFFDC2626).withValues(alpha: 0.16);
          borderColor = const Color(0xFFEF4444);
          textColor = const Color(0xFFEF4444);
          labelText = 'PUNCH OUT';
          subText = 'In: ${service.punchInFormattedTime}';
          iconData = Icons.logout_rounded;
        } else {
          pillColor = const Color(0xFF16A34A).withValues(alpha: 0.16);
          borderColor = const Color(0xFF22C55E);
          textColor = const Color(0xFF22C55E);
          labelText = 'PUNCH IN';
          subText = null;
          iconData = Icons.fingerprint_rounded;
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: service.isActionInProgress
              ? null
              : () => handleAttendanceAction(context),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: pillColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 1.2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(iconData, size: 16, color: textColor),
                const SizedBox(width: 6),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      labelText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                        letterSpacing: 0.3,
                      ),
                    ),
                    if (subText != null)
                      Text(
                        subText,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: textColor.withValues(alpha: 0.85),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<void> handleAttendanceAction(BuildContext context) async {
    final service = AttendanceService();
    if (!context.mounted) return;
    if (service.isActionInProgress) return;
    service.isActionInProgress = true;

    try {
      await service.refreshForCurrentDate();
      if (!context.mounted) return;

      // 1. One-shift lockout verification
      if (service.isShiftCompletedLocked) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            title: const Row(
              children: [
                Icon(Icons.block_rounded, color: Color(0xFFEF4444), size: 22),
                SizedBox(width: 8),
                Text(
                  'Shift Completed',
                  style: TextStyle(color: Colors.black87, fontSize: 16),
                ),
              ],
            ),
            content: const Text(
              'You have already punched out for today. Multiple shifts per day are prohibited. Punch-in will unlock tomorrow morning.',
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text(
                  'OK',
                  style: TextStyle(color: Color(0xFF3B82F6)),
                ),
              ),
            ],
          ),
        );
        return;
      }

      final messenger = ScaffoldMessenger.of(context);
      final isCurrentlyPunchedIn = service.isPunchedIn;

      // 2. Fast check for Camera & GPS permissions
      final bool permissionsGranted = await service.ensurePermissions(context);
      if (!permissionsGranted || !context.mounted) return;

      // 3. Initiate high accuracy location acquisition in parallel with face scanning
      final locationFuture = service.refreshAccurateLocation();

      // 4. Launch Face Scanner immediately
      final dynamic scanResult = await Navigator.of(context).push<dynamic>(
        MaterialPageRoute(
          builder: (_) => FaceScannerScreen(isPunchIn: !isCurrentlyPunchedIn),
        ),
      );

      // If dismissed manually or cancelled, do nothing
      final bool isScanSuccess =
          scanResult is Map &&
          (scanResult['success'] == true || scanResult['isVerified'] == true);

      if (scanResult == null ||
          scanResult is! Map ||
          !isScanSuccess ||
          !context.mounted) {
        if (scanResult is Map &&
            scanResult['message'] != null &&
            scanResult['message'].toString().isNotEmpty) {
          messenger.showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFFEF4444),
              content: Text('Attendance Failed: ${scanResult['message']}'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      // 5. Ensure location acquisition has completed
      try {
        await locationFuture.timeout(const Duration(seconds: 4));
      } catch (_) {}

      if (!context.mounted) return;

      // 6. Perform attendance mutation on home screen and log to NotificationService based on server success
      if (!isCurrentlyPunchedIn) {
        service.executePunchIn();

        NotificationService().addNotification(
          title: 'Morning Punch In Recorded',
          message: 'Shift began. Geotag & 3-blink liveness authenticated.',
          category: NotificationCategory.attendance,
          location: service.currentAddress,
        );

        messenger.showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF16A34A),
            content: Text(
              'Punched IN at ${service.punchInFormattedTime}\nLocation: ${service.currentAddress}',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        service.executePunchOut();

        final todayKey = AttendanceService.getTodayDateStr();
        final todayLog = service.dailyLogs[todayKey];
        final isHalfDay = todayLog?['status'] == 'HALF-DAY';
        final duration = todayLog?['duration'] ?? service.currentShiftDuration;

        NotificationService().addNotification(
          title: isHalfDay
              ? 'Half-Day Shift Recorded'
              : 'Full-Day Shift Recorded',
          message: isHalfDay
              ? 'Shift punch out recorded ($duration). Total working duration is under 9 hours, marked as Half-Day.'
              : 'Shift punch out recorded ($duration). Full 9+ hours shift completed, marked as Present.',
          category: NotificationCategory.attendance,
          location: service.currentAddress,
        );

        messenger.showSnackBar(
          SnackBar(
            backgroundColor: isHalfDay
                ? const Color(0xFFD97706)
                : const Color(0xFF16A34A),
            content: Text(
              isHalfDay
                  ? 'Punched OUT: Working duration $duration (< 9h).\nMarked as HALF-DAY on your Attendance Calendar.'
                  : 'Punched OUT: Working duration $duration (9h+).\nMarked as PRESENT on your Attendance Calendar.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      service.isActionInProgress = false;
    }
  }
}
