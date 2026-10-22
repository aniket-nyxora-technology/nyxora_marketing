import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/user_profile_manager.dart';
import '../../../services/nyxora_marketing_api_service.dart';

class EmployeeDataService {
  static final EmployeeDataService instance = EmployeeDataService._();
  EmployeeDataService._();
  static final NyxoraMarketingApiService _api = NyxoraMarketingApiService();
  static final ValueNotifier<String?> apiErrorNotifier = ValueNotifier(null);

  static const String _profileCacheKey = 'sales_flow_employee_profile_v1';
  static const String _profileCacheEmailKey =
      'sales_flow_employee_profile_email_v1';
  static const String _sodCacheKey = 'sales_flow_sod_history_v1';
  static const String _eodCacheKey = 'sales_flow_eod_history_v1';
  static const String _ticketsCacheKey = 'sales_flow_tickets_v1';
  static const String _tasksCacheKey = 'employee_portal_tasks_v1';
  static const String _targetsCacheKey = 'sales_flow_targets_v1';
  static const String _assetsCacheKey = 'employee_portal_assets_v1';
  static const String _projectsCacheKey = 'employee_portal_projects_v1';
  static const String _payrollCacheKey = 'employee_portal_payroll_v1';
  static const String _announcementsCacheKey =
      'employee_portal_announcements_v1';
  static const String _compensationCacheKey = 'employee_portal_compensation_v1';
  static const Map<String, String> _sampleProfileValues = {
    'role': 'Senior Sales Executive',
    'phone': '+91 98765 43210',
    'date_of_joining': 'January 15, 2024',
    'department': 'Sales & Field Operations',
    'employment_type': 'Full-Time (Permanent)',
    'address': 'Flat 402, Skyline Residency, Sector 62, Noida, UP - 201301',
    'emergency_contact': 'Rahul Sharma (Brother) • +91 91234 56789',
    'status': 'Active • Field Operations',
  };

  // =========================================================
  // 1. EMPLOYEE PROFILE STATE
  // =========================================================
  static final Map<String, dynamic> _defaultProfile = {
    'name': '',
    'role': '',
    'emp_id': '',
    'email': '',
    'phone': '',
    'date_of_joining': '',
    'department': '',
    'employment_type': '',
    'address': '',
    'emergency_contact': '',
    'avatar_url': '',
    'status': '',
  };

  static final ValueNotifier<Map<String, dynamic>> profileNotifier =
      ValueNotifier<Map<String, dynamic>>(
        Map<String, dynamic>.from(_defaultProfile),
      );

  static Map<String, dynamic> get currentProfile => profileNotifier.value;
  static String get employeeName =>
      profileNotifier.value['name']?.toString() ?? 'Employee';
  static String get employeeCode =>
      profileNotifier.value['emp_id']?.toString() ?? '';
  static String get avatarUrl =>
      profileNotifier.value['avatar_url']?.toString() ?? '';

  static Future<void> initialize() async {
    final apiProfile = await UserProfileManager.initialize();
    await _loadProfileFromCache();
    if (apiProfile != null && apiProfile.isNotEmpty) {
      profileNotifier.value = {...profileNotifier.value, ...apiProfile};
      await _saveProfileToCache();
    }
    await _loadSodFromCache();
    await _loadEodFromCache();
    await _loadTasksFromCache();
    await _loadTicketsFromCache();
    await _loadAssetsFromCache();
    await _loadProjectsFromCache();
    await _loadPayrollFromCache();
    await _loadAnnouncementsFromCache();
    await _loadCompensationFromCache();
    await _loadResignationFromCache();
    await _loadTargetsFromCache();
    await refreshEmployeePortalData();
    if ((apiProfile == null || apiProfile.isEmpty) &&
        apiErrorNotifier.value == null) {
      apiErrorNotifier.value =
          'Employee profile could not be refreshed; showing saved information.';
    }
  }

  static Map<String, dynamic> _map(dynamic value) =>
      value is Map<String, dynamic>
      ? value
      : value is Map
      ? Map<String, dynamic>.from(value)
      : <String, dynamic>{};

  static Map<String, dynamic> _record(
    Map<String, dynamic> response, {
    List<String> keys = const [
      'item',
      'record',
      'task',
      'ticket',
      'asset',
      'project',
      'plan',
      'report',
      'resignation',
    ],
  }) {
    final data = _map(response['data'] ?? response);
    for (final key in keys) {
      if (data[key] is Map) return _map(data[key]);
    }
    return data;
  }

  static String _userScopedCacheKey(SharedPreferences prefs, String key) {
    final email = prefs
        .getString('att_current_user_email')
        ?.trim()
        .toLowerCase();
    final userScope = email == null || email.isEmpty
        ? 'anonymous'
        : base64Url.encode(utf8.encode(email));
    return '$key:$userScope';
  }

  static List<Map<String, dynamic>> _items(
    Map<String, dynamic> response, {
    List<String> keys = const [
      'items',
      'records',
      'tasks',
      'plans',
      'projects',
      'assets',
      'tickets',
      'payroll',
      'announcements',
      'endOfDayReports',
      'eodReports',
      'payslips',
      'reports',
    ],
  }) {
    dynamic value = response['data'] ?? response;
    if (value is Map) {
      final nested = Map<String, dynamic>.from(value);
      for (final key in keys) {
        if (nested[key] is List) {
          value = nested[key];
          break;
        }
      }
      if (value is Map) {
        final map = Map<String, dynamic>.from(value);
        for (final key in keys) {
          if (map[key] is List) {
            value = map[key];
            break;
          }
        }
        if (value is Map) {
          for (final key in const [
            'item',
            'record',
            'task',
            'plan',
            'report',
            'project',
            'asset',
            'ticket',
          ]) {
            if (map[key] is Map) {
              value = map[key];
              break;
            }
          }
        }
      }
    }
    if (value is List) return value.map(_map).toList();
    if (value is Map && value.isNotEmpty && !value.containsKey('success')) {
      return [_map(value)];
    }
    return [];
  }

  static bool _succeeded(Map<String, dynamic> response) {
    final status = response['status'];
    return response['success'] != false &&
        status != 'error' &&
        !(status is num && status >= 400);
  }

  static Future<bool> _runApi(
    String operation,
    Future<void> Function() action,
  ) async {
    try {
      await action();
      return true;
    } catch (error) {
      apiErrorNotifier.value = '$operation failed: $error';
      debugPrint('Employee portal $operation error: $error');
      return false;
    }
  }

  static Future<void> refreshEmployeePortalData() async {
    apiErrorNotifier.value = null;
    await Future.wait([
      _refreshStartOfDay(),
      _refreshEndOfDay(),
      _refreshTasks(),
      _refreshAssets(),
      _refreshProjects(),
      _refreshPayroll(),
      _refreshAnnouncements(),
      _refreshHelpDesk(),
      _refreshResignation(),
    ]);
  }

  static Future<bool> refreshEndOfDayData() => _refreshEndOfDay();

  static Future<bool> refreshPayrollData() => _refreshPayroll();

  static Future<bool> refreshAnnouncements() => _refreshAnnouncements();

  static Future<bool> _refreshStartOfDay() => _runApi('Start of Day', () async {
    final response = await _api.getEmployeeStartOfDay();
    if (!_succeeded(response))
      throw Exception(response['message'] ?? 'Request failed');
    sodPlansNotifier.value = _items(
      response,
      keys: const ['items', 'records', 'plans', 'tasks'],
    ).map(_normalizeSod).toList();
    await _saveSodToCache();
  });

