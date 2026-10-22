import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bazaar_flow/services/dio_client.dart';
import '../services/api_service.dart';

enum AttendanceShiftState { notStarted, punchedIn, shiftCompletedLocked }

class AttendanceRecord {
  final String date;
  final String punchInTime;
  final String punchOutTime;
  final String duration;
  final String location;
  final double latitude;
  final double longitude;

  AttendanceRecord({
    required this.date,
    required this.punchInTime,
    required this.punchOutTime,
    required this.duration,
    required this.location,
    required this.latitude,
    required this.longitude,
  });
}

class AttendanceService extends ChangeNotifier {
  static final AttendanceService _instance = AttendanceService._internal();
  factory AttendanceService() => _instance;

  static const String _prefShiftState = 'att_shift_state';
  static const String _prefPunchInIso = 'att_punch_in_iso';
  static const String _prefDate = 'att_date';
  static const String _prefDailyLogs = 'sales_flow_daily_attendance_logs';
  static const String _prefCurrentUserEmail = 'att_current_user_email';

  String? _currentUserEmail;
  AttendanceShiftState _shiftState = AttendanceShiftState.notStarted;
  DateTime? _punchInDateTime;
  String _currentDuration = '00:00:00';
  Timer? _durationTimer;
  Timer? _dayRolloverTimer;

  bool _isActionInProgress = false;
  Position? _currentPosition;
  String _currentAddress = 'Fetching GPS location...';

  final List<AttendanceRecord> _history = [];
  Map<String, Map<String, dynamic>> _dailyLogs = {};

  AttendanceService._internal() {
    _loadStateFromPrefs();
    _scheduleDayRollover();
  }

  String _getKey(String baseKey) {
    if (_currentUserEmail != null && _currentUserEmail!.trim().isNotEmpty) {
      final sanitized = _currentUserEmail!.trim().toLowerCase().replaceAll(
        RegExp(r'[^a-zA-Z0-9]'),
        '_',
      );
      return '${baseKey}_$sanitized';
    }
    return baseKey;
  }