  static Map<String, dynamic> _normalizeSod(Map<String, dynamic> item) => {
    ...item,
    'id': item['id'] ?? item['taskId'] ?? '',
    'title': item['title'] ?? item['name'] ?? '',
    'plan': item['plan'] ?? item['description'] ?? '',
    'date': item['date'] ?? item['workDate'] ?? '',
    'estimatedHours': item['estimatedHours'] ?? item['hours'] ?? 0,
    'priority': _displayStatus(item['priority'] ?? 'Medium'),
    'status': _sodDisplayStatus(item['status'] ?? 'Planned'),
  };

  static String _sodDisplayStatus(dynamic value) {
    switch ((value ?? '').toString().toUpperCase().replaceAll(' ', '_')) {
      case 'TODO':
      case 'PLANNED':
        return 'Planned';
      case 'IN_PROGRESS':
        return 'In Progress';
      case 'COMPLETED':
        return 'Completed';
      default:
        return _displayStatus(value);
    }
  }

  static Future<bool> _refreshEndOfDay() => _runApi('End of Day', () async {
    final response = await _api.getEmployeeEndOfDay();
    if (!_succeeded(response))
      throw Exception(response['message'] ?? 'Request failed');
    eodReportsNotifier.value = _items(
      response,
      keys: const [
        'items',
        'records',
        'reports',
        'endOfDayReports',
        'eodReports',
      ],
    ).map(_normalizeEod).toList();
    await _saveEodToCache();
  });

  static Map<String, dynamic> _normalizeEod(Map<String, dynamic> item) {
    final report =
        item['report'] ?? item['summary'] ?? item['description'] ?? '';
    final reportLines = report
        .toString()
        .split('\n')
        .map((line) => line.trim())
        .toList();
    String extractReportSection(String label) {
      final matching = reportLines.where(
        (line) => line.toLowerCase().startsWith('$label:'.toLowerCase()),
      );
      return matching.isEmpty
          ? ''
          : matching.first.substring(label.length + 1).trim();
    }

    return {
      ...item,
      'id': item['id'] ?? item['reportId'] ?? item['eodId'] ?? '',
      'date':
          item['date'] ??
          item['workDate'] ??
          item['reportDate'] ??
          item['createdAt'] ??
          '',
      'summary':
          item['summary'] ??
          reportLines.firstWhere(
            (line) =>
                line.isNotEmpty &&
                !line.toLowerCase().startsWith('achievements:') &&
                !line.toLowerCase().startsWith('plan for tomorrow:') &&
                !line.toLowerCase().startsWith('hours worked:'),
            orElse: () => report.toString(),
          ),
      'achievements':
          item['achievements'] ??
          item['keyAchievements'] ??
          extractReportSection('Achievements'),
      'challenges':
          item['challenges'] ?? item['blockers'] ?? item['roadblocks'] ?? '',
      'planForTomorrow':
          item['planForTomorrow'] ??
          item['tomorrowPlan'] ??
          item['actionAgenda'] ??
          extractReportSection('Plan for tomorrow'),
      'hoursWorked':
          item['hoursWorked'] ??
          item['totalHours'] ??
          item['hours'] ??
          extractReportSection('Hours worked'),
    };
  }

  static Future<bool> _refreshTasks() => _runApi('Tasks', () async {
    final response = await _api.getEmployeeTasks();
    if (!_succeeded(response))
      throw Exception(response['message'] ?? 'Request failed');
    tasksNotifier.value =
        _items(response, keys: const ['items', 'records', 'tasks'])
            .map(
              (item) => {
                ...item,
                'id': item['id'] ?? item['taskId'] ?? '',
                'title': item['title'] ?? item['name'] ?? '',
                'category': item['category'] ?? '',
                'dueDate': item['dueDate'] ?? '',
                'status': _displayStatus(item['status'] ?? 'TODO')
                    .toUpperCase()
                    .replaceAll(' ', '_'),
                'priority': _displayStatus(item['priority'] ?? 'MEDIUM')
                    .toUpperCase(),
              },
            )
            .toList();
    await _saveTasksToCache();
  });

  static Future<bool> _refreshAssets() => _runApi('Assets', () async {
    final response = await _api.getEmployeeAssets();
    if (!_succeeded(response))
      throw Exception(response['message'] ?? 'Request failed');
    assetsNotifier.value = _items(
      response,
      keys: const ['items', 'records', 'assets'],
    ).map(_normalizeAsset).toList();
    await _saveList(_assetsCacheKey, assetsNotifier.value);
  });

  static Map<String, dynamic> _normalizeAsset(Map<String, dynamic> item) => {
    ...item,
    'id': item['id'] ?? item['assetId'] ?? '',
    'title': item['title'] ?? item['name'] ?? '',
    'assetId': (item['assetId'] ?? item['id'] ?? '').toString(),
    'assignedDate': item['assignedDate'] ?? item['assignedAt'] ?? '',
    'type': item['type'] ?? item['category'] ?? 'Asset',
    'status': _displayStatus(item['status'] ?? 'Active'),
  };

  static Future<bool> _refreshProjects() => _runApi('Projects', () async {
    final response = await _api.getEmployeeProjects();
    if (!_succeeded(response))
      throw Exception(response['message'] ?? 'Request failed');
    projectsNotifier.value =
        _items(response, keys: const ['items', 'records', 'projects']).map((
          item,
        ) {
          final progress = item['progressValue'] ?? item['progress'] ?? 0;
          final progressValue = progress is num
              ? progress
              : double.tryParse(
                      progress.toString().replaceAll('%', '').trim(),
                    ) ??
                    0;
          return {
            ...item,
            'id': item['id'] ?? item['projectId'] ?? '',
            'title': item['title'] ?? item['name'] ?? '',
            'description': item['description'] ?? '',
            'progressValue': progressValue,
            'status': _displayStatus(item['status'] ?? 'Active'),
          };
        }).toList();
    await _saveList(_projectsCacheKey, projectsNotifier.value);
  });

  static Future<bool> _refreshPayroll() => _runApi('Payroll', () async {
    debugPrint('Payroll API: Calling getEmployeePayroll()');
    final response = await _api.getEmployeePayroll();
    debugPrint('Payroll API Response: $response');
    if (!_succeeded(response))
      throw Exception(response['message'] ?? 'Request failed');
    
    // Extract employee data for compensation details
    final employee = response['employee'];
    if (employee is Map) {
      // Try to extract compensation from employee, or use empty if not available
      final compensation = {
        'annualCtc': employee['annualCtc'] ?? employee['ctc'] ?? '',
        'monthlyGross': employee['monthlyGross'] ?? employee['grossSalary'] ?? '',
        'basicSalary': employee['basicSalary'] ?? employee['basic'] ?? '',
        'currency': employee['currency'] ?? 'INR',
        'effectiveDate': employee['effectiveDate'] ?? employee['salaryEffectiveDate'] ?? '',
      };
      // Only update if we have actual compensation data
      if (compensation.values.any((v) => v != null && v.toString().isNotEmpty)) {
        compensationNotifier.value = compensation;
        await _saveList(_compensationCacheKey, [compensationNotifier.value]);
      }
      debugPrint('Payroll Compensation: ${compensationNotifier.value}');
    }
    
    // Extract payslips array
    final payrollItems = _items(
      response,
      keys: const [
        'payslips',
        'items',
        'records',
        'payroll',
        'payrollRecords',
        'salarySlips',
        'salaryRecords',
      ],
    ).map(_normalizePayroll).toList();
    debugPrint('Payroll Items Count: ${payrollItems.length}');
    payrollNotifier.value = payrollItems;
    await _saveList(_payrollCacheKey, payrollNotifier.value);
  });

  static double _numericValue(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(
          value?.toString().replaceAll(',', '').trim() ?? '',
        ) ??
        0;
  }

  static Map<String, dynamic> _findNamedMap(
    Map<String, dynamic> source,
    List<String> names, {
    int depth = 0,
  }) {
    if (depth > 5) return {};
    for (final name in names) {
      if (source[name] is Map) return _map(source[name]);
    }
    for (final value in source.values) {
      if (value is Map) {
        final found = _findNamedMap(_map(value), names, depth: depth + 1);
        if (found.isNotEmpty) return found;
      }
    }
    return {};
  }

  static Map<String, dynamic> _normalizePayroll(Map<String, dynamic> item) {
    // Extract payroll run info if available
    final payrollRun = item['payrollRun'] is Map ? item['payrollRun'] : {};
    final month = payrollRun['month'] ?? item['month'];
    final year = payrollRun['year'] ?? item['year'];
    
    // Calculate total deductions from deductions map
    final deductions = item['deductions'] is Map 
        ? (item['deductions'] as Map).values.fold(0.0, (sum, val) => sum + _numericValue(val))
        : _numericValue(item['totalDeductions'] ?? item['deductionAmount']);
    
    // Calculate total earnings from earnings map
    final earnings = item['earnings'] is Map
        ? (item['earnings'] as Map).values.fold(0.0, (sum, val) => sum + _numericValue(val))
        : _numericValue(item['grossEarnings'] ?? item['grossSalary'] ?? item['basicSalary']);
    
    return {
      ...item,
      'id': item['id'] ?? item['payrollId'] ?? item['payslipId'] ?? '',
      'payPeriod': month != null && year != null
          ? '$month/$year'
          : (item['payPeriod'] ?? item['period'] ?? item['salaryMonth'] ?? ''),
      'gross': _numericValue(
        item['grossAmount'] ?? item['gross'] ?? earnings,
      ),
      'deductions': _numericValue(
        item['totalDeduction'] ?? item['deductions'] ?? deductions,
      ),
      'net': _numericValue(
        item['netAmount'] ?? item['net'] ?? item['netPay'] ?? item['netSalary'],
      ),
      'status': (item['paymentStatus'] ?? item['status'] ?? payrollRun['status'] ?? 'PROCESSING')
          .toString()
          .toUpperCase(),
      'payrollRunStatus': (payrollRun['status'] ?? 'DRAFT').toString().toUpperCase(),
      'transactionRef': item['transactionRef'] ?? '',
      'createdAt': item['createdAt'] ?? '',
      'bankAccount':
          item['bankAccount'] ??
          item['accountNumber'] ??
          item['maskedAccountNumber'] ??
          '',
      'pan': item['pan'] ?? item['panNumber'] ?? item['taxId'] ?? '',
      'payslipUrl':
          item['pdfUrl'] ?? item['payslipUrl'] ?? item['payslip_url'] ?? item['documentUrl'] ?? '',
      'paymentDate': item['paymentDate'] ?? '',
      'date': item['paymentDate'] ?? item['date'] ?? '',
      'totalDays': item['totalDays'] ?? '',
      'presentDays': item['presentDays'] ?? '',
      'absentDays': item['absentDays'] ?? '',
      'leaveDays': item['leaveDays'] ?? '',
    };
  }

  static Future<bool> _refreshAnnouncements() =>
      _runApi('Company announcements', () async {
        final response = await _api.getAnnouncements(status: 'all', limit: 100);
        if (!_succeeded(response)) {
          throw Exception(response['message'] ?? 'Request failed');
        }
        announcementsNotifier.value = _items(
          response,
          keys: const [
            'items',
            'records',
            'announcements',
            'news',
            'notices',
            'companyAnnouncements',
            'companyNews',
          ],
        ).map(_normalizeAnnouncement).toList();
        await _saveList(_announcementsCacheKey, announcementsNotifier.value);
      });

  static Map<String, dynamic> _normalizeAnnouncement(
    Map<String, dynamic> item,
  ) => {
    ...item,
    'id': item['id'] ?? item['announcementId'] ?? item['noticeId'] ?? '',
    'title': item['title'] ?? item['subject'] ?? item['name'] ?? '',
    'description':
        item['description'] ?? item['content'] ?? item['message'] ?? '',
    'date':
        item['date'] ??
        item['publishDate'] ??
        item['publishedAt'] ??
        item['createdAt'] ??
        item['announcementDate'] ??
        '',
    'tag':
        item['tag'] ??
        item['category'] ??
        item['type'] ??
        item['priority'] ??
        'NOTICE',
    'status': item['status'] ?? 'published',
    'pinned': item['pinned'] == true,
    'type': item['type'] ?? item['category'] ?? 'general',
    'priority': item['priority'] ?? 'medium',
    'author': item['author'] ?? '',
    'tags': item['tags'] ?? const <String>[],
  };

  static Future<bool> _refreshHelpDesk() => _runApi('Help Desk', () async {
    final response = await _api.getEmployeeHelpDesk();
    if (!_succeeded(response))
      throw Exception(response['message'] ?? 'Request failed');
    ticketsNotifier.value =
        _items(response, keys: const ['items', 'records', 'tickets'])
            .map(
              (item) => {
                'id': (item['id'] ?? item['ticketId'] ?? '').toString(),
                'category': (item['category'] ?? 'General').toString(),
                'subject': (item['subject'] ?? '').toString(),
                'description': (item['description'] ?? '').toString(),
                'status': _displayStatus(item['status'] ?? 'Open'),
                'date': (item['date'] ?? item['createdAt'] ?? '').toString(),
              },
            )
            .toList();
    await _saveTicketsToCache();
  });

  static Future<bool> _refreshResignation() => _runApi('Resignation', () async {
    final response = await _api.getEmployeeResignation();
    if (!_succeeded(response))
      throw Exception(response['message'] ?? 'Request failed');
    final rawData = response['data'];
    final data = rawData == null || (rawData is List && rawData.isEmpty)
        ? <String, dynamic>{}
        : _record(response);
    final status = (data['status'] ?? '').toString();
    final normalizedStatus = status.toUpperCase().replaceAll(' ', '_');
    final notSubmittedStatuses = {
      '',
      'NONE',
      'NOT_APPLIED',
      'NOT_SUBMITTED',
      'WITHDRAWN',
      'CANCELLED',
      'CANCELED',
    };
    resignationNotifier.value = {
      ...data,
      'isApplied': data.containsKey('isApplied')
          ? data['isApplied'] == true
          : !notSubmittedStatuses.contains(normalizedStatus),
      'reason': data['reason'] ?? data['reasonCategory'] ?? '',
      'proposedLastWorkingDay':
          data['proposedLastWorkingDay'] ?? data['lastWorkingDay'] ?? '',
      'comments': data['comments'] ?? data['detailedReason'] ?? '',
      'submissionDate': data['submissionDate'] ?? data['submittedAt'] ?? '',
      'referenceId': data['referenceId'] ?? data['id'] ?? '',
    };
    await _saveResignationToCache();
  });