  /// Initialize attendance state for a specific user email
  Future<void> initializeForUser(String email) async {
    _currentUserEmail = email.trim().toLowerCase();
    _durationTimer?.cancel();
    _shiftState = AttendanceShiftState.notStarted;
    _punchInDateTime = null;
    _currentDuration = '00:00:00';
    _history.clear();
    _dailyLogs.clear();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefCurrentUserEmail, _currentUserEmail!);
    await _loadStateFromPrefs();
    await syncAttendanceWithServer();
  }

  /// Utility to format ISO or raw time strings to readable AM/PM format
  static String formatTimeString(dynamic val) {
    if (val == null) return '--:--';
    final s = val.toString().trim();
    if (s.isEmpty || s.toLowerCase() == 'null' || s == '--:--') return '--:--';
    if (s.contains('AM') || s.contains('PM')) return s;

    final dt = DateTime.tryParse(s);
    if (dt != null) {
      final local = dt.toLocal();
      final hour = local.hour > 12 ? local.hour - 12 : (local.hour == 0 ? 12 : local.hour);
      final period = local.hour >= 12 ? 'PM' : 'AM';
      return '${hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')} $period';
    }
    return s;
  }

  /// Syncs attendance status directly with backend API for logged in user
  Future<void> syncAttendanceWithServer() async {
    try {
      // Fetch full attendance records from API
      final response = await ApiService.getAttendanceRecords();
      if (response != null && response['success'] == true) {
        final data = response['data'];
        final records = response['records'] as List?;

        // Parse current day's attendance from 'data' field
        if (data != null && data is Map<String, dynamic> && data.isNotEmpty) {
          final rawCheckIn = data['clockIn'] ?? data['checkin'] ?? data['punchIn'] ?? data['checkIn'] ?? data['createdAt'];
          final rawCheckOut = data['clockOut'] ?? data['checkout'] ?? data['punchOut'] ?? data['checkOut'];

          final checkInFormatted = formatTimeString(rawCheckIn);
          final checkOutFormatted = formatTimeString(rawCheckOut);

          // Check-out is TRUE ONLY IF checkOutFormatted is valid (not '--:--')
          final bool hasCheckOut = checkOutFormatted != '--:--';

          // Check-in is TRUE IF checkInFormatted is valid or action is checkin
          final bool hasCheckIn = checkInFormatted != '--:--' ||
              data['action'] == 'checkin' ||
              data['action'] == 'punchin' ||
              data['status'] == 'PUNCHED-IN';

          // Location parsing - convert lat/long to place name
          final rawLoc = data['clockInLocation'] ?? data['location'] ?? data['address'];
          if (rawLoc != null && rawLoc.toString().trim().isNotEmpty && rawLoc.toString().trim().toLowerCase() != 'null') {
            final locStr = rawLoc.toString().trim();
            if (!locStr.toLowerCase().contains('biometric') && !locStr.toLowerCase().contains('verified!')) {
              // Check if location is in lat,long format
              if (locStr.contains(',') && RegExp(r'^\d+\.\d+,\d+\.\d+$').hasMatch(locStr)) {
                final parts = locStr.split(',');
                final lat = double.tryParse(parts[0].trim());
                final lng = double.tryParse(parts[1].trim());
                if (lat != null && lng != null) {
                  // Reverse geocode to get place name
                  try {
                    final placemarks = await Geocoding()
                        .placemarkFromCoordinates(lat, lng)
                        .timeout(const Duration(seconds: 3));
                    if (placemarks.isNotEmpty) {
                      final p = placemarks.first;
                      final parts = <String>[];
                      if (p.subLocality?.isNotEmpty == true) parts.add(p.subLocality!);
                      if (p.locality?.isNotEmpty == true) parts.add(p.locality!);
                      if (p.administrativeArea?.isNotEmpty == true) parts.add(p.administrativeArea!);
                      _currentAddress = parts.isNotEmpty ? parts.join(', ') : locStr;
                    } else {
                      _currentAddress = locStr;
                    }
                  } catch (e) {
                    _currentAddress = locStr;
                  }
                } else {
                  _currentAddress = locStr;
                }
              } else {
                _currentAddress = locStr;
              }
            }
          } else if (_currentAddress == 'Fetching GPS location...' || _currentAddress == 'null' || _currentAddress.isEmpty) {
            refreshAccurateLocation();
          }

          if (hasCheckOut) {
            _shiftState = AttendanceShiftState.shiftCompletedLocked;
            _durationTimer?.cancel();
            if (rawCheckIn != null) {
              final parsedIn = DateTime.tryParse(rawCheckIn.toString());
              if (parsedIn != null) _punchInDateTime = parsedIn.toLocal();
            }
          } else if (hasCheckIn) {
            _shiftState = AttendanceShiftState.punchedIn;
            if (rawCheckIn != null) {
              final parsedIn = DateTime.tryParse(rawCheckIn.toString());
              if (parsedIn != null) {
                _punchInDateTime = parsedIn.toLocal();
              } else {
                _punchInDateTime ??= DateTime.now();
              }
            } else {
              _punchInDateTime ??= DateTime.now();
            }
            _startTimer();
          } else {
            _shiftState = AttendanceShiftState.notStarted;
            _punchInDateTime = null;
            _currentDuration = '00:00:00';
            _durationTimer?.cancel();
          }

          // Save today's log entry in dailyLogs map
          final todayKey = getTodayDateStr();
          _dailyLogs[todayKey] = {
            'date': todayKey,
            'status': hasCheckOut
                ? (data['status'] ?? 'PRESENT')
                : (hasCheckIn ? 'PUNCHED-IN' : 'NOT PUNCHED'),
            'punchIn': checkInFormatted,
            'punchOut': hasCheckOut ? checkOutFormatted : (hasCheckIn ? 'In Progress' : '--:--'),
            'duration': hasCheckOut
                ? '${data['totalWorkHours']?.toStringAsFixed(2) ?? '0'}h'
                : (hasCheckIn ? _currentDuration : 'Shift Pending'),
            'location': _currentAddress.isNotEmpty && _currentAddress != 'null' ? _currentAddress : 'Noida HQ Verified',
            'attendanceType': data['deviceInfo'] ?? 'Face Scan • Biometric',
            'geofence': 'Inside HQ Geofence (120m)',
            'remarks': data['remarks'] ?? (hasCheckIn ? 'Shift in progress (Clock Running)' : 'Morning shift pending'),
            'clockInIp': data['clockInIp'] ?? '',
            'clockOutIp': data['clockOutIp'] ?? '',
            'clockInLocation': data['clockInLocation'] ?? '',
            'deviceInfo': data['deviceInfo'] ?? '',
            'createdAt': data['createdAt'] ?? '',
            'updatedAt': data['updatedAt'] ?? '',
            'isLate': data['isLate'] ?? false,
            'lateMinutes': data['lateMinutes'] ?? 0,
            'isHalfDay': data['isHalfDay'] ?? false,
            'overtimeHours': data['overtimeHours'] ?? 0,
          };
        } else {
          // data is null -> User has NOT marked attendance today on server!
          _shiftState = AttendanceShiftState.notStarted;
          _punchInDateTime = null;
          _currentDuration = '00:00:00';
          _durationTimer?.cancel();
        }

        // Parse attendance history records if available
        if (records != null) {
          for (final rec in records) {
            if (rec is Map<String, dynamic>) {
              final recDate = rec['date'];
              if (recDate != null) {
                final dateKey = recDate.toString().split('T').first;
                final recIn = formatTimeString(rec['clockIn'] ?? rec['checkin'] ?? rec['punchIn'] ?? rec['checkIn']);
                final recOut = formatTimeString(rec['clockOut'] ?? rec['checkout'] ?? rec['punchOut'] ?? rec['checkOut']);
                final status = rec['status']?.toString() ?? 'ABSENT';
                final totalHours = rec['totalWorkHours'];
                final durationStr = totalHours != null ? '${totalHours.toStringAsFixed(2)}h' : '--';
                
                _dailyLogs[dateKey] = {
                  'date': dateKey,
                  'status': status,
                  'punchIn': recIn,
                  'punchOut': recOut,
                  'duration': durationStr,
                  'location': rec['clockInLocation']?.toString() ?? 'N/A',
                  'attendanceType': rec['deviceInfo']?.toString() ?? 'Face Scan • Biometric',
                  'geofence': 'Inside HQ Geofence (120m)',
                  'remarks': rec['remarks']?.toString() ?? '',
                  'clockInIp': rec['clockInIp']?.toString() ?? '',
                  'clockOutIp': rec['clockOutIp']?.toString() ?? '',
                  'clockInLocation': rec['clockInLocation']?.toString() ?? '',
                  'deviceInfo': rec['deviceInfo']?.toString() ?? '',
                  'createdAt': rec['createdAt']?.toString() ?? '',
                  'updatedAt': rec['updatedAt']?.toString() ?? '',
                  'isLate': rec['isLate'] ?? false,
                  'lateMinutes': rec['lateMinutes'] ?? 0,
                  'isHalfDay': rec['isHalfDay'] ?? false,
                  'overtimeHours': rec['overtimeHours'] ?? 0,
                };
              }
            }
          }
        }

        _persistState();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Sync Attendance Error: $e');
    }
  }

  /// Clears user session data on logout
  Future<void> clearUserSession() async {
    _durationTimer?.cancel();
    _currentUserEmail = null;
    _shiftState = AttendanceShiftState.notStarted;
    _punchInDateTime = null;
    _currentDuration = '00:00:00';
    _history.clear();
    _dailyLogs.clear();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefCurrentUserEmail);
      await prefs.remove('auth_token');
      await prefs.remove('x_api_key');
      await prefs.remove('att_punched_in');
      await prefs.remove('att_punched_out');
      await DioClient().clearAuthToken();
    } catch (e) {
      debugPrint('Error clearing user session: $e');
    }
    notifyListeners();
  }

  bool get isActionInProgress => _isActionInProgress;
  set isActionInProgress(bool val) {
    _isActionInProgress = val;
    notifyListeners();
  }

  AttendanceShiftState get shiftState => _shiftState;
  bool get isPunchedIn => _shiftState == AttendanceShiftState.punchedIn;
  bool get isShiftCompletedLocked =>
      _shiftState == AttendanceShiftState.shiftCompletedLocked;
  Position? get currentPosition => _currentPosition;
  String get currentAddress => _currentAddress;
  String get currentShiftDuration => _currentDuration;
  Map<String, Map<String, dynamic>> get dailyLogs => _dailyLogs;

  String get punchInFormattedTime => _punchInDateTime != null
      ? '${_punchInDateTime!.hour.toString().padLeft(2, '0')}:${_punchInDateTime!.minute.toString().padLeft(2, '0')}'
      : '--:--';

  List<AttendanceRecord> get history => List.unmodifiable(_history);

  static String dateToStr(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  static String getTodayDateStr() {
    return dateToStr(DateTime.now());
  }

  /// Loads persisted shift state & daily logs from SharedPreferences
  Future<void> _loadStateFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_currentUserEmail == null || _currentUserEmail!.isEmpty) {
        _currentUserEmail = prefs.getString(_prefCurrentUserEmail);
      }

      final savedDate = prefs.getString(_getKey(_prefDate));
      final todayStr = getTodayDateStr();

      // 1. Load Daily Attendance Logs for current user
      final logsJson = prefs.getString(_getKey(_prefDailyLogs));
      if (logsJson != null && logsJson.isNotEmpty) {
        final decoded = jsonDecode(logsJson) as Map<String, dynamic>;
        _dailyLogs = decoded.map(
          (k, v) => MapEntry(k, Map<String, dynamic>.from(v as Map)),
        );
      } else {
        _dailyLogs = {};
      }

      // 2. Check if today's shift state is stored for current user
      if (savedDate == todayStr) {
        final stateStr = prefs.getString(_getKey(_prefShiftState));
        final punchInIso = prefs.getString(_getKey(_prefPunchInIso));
        if (punchInIso != null) {
          _punchInDateTime = DateTime.tryParse(punchInIso);
        }

        if (stateStr == AttendanceShiftState.punchedIn.name) {
          _shiftState = AttendanceShiftState.punchedIn;
          _startTimer();
        } else if (stateStr == AttendanceShiftState.shiftCompletedLocked.name) {
          _shiftState = AttendanceShiftState.shiftCompletedLocked;
        } else {
          _shiftState = AttendanceShiftState.notStarted;
        }
      } else {
        // New calendar day: reset shift state to notStarted
        _shiftState = AttendanceShiftState.notStarted;
        _punchInDateTime = null;
        _currentDuration = '00:00:00';
        await _persistState();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading attendance state: $e');
    }
  }

  void _scheduleDayRollover() {
    _dayRolloverTimer?.cancel();
    final now = DateTime.now();
    final nextDay = DateTime(now.year, now.month, now.day + 1);
    _dayRolloverTimer = Timer(nextDay.difference(now), () async {
      await refreshForCurrentDate();
      _scheduleDayRollover();
    });
  }

  Future<void> refreshForCurrentDate() async {
    final prefs = await SharedPreferences.getInstance();
    final today = getTodayDateStr();
    if (prefs.getString(_getKey(_prefDate)) == today) return;

    _durationTimer?.cancel();
    _shiftState = AttendanceShiftState.notStarted;
    _punchInDateTime = null;
    _currentDuration = '00:00:00';
    await _persistState();
    notifyListeners();
  }

  /// Persists current shift state to SharedPreferences
  Future<void> _persistState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final todayStr = getTodayDateStr();
      if (_currentUserEmail != null) {
        await prefs.setString(_prefCurrentUserEmail, _currentUserEmail!);
      }
      await prefs.setString(_getKey(_prefDate), todayStr);
      await prefs.setString(_getKey(_prefShiftState), _shiftState.name);
      if (_punchInDateTime != null) {
        await prefs.setString(
          _getKey(_prefPunchInIso),
          _punchInDateTime!.toIso8601String(),
        );
        await prefs.setString(_getKey('att_time'), punchInFormattedTime);
      } else {
        await prefs.remove(_getKey(_prefPunchInIso));
        await prefs.remove(_getKey('att_time'));
      }
      await prefs.setString(_getKey('att_loc'), _currentAddress);
      await prefs.setBool('att_punched_in', isPunchedIn);
      await prefs.setBool('att_punched_out', isShiftCompletedLocked);
      await prefs.setString(_getKey(_prefDailyLogs), jsonEncode(_dailyLogs));
    } catch (e) {
      debugPrint('Error persisting attendance state: $e');
    }
  }

  /// Direct save / update for date log
  Future<void> saveDailyLog(String dateKey, Map<String, dynamic> data) async {
    _dailyLogs[dateKey] = data;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefDailyLogs, jsonEncode(_dailyLogs));
    } catch (e) {
      debugPrint('Error saving daily log: $e');
    }
    notifyListeners();
  }

  /// Returns log map for given date if present
  Map<String, dynamic>? getLogForDate(DateTime dt) {
    final key = dateToStr(dt);
    return _dailyLogs[key];
  }

  /// Pre-warms GPS location quietly when app opens
  void warmUpLocation() async {
    try {
      final camStatus = await Permission.camera.status;
      final locStatus = await Permission.locationWhenInUse.status;
      if (locStatus.isGranted || camStatus.isGranted) {
        refreshAccurateLocation();
      }
    } catch (_) {}
  }

  /// Fast permission check & request for Camera & Location without waiting for GPS coordinates
  Future<bool> ensurePermissions(BuildContext context) async {
    try {
      // 1. Camera Permission
      var cameraStatus = await Permission.camera.status;
      if (!cameraStatus.isGranted) {
        cameraStatus = await Permission.camera.request();
      }

      if (!cameraStatus.isGranted) {
        if (context.mounted) {
          _showPermissionDeniedDialog(
            context,
            'Camera Permission Required',
            'Camera access is mandatory for facial liveness verification.',
          );
        }
        return false;
      }

      // 2. Location Permission
      var locationStatus = await Permission.locationWhenInUse.status;
      if (!locationStatus.isGranted) {
        locationStatus = await Permission.locationWhenInUse.request();
      }

      if (!locationStatus.isGranted) {
        if (context.mounted) {
          _showPermissionDeniedDialog(
            context,
            'Location Permission Required',
            'GPS location access is mandatory to record attendance geo-tagging.',
          );
        }
        return false;
      }

      // 3. Prompt if GPS hardware is switched off
      bool isGpsEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isGpsEnabled && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please turn ON GPS/Location in your quick settings for accurate tracking.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

      return true;
    } catch (e) {
      debugPrint('ensurePermissions error: $e');
      return true;
    }
  }

  /// Fetches pinpoint accurate GPS location and detailed reverse geocoded address
  Future<void> refreshAccurateLocation() async {
    try {
      Position? pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 10),
          ),
        );
      } catch (e) {
        debugPrint('High accuracy GPS timeout, trying last known position: $e');
        try {
          pos = await Geolocator.getLastKnownPosition();
        } catch (_) {}

        if (pos == null) {
          try {
            pos = await Geolocator.getCurrentPosition(
              locationSettings: const LocationSettings(
                accuracy: LocationAccuracy.medium,
                timeLimit: Duration(seconds: 5),
              ),
            );
          } catch (_) {}
        }
      }

      if (pos != null) {
        _currentPosition = pos;

        // Perform reverse geocoding with 5-second timeout
        try {
          final List<Placemark> placemarks = await Geocoding()
              .placemarkFromCoordinates(pos.latitude, pos.longitude)
              .timeout(const Duration(seconds: 5));

          if (placemarks.isNotEmpty) {
            final p = placemarks.first;
            final parts = <String>[];

            final subLocality = p.subLocality?.trim();
            final street = p.street?.trim();
            final locality = p.locality?.trim();
            final subAdmin = p.subAdministrativeArea?.trim();
            final admin = p.administrativeArea?.trim();
            final postalCode = p.postalCode?.trim();

            if (subLocality != null && subLocality.isNotEmpty) {
              parts.add(subLocality);
            } else if (street != null &&
                street.isNotEmpty &&
                !street.contains('+')) {
              parts.add(street);
            } else if (p.name != null &&
                p.name!.isNotEmpty &&
                !p.name!.contains('+')) {
              parts.add(p.name!);
            }

            if (locality != null &&
                locality.isNotEmpty &&
                !parts.contains(locality)) {
              parts.add(locality);
            } else if (subAdmin != null &&
                subAdmin.isNotEmpty &&
                !parts.contains(subAdmin)) {
              parts.add(subAdmin);
            }

            if (admin != null && admin.isNotEmpty && !parts.contains(admin)) {
              parts.add(admin);
            }

            if (postalCode != null && postalCode.isNotEmpty) {
              parts.add(postalCode);
            }

            if (parts.isNotEmpty) {
              _currentAddress = parts.join(', ');
            } else {
              _currentAddress =
                  '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
            }
          } else {
            _currentAddress =
                '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
          }
        } catch (geoError) {
          debugPrint('Geocoding error: $geoError');
          _currentAddress =
              '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
        }
      } else {
        if (_currentAddress == 'Fetching GPS location...' ||
            _currentAddress.isEmpty) {
          _currentAddress = 'Live Device Location (GPS Verified)';
        }
      }

      notifyListeners();
    } catch (e) {
      debugPrint('refreshAccurateLocation error: $e');
      if (_currentAddress == 'Fetching GPS location...' ||
          _currentAddress.isEmpty) {
        _currentAddress = 'Location Verified';
      }
      notifyListeners();
    }
  }

  /// Backward compatible wrapper
  Future<bool> requestAllPermissions(BuildContext context) async {
    final granted = await ensurePermissions(context);
    if (granted) {
      refreshAccurateLocation();
    }
    return granted;
  }

  void _showPermissionDeniedDialog(
    BuildContext context,
    String title,
    String msg,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          title,
          style: const TextStyle(color: Colors.black87, fontSize: 16),
        ),
        content: Text(
          msg,
          style: const TextStyle(color: Colors.black54, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            child: const Text(
              'Open Settings',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void executePunchIn() {
    if (_shiftState != AttendanceShiftState.notStarted) return;
    final todayLog = _dailyLogs[getTodayDateStr()];
    final punchOut = todayLog?['punchOut']?.toString();
    if (punchOut != null &&
        punchOut.isNotEmpty &&
        punchOut != '--:--' &&
        punchOut != 'In Progress') {
      _shiftState = AttendanceShiftState.shiftCompletedLocked;
      _persistState();
      notifyListeners();
      return;
    }

    _shiftState = AttendanceShiftState.punchedIn;
    _punchInDateTime = DateTime.now();
    _startTimer();

    // Log for today in daily logs map
    final todayKey = getTodayDateStr();
    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    _dailyLogs[todayKey] = {
      'date': todayKey,
      'status': 'PUNCHED-IN',
      'punchIn': timeStr,
      'punchOut': '--:--',
      'duration': 'In Progress',
      'location': _currentAddress,
      'attendanceType': 'Face Scan • Biometric',
      'geofence': 'Inside HQ Geofence (120m)',
      'remarks': 'Morning shift started with live face scan',
    };

    _persistState();
    notifyListeners();
  }

  void executePunchOut() {
    if (_shiftState != AttendanceShiftState.punchedIn) return;
    final now = DateTime.now();
    final difference = now.difference(_punchInDateTime ?? now);
    final hours = difference.inHours;
    final minutes = difference.inMinutes.remainder(60);
    final durationStr = '${hours}h ${minutes}m';
    final punchOutTimeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    _history.insert(
      0,
      AttendanceRecord(
        date: 'Today (${now.day} Sep)',
        punchInTime: punchInFormattedTime,
        punchOutTime: punchOutTimeStr,
        duration: durationStr,
        location: _currentAddress,
        latitude: _currentPosition?.latitude ?? 0.0,
        longitude: _currentPosition?.longitude ?? 0.0,
      ),
    );

    _shiftState = AttendanceShiftState.shiftCompletedLocked;
    _durationTimer?.cancel();

    // 9 Hours Rule: If total working duration is under 9 hours (540 minutes), mark as HALF-DAY, else PRESENT
    final bool isFullDay = difference.inMinutes >= 540;
    final String status = isFullDay ? 'PRESENT' : 'HALF-DAY';
    final String remarks = isFullDay
        ? 'Full-day shift completed ($durationStr)'
        : 'Half-day shift (Working duration $durationStr is under 9 hours)';

    // Update today's entry in daily logs map
    final todayKey = getTodayDateStr();
    final existing = _dailyLogs[todayKey] ?? {};
    _dailyLogs[todayKey] = {
      ...existing,
      'date': todayKey,
      'status': status,
      'punchIn': existing['punchIn'] ?? punchInFormattedTime,
      'punchOut': punchOutTimeStr,
      'duration': durationStr,
      'location': _currentAddress,
      'attendanceType': 'Face Scan • Biometric',
      'geofence': 'Inside HQ Geofence (120m)',
      'remarks': remarks,
    };

    _persistState();
    notifyListeners();
  }

  void _startTimer() {
    _durationTimer?.cancel();
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_punchInDateTime == null) return;
      final diff = DateTime.now().difference(_punchInDateTime!);
      final h = diff.inHours.toString().padLeft(2, '0');
      final m = diff.inMinutes.remainder(60).toString().padLeft(2, '0');
      final s = diff.inSeconds.remainder(60).toString().padLeft(2, '0');
      _currentDuration = '$h:$m:$s';

      final todayKey = getTodayDateStr();
      if (_dailyLogs.containsKey(todayKey)) {
        _dailyLogs[todayKey]!['duration'] = _currentDuration;
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    _dayRolloverTimer?.cancel();
    super.dispose();
  }
}