  static String _displayStatus(dynamic value) {
    final text = (value ?? '').toString().replaceAll('_', ' ').toLowerCase();
    return text
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  static Future<void> _loadProfileFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_profileCacheKey);
      if (cached != null && cached.isNotEmpty) {
        final activeEmail = prefs
            .getString('att_current_user_email')
            ?.trim()
            .toLowerCase();
        final cachedEmail = prefs
            .getString(_profileCacheEmailKey)
            ?.trim()
            .toLowerCase();
        if (activeEmail != null &&
            activeEmail.isNotEmpty &&
            cachedEmail != activeEmail) {
          profileNotifier.value = Map<String, dynamic>.from(_defaultProfile);
          return;
        }
        final decoded = Map<String, dynamic>.from(jsonDecode(cached) as Map);
        decoded.removeWhere((key, value) {
          final sampleValue = _sampleProfileValues[key];
          if (sampleValue != null && value.toString().trim() == sampleValue) {
            return true;
          }
          if (value.toString().trim() == 'Rohan Sharma' ||
              value.toString().trim() == 'EMP-1048' ||
              value.toString().trim() == 'rohan.sharma@nyxora.com' ||
              value.toString().contains('photo-1534528741775-53994a69daeb')) {
            return true;
          }
          return false;
        });
        final cachedAvatar = UserProfileManager.resolveAvatarUrl(
          decoded['avatar_url'],
        );
        if (cachedAvatar != null) decoded['avatar_url'] = cachedAvatar;
        profileNotifier.value = {...profileNotifier.value, ...decoded};
      }
    } catch (e) {
      debugPrint('EmployeeDataService load profile error: $e');
    }
  }

  static Future<bool> syncProfileFromApi() async {
    final syncedProfile = await UserProfileManager.syncWithApi();
    if (syncedProfile == null || syncedProfile.isEmpty) return false;

    profileNotifier.value = {...profileNotifier.value, ...syncedProfile};
    await _saveProfileToCache();
    return true;
  }

  static Future<bool> changePortalPassword({
    required String email,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _api.resetMarketingPassword(
        email: email,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      if (!_succeeded(response)) {
        throw Exception(response['message'] ?? 'Request failed');
      }
      apiErrorNotifier.value = null;
      return true;
    } catch (error) {
      apiErrorNotifier.value = 'Password could not be updated: $error';
      return false;
    }
  }

  static Future<bool> requestPortalPasswordReset(String email) async {
    try {
      final response = await _api.requestMarketingPasswordReset(email: email);
      if (!_succeeded(response)) {
        throw Exception(response['message'] ?? 'Request failed');
      }
      apiErrorNotifier.value = null;
      return true;
    } catch (error) {
      apiErrorNotifier.value = 'Password reset could not be requested: $error';
      return false;
    }
  }

  static void updateProfile(Map<String, dynamic> newFields) {
    profileNotifier.value = {...profileNotifier.value, ...newFields};
    _saveProfileToCache();
  }

  static Future<void> _saveProfileToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _profileCacheKey,
        jsonEncode(profileNotifier.value),
      );
      final email = prefs.getString('att_current_user_email');
      if (email != null && email.trim().isNotEmpty) {
        await prefs.setString(
          _profileCacheEmailKey,
          email.trim().toLowerCase(),
        );
      }
    } catch (e) {
      debugPrint('EmployeeDataService save profile error: $e');
    }
  }

  // =========================================================
  // 2. START OF DAY (SOD) PLANS
  // =========================================================
  static final ValueNotifier<List<Map<String, dynamic>>> sodPlansNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  static Future<void> _loadSodFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_userScopedCacheKey(prefs, _sodCacheKey));
      if (cached != null && cached.isNotEmpty) {
        final decoded = (jsonDecode(cached) as List)
            .cast<Map<String, dynamic>>();
        sodPlansNotifier.value = decoded;
      }
    } catch (e) {
      debugPrint('EmployeeDataService load SOD error: $e');
    }
  }

  static Future<bool> addStartOfDayPlan(Map<String, dynamic> newPlan) async {
    try {
      final date = DateTime.now();
      final response = await _api.createEmployeeStartOfDay({
        'workDate':
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        'title': newPlan['title'],
        'description': newPlan['plan'],
        'priority': (newPlan['priority'] ?? 'Medium').toString().toUpperCase(),
        'status': _serverStatus(newPlan['status']),
      });
      if (!_succeeded(response))
        throw Exception(response['message'] ?? 'Request failed');
      final created = _record(
        response,
        keys: const ['item', 'record', 'plan', 'task'],
      );
      sodPlansNotifier.value = [
        _normalizeSod({...newPlan, ...created}),
        ...sodPlansNotifier.value,
      ];
      await _saveSodToCache();
      apiErrorNotifier.value = null;
      return true;
    } catch (error) {
      apiErrorNotifier.value = 'Start of Day plan could not be saved: $error';
      return false;
    }
  }

  static void _updateStartOfDayPlanLocally(
    String id,
    Map<String, dynamic> changes,
  ) {
    final updated = sodPlansNotifier.value.map((item) {
      if (item['id'].toString() == id) {
        return {...item, ...changes};
      }
      return item;
    }).toList();
    sodPlansNotifier.value = updated;
    _saveSodToCache();
  }

  static Future<bool> updateStartOfDayPlanStatus(
    String id,
    String newStatus,
  ) async {
    final numericId = int.tryParse(id);
    if (numericId == null) {
      apiErrorNotifier.value = 'Cannot update this plan: the server did not provide a numeric plan ID.';
      return false;
    }
    try {
      final response = await _api.patchEmployeeStartOfDay({
        'id': numericId,
        'status': _serverStatus(newStatus),
      });
      if (!_succeeded(response))
        throw Exception(response['message'] ?? 'Request failed');
    } catch (error) {
      apiErrorNotifier.value =
          'Start of Day status could not be updated: $error';
      return false;
    }
    final now = DateTime.now();
    final timeString =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final Map<String, dynamic> changes = {'status': newStatus};
    if (newStatus == 'In Progress') {
      changes['startedAt'] = timeString;
    } else if (newStatus == 'Completed') {
      changes['completedAt'] = timeString;
    }
    _updateStartOfDayPlanLocally(id, changes);
    apiErrorNotifier.value = null;
    return true;
  }

  static String _serverStatus(dynamic status) {
    switch ((status ?? '').toString().toLowerCase()) {
      case 'planned':
      case 'todo':
        return 'TODO';
      case 'in progress':
      case 'in_progress':
        return 'IN_PROGRESS';
      case 'completed':
        return 'COMPLETED';
      default:
        return (status ?? 'TODO').toString().toUpperCase();
    }
  }

  static Future<void> _saveSodToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _userScopedCacheKey(prefs, _sodCacheKey),
        jsonEncode(sodPlansNotifier.value),
      );
    } catch (e) {
      debugPrint('EmployeeDataService save SOD error: $e');
    }
  }

  // =========================================================
  // 3. END OF DAY (EOD) REPORTS
  // =========================================================
  static final ValueNotifier<List<Map<String, dynamic>>> eodReportsNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  static Future<void> _loadEodFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_userScopedCacheKey(prefs, _eodCacheKey));
      if (cached != null && cached.isNotEmpty) {
        final decoded = (jsonDecode(cached) as List)
            .cast<Map<String, dynamic>>();
        eodReportsNotifier.value = decoded;
      }
    } catch (e) {
      debugPrint('EmployeeDataService load EOD error: $e');
    }
  }

  static Future<bool> submitEndOfDayReport(
    Map<String, dynamic> newReport,
  ) async {
    try {
      final date = DateTime.now();
      final reportText = [
        newReport['summary'],
        if ((newReport['achievements'] ?? '').toString().trim().isNotEmpty)
          'Achievements: ${newReport['achievements']}',
        if ((newReport['planForTomorrow'] ?? '').toString().trim().isNotEmpty)
          'Plan for tomorrow: ${newReport['planForTomorrow']}',
        if (newReport['hoursWorked'] != null)
          'Hours worked: ${newReport['hoursWorked']}',
      ].join('\n');
      final response = await _api.createEmployeeEndOfDay({
        'workDate':
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        'report': reportText,
        if ((newReport['challenges'] ?? '').toString().trim().isNotEmpty)
          'blockers': newReport['challenges'],
      });
      if (!_succeeded(response))
        throw Exception(response['message'] ?? 'Request failed');
      eodReportsNotifier.value = [
        {
          ...newReport,
          ..._record(response, keys: const ['item', 'record', 'report']),
        },
        ...eodReportsNotifier.value,
      ];
      await _saveEodToCache();
      apiErrorNotifier.value = null;
      return true;
    } catch (error) {
      apiErrorNotifier.value =
          'End of Day report could not be submitted: $error';
      return false;
    }
  }

  static Future<void> _saveEodToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _userScopedCacheKey(prefs, _eodCacheKey),
        jsonEncode(eodReportsNotifier.value),
      );
    } catch (e) {
      debugPrint('EmployeeDataService save EOD error: $e');
    }
  }

  // =========================================================
  // 4. ATTENDANCE PERSONNEL RECORDS
  // =========================================================
  static final List<Map<String, dynamic>> attendancePersonnelRecords = [
    {
      'id': 'EMP-1048',
      'name': 'Rohan Sharma',
      'designation': 'Senior Sales Executive',
      'division': 'Sales',
      'status': 'PRESENT',
      'records': '1/1',
      'attendanceType': 'Face Scan',
      'checkIn': '09:15 AM',
      'checkOut': '06:45 PM',
      'location': 'HQ - Sector 62, Noida',
    },
    {
      'id': 'EMP-1042',
      'name': 'Aarav Sharma',
      'designation': 'Enterprise Account Lead',
      'division': 'Sales',
      'status': 'PRESENT',
      'records': '1/1',
      'attendanceType': 'Biometric',
      'checkIn': '09:28 AM',
      'checkOut': '06:15 PM',
      'location': 'HQ - Sector 62, Noida',
    },
    {
      'id': 'EMP-1088',
      'name': 'Priya Nair',
      'designation': 'Field Sales Specialist',
      'division': 'Field Operations',
      'status': 'PRESENT',
      'records': '1/1',
      'attendanceType': 'Mobile GPS',
      'checkIn': '09:42 AM',
      'checkOut': '06:30 PM',
      'location': 'Regional Office (South)',
    },
    {
      'id': 'EMP-1104',
      'name': 'Vikram Mehra',
      'designation': 'Solutions Architect',
      'division': 'Technical Sales',
      'status': 'HALF-DAY',
      'records': '1/1',
      'attendanceType': 'Face Scan',
      'checkIn': '09:30 AM',
      'checkOut': '01:30 PM',
      'location': 'HQ - Sector 62, Noida',
    },
    {
      'id': 'EMP-1112',
      'name': 'Ananya Roy',
      'designation': 'Customer Success Specialist',
      'division': 'Support',
      'status': 'ON LEAVE',
      'records': '0/1',
      'attendanceType': 'Leave Portal',
      'checkIn': '--:--',
      'checkOut': '--:--',
      'location': 'Planned Annual Leave',
    },
  ];

  // =========================================================
  // 5. PAYROLL & COMPENSATION RECORDS
  // =========================================================
  static final List<Map<String, dynamic>> payrollRecords = [
    {
      'id': 'PAY-2026-09',
      'name': 'Rohan Sharma',
      'empCode': 'EMP-1048',
      'division': 'Sales & Field Operations',
      'gross': 65000.0,
      'deductions': 4800.0,
      'net': 60200.0,
      'status': 'PAID',
      'payPeriod': 'August 2026',
      'bankAccount': 'HDFC Bank •••• 4021',
      'pan': 'ABCDE1234F',
    },
    {
      'id': 'PAY-2026-08',
      'name': 'Rohan Sharma',
      'empCode': 'EMP-1048',
      'division': 'Sales & Field Operations',
      'gross': 65000.0,
      'deductions': 4800.0,
      'net': 60200.0,
      'status': 'PAID',
      'payPeriod': 'July 2026',
      'bankAccount': 'HDFC Bank •••• 4021',
      'pan': 'ABCDE1234F',
    },
    {
      'id': 'PAY-2026-10',
      'name': 'Rohan Sharma',
      'empCode': 'EMP-1048',
      'division': 'Sales & Field Operations',
      'gross': 68000.0,
      'deductions': 5100.0,
      'net': 62900.0,
      'status': 'PROCESSING',
      'payPeriod': 'September 2026',
      'bankAccount': 'HDFC Bank •••• 4021',
      'pan': 'ABCDE1234F',
    },
  ];

  // =========================================================
  // 6. OFFICIAL VERIFIED DOCUMENTS
  // =========================================================
  static final List<Map<String, String>> employeeDocuments = [
    {
      'filename': 'Employment_Offer_Letter.pdf',
      'subtitle': 'Verified Official Contract • Signed Jan 15, 2024 • 1.8 MB',
      'type': 'HR Contract',
    },
    {
      'filename': 'Salary_Slip_August_2026.pdf',
      'subtitle': 'Generated on Aug 31, 2026 • Verified by Accounts • 450 KB',
      'type': 'Payslip',
    },
    {
      'filename': 'Form_16_Tax_Declaration_FY26.pdf',
      'subtitle': 'Verified by Finance Dept • 820 KB',
      'type': 'Tax Document',
    },
    {
      'filename': 'Non_Disclosure_Agreement_NDA.pdf',
      'subtitle': 'Signed on Onboarding • 1.2 MB',
      'type': 'Legal Document',
    },
  ];

  // =========================================================
  // 7. COMPANY ISSUED ASSETS
  // =========================================================
  static final List<Map<String, dynamic>> companyAssets = [
    {
      'title': 'MacBook Pro 16" (M3 Max, 36GB RAM)',
      'assetId': 'Asset ID: AST-8841',
      'assignedDate': 'Assigned on: Jan 15, 2024',
      'type': 'Laptop',
      'status': 'Active',
    },
    {
      'title': 'Dell UltraSharp 27" 4K Monitor',
      'assetId': 'Asset ID: AST-9210',
      'assignedDate': 'Assigned on: Feb 10, 2024',
      'type': 'Monitor',
      'status': 'Active',
    },
    {
      'title': 'Corporate SIM & Samsung Galaxy Work Phone',
      'assetId': 'Asset ID: AST-3420',
      'assignedDate': 'Assigned on: Jan 16, 2024',
      'type': 'Phone',
      'status': 'Active',
    },
    {
      'title': 'Nyxora Smart NFC Access Card',
      'assetId': 'Asset ID: AST-1048',
      'assignedDate': 'Assigned on: Jan 15, 2024',
      'type': 'Identity Card',
      'status': 'Active',
    },
  ];

  // =========================================================
  // 8. ASSIGNED PROJECTS
  // =========================================================
  static final List<Map<String, dynamic>> assignedProjects = [
    {
      'title': 'Q4 Enterprise Sales Expansion (NCR & North)',
      'role': 'Regional Sales Lead',
      'progress': 'Progress: 80%',
      'progressValue': 0.80,
      'status': 'Active',
    },
    {
      'title': 'Field Agent Visit & Geo-Tagging Optimization',
      'role': 'Field Ops Coordinator',
      'progress': 'Progress: 65%',
      'progressValue': 0.65,
      'status': 'Active',
    },
    {
      'title': 'High-Ticket Distributor Channel Outreach',
      'role': 'Strategy Lead',
      'progress': 'Progress: 92%',
      'progressValue': 0.92,
      'status': 'Final Phase',
    },
  ];

  // =========================================================
  // 8. SALES TARGETS & PERFORMANCE GOALS
  // =========================================================
  static final List<Map<String, dynamic>> _defaultTargets = [
    {
      'id': 'TGT-001',
      'title': 'Monthly Gross Sales Revenue',
      'description':
          'Closed contract sales revenue for software & enterprise solutions',
      'category': 'Revenue',
      'period': 'This Month',
      'metricType': 'currency',
      'targetValue': 1500000.0,
      'currentValue': 1180000.0,
      'unit': '₹',
      'deadline': '30-09-2026',
      'status': 'On Track',
      'priority': 'High',
      'history': [
        {
          'date': '16-09-2026',
          'amount': 150000.0,
          'note': 'Apex Logistics enterprise contract advance',
        },
        {
          'date': '12-09-2026',
          'amount': 320000.0,
          'note': 'Global Freight ERP licenses closed',
        },
        {
          'date': '05-09-2026',
          'amount': 710000.0,
          'note': 'Quarterly recurring contract renewals',
        },
      ],
    },
    {
      'id': 'TGT-002',
      'title': 'Enterprise Deal Closures',
      'description':
          'Convert qualified pipeline accounts into signed customer agreements',
      'category': 'Deals',
      'period': 'This Month',
      'metricType': 'count',
      'targetValue': 12.0,
      'currentValue': 9.0,
      'unit': 'Deals',
      'deadline': '30-09-2026',
      'status': 'On Track',
      'priority': 'High',
      'history': [
        {
          'date': '16-09-2026',
          'amount': 1.0,
          'note': 'Apex Logistics deal closed',
        },
        {
          'date': '14-09-2026',
          'amount': 2.0,
          'note': '2 medium tier logistics deals signed',
        },
        {
          'date': '08-09-2026',
          'amount': 3.0,
          'note': 'Initial batch of September conversions',
        },
      ],
    },
    {
      'id': 'TGT-003',
      'title': 'Field Demonstrations & On-Site Visits',
      'description': 'Geocoded on-site client demonstrations and in-person requirement reviews',
      'category': 'Field Visits',
      'period': 'This Month',
      'metricType': 'count',
      'targetValue': 35.0,
      'currentValue': 28.0,
      'unit': 'Visits',
      'deadline': '30-09-2026',
      'status': 'Ahead',
      'priority': 'Medium',
      'history': [
        {
          'date': '17-09-2026',
          'amount': 2.0,
          'note': 'Sector 62 & 63 on-site visits',
        },
        {
          'date': '16-09-2026',
          'amount': 4.0,
          'note': 'Apex Logistics + 3 industrial visits',
        },
      ],
    },
    {
      'id': 'TGT-004',
      'title': 'Payment Advances & Collections',
      'description':
          'Advance token collections and overdue client invoice settlements',
      'category': 'Collections',
      'period': 'This Month',
      'metricType': 'currency',
      'targetValue': 800000.0,
      'currentValue': 680000.0,
      'unit': '₹',
      'deadline': '30-09-2026',
      'status': 'Ahead',
      'priority': 'High',
      'history': [
        {
          'date': '16-09-2026',
          'amount': 45000.0,
          'note': 'Cheque advance from Apex Logistics',
        },
        {
          'date': '10-09-2026',
          'amount': 250000.0,
          'note': 'Bank NEFT collection on invoice #NX-884',
        },
      ],
    },
    {
      'id': 'TGT-005',
      'title': 'New Lead Prospecting & Discovery Calls',
      'description':
          'Engage new inbound and outbound decision-makers in target vertical',
      'category': 'Leads',
      'period': 'This Quarter',
      'metricType': 'count',
      'targetValue': 100.0,
      'currentValue': 84.0,
      'unit': 'Leads',
      'deadline': '31-10-2026',
      'status': 'On Track',
      'priority': 'Medium',
      'history': [
        {
          'date': '17-09-2026',
          'amount': 5.0,
          'note': 'Follow-up calls to warehouse operators',
        },
      ],
    },
    {
      'id': 'TGT-006',
      'title': 'Q3 Regional Sales Turnover (North Zone)',
      'description':
          'Quarterly cumulative closed deal volume across Delhi-NCR & North',
      'category': 'Revenue',
      'period': 'This Quarter',
      'metricType': 'currency',
      'targetValue': 4500000.0,
      'currentValue': 3240000.0,
      'unit': '₹',
      'deadline': '31-10-2026',
      'status': 'Needs Push',
      'priority': 'High',
      'history': [
        {
          'date': '15-09-2026',
          'amount': 400000.0,
          'note': 'Mid-month enterprise closures',
        },
      ],
    },
  ];

  static final ValueNotifier<List<Map<String, dynamic>>> targetsNotifier =
      ValueNotifier<List<Map<String, dynamic>>>(
        List<Map<String, dynamic>>.from(_defaultTargets),
      );

  static Future<void> _loadTargetsFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_targetsCacheKey);
      if (cached != null && cached.isNotEmpty) {
        final decoded = (jsonDecode(cached) as List)
            .cast<Map<String, dynamic>>();
        targetsNotifier.value = decoded;
      }
    } catch (e) {
      debugPrint('EmployeeDataService load targets error: $e');
    }
  }

  static Future<void> _saveTargetsToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _targetsCacheKey,
        jsonEncode(targetsNotifier.value),
      );
    } catch (e) {
      debugPrint('EmployeeDataService save targets error: $e');
    }
  }

  static void addTarget(Map<String, dynamic> newTarget) {
    final updated = [newTarget, ...targetsNotifier.value];
    targetsNotifier.value = updated;
    _saveTargetsToCache();
  }

  static void updateTarget(String id, Map<String, dynamic> changes) {
    final updated = targetsNotifier.value.map((item) {
      if (item['id'] == id) {
        return {...item, ...changes};
      }
      return item;
    }).toList();
    targetsNotifier.value = updated;
    _saveTargetsToCache();
  }

  static void logTargetProgress(String id, double addition, String note) {
    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';
    final updated = targetsNotifier.value.map((item) {
      if (item['id'] == id) {
        final currentVal =
            ((item['currentValue'] as num?)?.toDouble() ?? 0.0) + addition;
        final targetVal = ((item['targetValue'] as num?)?.toDouble() ?? 1.0);
        final historyList = List<Map<String, dynamic>>.from(
          item['history'] ?? [],
        );
        historyList.insert(0, {
          'date': dateStr,
          'amount': addition,
          'note': note.trim().isEmpty ? 'Progress logged' : note.trim(),
        });

        String newStatus = item['status'] ?? 'On Track';
        if (currentVal >= targetVal) {
          newStatus = 'Achieved';
        } else if ((currentVal / targetVal) >= 0.8) {
          newStatus = 'Ahead';
        } else if ((currentVal / targetVal) < 0.5) {
          newStatus = 'Needs Push';
        } else {
          newStatus = 'On Track';
        }

        return {
          ...item,
          'currentValue': currentVal,
          'status': newStatus,
          'history': historyList,
        };
      }
      return item;
    }).toList();
    targetsNotifier.value = updated;
    _saveTargetsToCache();
  }

  static void deleteTarget(String id) {
    final updated = targetsNotifier.value
        .where((item) => item['id'] != id)
        .toList();
    targetsNotifier.value = updated;
    _saveTargetsToCache();
  }

  // =========================================================
  // 9. TASKS & ASSIGNMENTS
  // =========================================================
  static final List<Map<String, dynamic>> defaultTasks = [
    {
      'id': 'TSK-101',
      'title': 'Complete on-site demo with Apex Logistics CTO',
      'category': 'Sales Demonstration',
      'priority': 'HIGH',
      'status': 'PENDING',
      'dueDate': 'Today, 03:00 PM',
    },
    {
      'id': 'TSK-102',
      'title': 'Submit weekly pipeline collection summary',
      'category': 'Reporting',
      'priority': 'MEDIUM',
      'status': 'PENDING',
      'dueDate': 'Tomorrow, 11:00 AM',
    },
    {
      'id': 'TSK-103',
      'title': 'Review revised discount structure with VP Sales',
      'category': 'Internal Review',
      'priority': 'LOW',
      'status': 'COMPLETED',
      'dueDate': 'Sep 16, 2026',
    },
    {
      'id': 'TSK-104',
      'title': 'Send updated GST commercial proposal to Nova Infra',
      'category': 'Quotation',
      'priority': 'HIGH',
      'status': 'COMPLETED',
      'dueDate': 'Sep 15, 2026',
    },
  ];

  static final ValueNotifier<List<Map<String, dynamic>>> tasksNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  static Future<bool> createTask(Map<String, dynamic> task) async {
    try {
      final response = await _api.createEmployeeTask({
        'title': task['title'],
        if (task['description'] != null) 'description': task['description'],
        if (task['priority'] != null) 'priority': task['priority'],
        if (task['status'] != null) 'status': task['status'],
        if (task['dueDate'] != null) 'dueDate': task['dueDate'],
      });
      if (!_succeeded(response))
        throw Exception(response['message'] ?? 'Request failed');
      final created = _record(response, keys: const ['item', 'record', 'task']);
      tasksNotifier.value = [
        _normalizeTask({...task, ...created}),
        ...tasksNotifier.value,
      ];
      await _saveTasksToCache();
      apiErrorNotifier.value = null;
      return true;
    } catch (error) {
      apiErrorNotifier.value = 'Task creation failed: $error';
      return false;
    }
  }

  static Map<String, dynamic> _normalizeTask(Map<String, dynamic> item) => {
    ...item,
    'id': item['id'] ?? item['taskId'] ?? '',
    'title': item['title'] ?? item['name'] ?? '',
    'status': _displayStatus(item['status'] ?? 'TODO')
        .toUpperCase()
        .replaceAll(' ', '_'),
    'priority': _displayStatus(item['priority'] ?? 'MEDIUM').toUpperCase(),
  };

  static Future<bool> updateTaskStatus(String taskId, String status) async {
    final id = int.tryParse(taskId);
    if (id == null) {
      apiErrorNotifier.value = 'Cannot update this task: the server did not provide a numeric task ID.';
      return false;
    }
    try {
      final response = await _api.patchEmployeeTask({
        'taskId': id,
        'status': status,
      });
      if (!_succeeded(response))
        throw Exception(response['message'] ?? 'Request failed');
      final updatedTask = _record(
        response,
        keys: const ['item', 'record', 'task'],
      );
      tasksNotifier.value = tasksNotifier.value
          .map(
            (task) => task['id'].toString() == taskId
                ? _normalizeTask({
                    ...task,
                    ...updatedTask,
                    'status': updatedTask['status'] ?? status,
                  })
                : task,
          )
          .toList();
      await _saveTasksToCache();
      apiErrorNotifier.value = null;
      return true;
    } catch (error) {
      apiErrorNotifier.value = 'Task update failed: $error';
      return false;
    }
  }

  static Future<void> _saveTasksToCache() =>
      _saveList(_tasksCacheKey, tasksNotifier.value);

  static final ValueNotifier<List<Map<String, dynamic>>> assetsNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);
  static final ValueNotifier<List<Map<String, dynamic>>> projectsNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);
  static final ValueNotifier<List<Map<String, dynamic>>> payrollNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);
  static final ValueNotifier<List<Map<String, dynamic>>> announcementsNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);
  static final ValueNotifier<Map<String, dynamic>> compensationNotifier =
      ValueNotifier<Map<String, dynamic>>({});

  static Future<void> _loadAssetsFromCache() async =>
      _loadList(_assetsCacheKey, assetsNotifier);
  static Future<void> _loadProjectsFromCache() async =>
      _loadList(_projectsCacheKey, projectsNotifier);
  static Future<void> _loadPayrollFromCache() async =>
      _loadList(_payrollCacheKey, payrollNotifier);
  static Future<void> _loadAnnouncementsFromCache() async =>
      _loadList(_announcementsCacheKey, announcementsNotifier);
  static Future<void> _loadCompensationFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(
        _userScopedCacheKey(prefs, _compensationCacheKey),
      );
      if (cached == null || cached.isEmpty) return;
      final decoded = jsonDecode(cached);
      if (decoded is List && decoded.isNotEmpty) {
        compensationNotifier.value = _map(decoded.first);
      }
    } catch (error) {
      debugPrint('Employee portal compensation cache load error: $error');
    }
  }

  static Future<void> _loadTasksFromCache() async =>
      _loadList(_tasksCacheKey, tasksNotifier);

  static Future<void> _loadList(
    String key,
    ValueNotifier<List<Map<String, dynamic>>> notifier,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_userScopedCacheKey(prefs, key));
      if (cached != null && cached.isNotEmpty) {
        notifier.value = (jsonDecode(cached) as List).map(_map).toList();
      }
    } catch (error) {
      debugPrint('Employee portal cache load error ($key): $error');
    }
  }

  static Future<void> _saveList(
    String key,
    List<Map<String, dynamic>> items,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userScopedCacheKey(prefs, key), jsonEncode(items));
    } catch (error) {
      debugPrint('Employee portal cache save error ($key): $error');
    }
  }

  static Future<bool> updateAssetAction({
    required String assetId,
    required String action,
    String? notes,
  }) async {
    final id = int.tryParse(assetId);
    if (id == null) {
      apiErrorNotifier.value = 'Cannot update this asset: the server did not provide a numeric asset ID.';
      return false;
    }
    try {
      final response = await _api.patchEmployeeAsset({
        'assetId': id,
        'action': action,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      });
      if (!_succeeded(response))
        throw Exception(response['message'] ?? 'Request failed');
      assetsNotifier.value = assetsNotifier.value
          .map(
            (asset) => asset['id'].toString() == assetId
                ? _normalizeAsset({
                    ...asset,
                    ..._record(
                      response,
                      keys: const ['item', 'record', 'asset'],
                    ),
                    'status':
                        _record(
                          response,
                          keys: const ['item', 'record', 'asset'],
                        )['status'] ??
                        (action == 'return'
                            ? 'Returned'
                            : 'Maintenance Requested'),
                  })
                : asset,
          )
          .toList();
      await _saveList(_assetsCacheKey, assetsNotifier.value);
      apiErrorNotifier.value = null;
      return true;
    } catch (error) {
      apiErrorNotifier.value = 'Asset action failed: $error';
      return false;
    }
  }

  static Future<bool> createProject(Map<String, dynamic> project) async {
    try {
      final response = await _api.createEmployeeProject({
        'name': project['title'],
        if (project['description'] != null)
          'description': project['description'],
      });
      if (!_succeeded(response))
        throw Exception(response['message'] ?? 'Request failed');
      projectsNotifier.value = [
        {
          ...project,
          ..._record(response, keys: const ['item', 'record', 'project']),
        },
        ...projectsNotifier.value,
      ];
      await _saveList(_projectsCacheKey, projectsNotifier.value);
      apiErrorNotifier.value = null;
      return true;
    } catch (error) {
      apiErrorNotifier.value = 'Project could not be created: $error';
      return false;
    }
  }

  static Future<bool> updateProject(
    String id,
    Map<String, dynamic> changes,
  ) async {
    if (id.trim().isEmpty) {
      apiErrorNotifier.value =
          'Cannot update this project: the server did not provide an ID.';
      return false;
    }
    try {
      final response = await _api.patchEmployeeProject({
        'id': id,
        if (changes['title'] != null) 'name': changes['title'],
        if (changes['description'] != null)
          'description': changes['description'],
        if (changes['status'] != null) 'status': changes['status'],
        if (changes['progressValue'] != null)
          'progress': changes['progressValue'],
      });
      if (!_succeeded(response))
        throw Exception(response['message'] ?? 'Request failed');
      final returned = _record(
        response,
        keys: const ['item', 'record', 'project'],
      );
      projectsNotifier.value = projectsNotifier.value
          .map(
            (project) => project['id'].toString() == id
                ? {...project, ...changes, ...returned}
                : project,
          )
          .toList();
      await _saveList(_projectsCacheKey, projectsNotifier.value);
      apiErrorNotifier.value = null;
      return true;
    } catch (error) {
      apiErrorNotifier.value = 'Project could not be updated: $error';
      return false;
    }
  }

  static Future<bool> deleteProject(String id) async {
    try {
      final response = await _api.deleteEmployeeProject(id);
      if (!_succeeded(response))
        throw Exception(response['message'] ?? 'Request failed');
      projectsNotifier.value = projectsNotifier.value
          .where((project) => project['id'].toString() != id)
          .toList();
      await _saveList(_projectsCacheKey, projectsNotifier.value);
      apiErrorNotifier.value = null;
      return true;
    } catch (error) {
      apiErrorNotifier.value = 'Project could not be deleted: $error';
      return false;
    }
  }

  // =========================================================
  // 10. NEWS & ANNOUNCEMENTS
  // =========================================================
  // =========================================================
  // 11. HELP DESK & SUPPORT TICKETS
  // =========================================================
  static final ValueNotifier<List<Map<String, String>>> ticketsNotifier =
      ValueNotifier<List<Map<String, String>>>([]);

  static Future<void> _loadTicketsFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(
        _userScopedCacheKey(prefs, _ticketsCacheKey),
      );
      if (cached != null && cached.isNotEmpty) {
        final decoded = (jsonDecode(cached) as List)
            .map((item) => Map<String, String>.from(item as Map))
            .toList();
        ticketsNotifier.value = decoded;
      }
    } catch (e) {
      debugPrint('EmployeeDataService load tickets error: $e');
    }
  }

  static Future<bool> raiseSupportTicket(Map<String, String> ticket) async {
    try {
      final response = await _api.createEmployeeHelpDesk({
        'category': ticket['category'],
        'subject': ticket['subject'],
        'description': ticket['description'],
        'priority': ticket['priority'] ?? 'MEDIUM',
      });
      if (!_succeeded(response))
        throw Exception(response['message'] ?? 'Request failed');
      final created = _record(
        response,
        keys: const ['item', 'record', 'ticket'],
      );
      ticketsNotifier.value = [
        {
          'id': (created['id'] ?? created['ticketId'] ?? '').toString(),
          'category': (created['category'] ?? ticket['category'] ?? '')
              .toString(),
          'subject': (created['subject'] ?? ticket['subject'] ?? '').toString(),
          'description': (created['description'] ?? ticket['description'] ?? '')
              .toString(),
          'status': _displayStatus(created['status'] ?? 'Open'),
          'date': (created['date'] ?? created['createdAt'] ?? '').toString(),
        },
        ...ticketsNotifier.value,
      ];
      await _saveTicketsToCache();
      apiErrorNotifier.value = null;
      return true;
    } catch (error) {
      apiErrorNotifier.value = 'Support ticket could not be submitted: $error';
      return false;
    }
  }

  static Future<bool> updateHelpDeskStatus(
    String ticketId,
    String status,
  ) async {
    if (ticketId.trim().isEmpty) {
      apiErrorNotifier.value =
          'Cannot update this ticket: the server did not provide an ID.';
      return false;
    }
    try {
      final response = await _api.patchEmployeeHelpDesk({
        'id': ticketId,
        'status': status.toUpperCase().replaceAll(' ', '_'),
      });
      if (!_succeeded(response))
        throw Exception(response['message'] ?? 'Request failed');
      ticketsNotifier.value = ticketsNotifier.value
          .map(
            (ticket) => ticket['id'] == ticketId
                ? {...ticket, 'status': status}
                : ticket,
          )
          .toList();
      await _saveTicketsToCache();
      apiErrorNotifier.value = null;
      return true;
    } catch (error) {
      apiErrorNotifier.value = 'Support ticket could not be updated: $error';
      return false;
    }
  }

  static Future<void> _saveTicketsToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _userScopedCacheKey(prefs, _ticketsCacheKey),
        jsonEncode(ticketsNotifier.value),
      );
    } catch (e) {
      debugPrint('EmployeeDataService save tickets error: $e');
    }
  }

  // =========================================================
  // 12. RESIGNATION & SEPARATION STATE (WITH LIVE API)
  // =========================================================
  static const String _resignationCacheKey = 'sales_flow_resignation_v1';

  static final Map<String, dynamic> _defaultResignation = {};

  static final ValueNotifier<Map<String, dynamic>> resignationNotifier =
      ValueNotifier<Map<String, dynamic>>(
        Map<String, dynamic>.from(_defaultResignation),
      );

  static Future<void> _loadResignationFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(
        _userScopedCacheKey(prefs, _resignationCacheKey),
      );
      if (cached != null && cached.isNotEmpty) {
        final decoded = jsonDecode(cached) as Map<String, dynamic>;
        resignationNotifier.value = {...resignationNotifier.value, ...decoded};
      }
    } catch (e) {
      debugPrint('EmployeeDataService load resignation error: $e');
    }
  }

  // --- Live API Integration for Submitting Resignation ---
  static Future<bool> submitResignation({
    required String reason,
    required String lastWorkingDay,
    required String comments,
  }) async {
    try {
      // Format date to ISO format YYYY-MM-DD expected by server API
      String formattedLwd = lastWorkingDay;
      if (lastWorkingDay.contains('-') && lastWorkingDay.length == 10) {
        final parts = lastWorkingDay.split('-');
        if (parts[0].length == 2) {
          // Convert DD-MM-YYYY to YYYY-MM-DD
          formattedLwd = '${parts[2]}-${parts[1]}-${parts[0]}';
        }
      }

      final response = await _api.createEmployeeResignation({
        'reasonCategory': reason,
        'lastWorkingDay': formattedLwd,
        'detailedReason': comments,
        'earlyReliefRequested': false,
        'agreementConfirmed': true,
      });

      if (!_succeeded(response))
        throw Exception(response['message'] ?? 'Request failed');
      final data = _record(response);
      resignationNotifier.value = {
        ...data,
        'status': data['status'] ?? 'Submitted',
        'isApplied': true,
        'reason': reason,
        'proposedLastWorkingDay': lastWorkingDay,
        'comments': comments,
      };

      _saveResignationToCache();
      apiErrorNotifier.value = null;
      return true;
    } catch (e) {
      debugPrint('Submit resignation API error: $e');
      apiErrorNotifier.value = 'Resignation could not be submitted: $e';
    }
    return false;
  }

  // --- Live API Integration for Withdrawing Resignation ---
  static Future<bool> withdrawResignation() async {
    try {
      final response = await _api.deleteEmployeeResignation();

      if (!_succeeded(response))
        throw Exception(response['message'] ?? 'Request failed');
      resignationNotifier.value = {};
      _saveResignationToCache();
      apiErrorNotifier.value = null;
      return true;
    } catch (e) {
      debugPrint('Withdraw resignation API error: $e');
      apiErrorNotifier.value = 'Resignation could not be withdrawn: $e';
    }
    return false;
  }

  static Future<void> _saveResignationToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _userScopedCacheKey(prefs, _resignationCacheKey),
        jsonEncode(resignationNotifier.value),
      );
    } catch (e) {
      debugPrint('EmployeeDataService save resignation error: $e');
    }
  }
}
