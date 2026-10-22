import 'package:dio/dio.dart';

import '../models/nyxora_models.dart';
import 'dio_client.dart';

class NyxoraMarketingApiService {
  final DioClient _client;

  NyxoraMarketingApiService({DioClient? client})
    : _client = client ?? DioClient();

  Map<String, dynamic> _responseMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is List) return {'data': value};
    return {'data': value};
  }

  Map<String, dynamic> _responseRecord(Map<String, dynamic> response) {
    final data = _responseMap(response['data'] ?? response);
    for (final key in const [
      'item',
      'record',
      'task',
      'ticket',
      'asset',
      'project',
      'plan',
      'report',
      'resignation',
    ]) {
      if (data[key] is Map) return _responseMap(data[key]);
    }
    return data;
  }

  List<Map<String, dynamic>> _responseList(Map<String, dynamic> response) {
    dynamic data = response['data'] ?? response;
    if (data is Map) {
      final map = _responseMap(data);
      for (final key in const [
        'items',
        'records',
        'tasks',
        'assets',
        'plans',
        'reports',
      ]) {
        if (map[key] is List) {
          data = map[key];
          break;
        }
      }
    }
    if (data is List) {
      return data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    if (data is Map && data.isNotEmpty && !data.containsKey('success')) {
      return [_responseMap(data)];
    }
    return [];
  }

  // ==========================================
  // 1. AUTHENTICATION APIs
  // ==========================================

  /// Login with Email, Password and Remember Me
  Future<AuthResponse> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final response = await _client.post(
      '/api/auth/login',
      data: {'email': email, 'password': password, 'rememberMe': rememberMe},
    );

    final authResponse = AuthResponse.fromJson(response.data);

    if (authResponse.success && authResponse.token != null) {
      await _client.setAuthToken(authResponse.token!, persist: rememberMe);
    }

    return authResponse;
  }

  /// Login through the Marketing Employee authentication endpoint.
  Future<AuthResponse> loginMarketingEmployee({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    final response = await _client.post(
      '/api/marketing/auth/login',
      data: {'email': email, 'password': password},
    );

    final authResponse = AuthResponse.fromJson(response.data);
    if (authResponse.success && authResponse.token != null) {
      await _client.setAuthToken(authResponse.token!, persist: rememberMe);
    }
    return authResponse;
  }

  /// Request Password Reset Link (Forgot Password)
  Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    final response = await _client.post(
      '/api/auth/forgot-password',
      data: {'email': email},
    );
    return response.data as Map<String, dynamic>;
  }

  /// Request a Marketing Employee password reset code.
  Future<Map<String, dynamic>> requestMarketingPasswordReset({
    required String email,
  }) async {
    final response = await _client.post(
      '/api/marketing/auth/forgot-password',
      data: {'email': email},
    );
    return response.data as Map<String, dynamic>;
  }

  /// Reset a Marketing Employee password using the reset code.
  Future<Map<String, dynamic>> resetMarketingPassword({
    required String email,
    String? currentPassword,
    String? resetCode,
    String? newPassword,
  }) async {
    final response = await _client.post(
      '/api/marketing/auth/reset-password',
      data: {
        'email': email,
        if (currentPassword != null) 'currentPassword': currentPassword,
        if (resetCode != null) ...{
          'resetCode': resetCode,
          'token': resetCode, // Backend agar 'token' key expect kar raha ho toh ye bhi jayega
        },
        if (newPassword != null) 'newPassword': newPassword,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  /// Reset Password with Token
  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
    String? confirmPassword,
  }) async {
    final response = await _client.post(
      '/api/auth/reset-password',
      data: {
        'token': token,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword ?? newPassword,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  /// Complete First Login Password Setup
  Future<Map<String, dynamic>> setPassword({
    required String password,
    required String confirmPassword,
  }) async {
    final response = await _client.post(
      '/api/auth/set-password',
      data: {'password': password, 'confirmPassword': confirmPassword},
    );
    return response.data as Map<String, dynamic>;
  }

  /// Verify Token Validity
  Future<Map<String, dynamic>> verifyToken(String token) async {
    final response = await _client.get(
      '/api/auth/verify-token',
      queryParameters: {'token': token},
    );
    return response.data as Map<String, dynamic>;
  }

  /// Get Marketing Permissions
  Future<Map<String, dynamic>> getPermissions() async {
    final response = await _client.get('/api/marketing/auth/permissions');
    return response.data as Map<String, dynamic>;
  }

  /// Look up a Marketing Employee login profile by email.
  Future<Map<String, dynamic>> lookupMarketingEmployee({
    required String email,
  }) async {
    final response = await _client.get(
      '/api/marketing/auth/lookup',
      queryParameters: {'email': email},
    );
    return response.data as Map<String, dynamic>;
  }

  // ==========================================
  // 2. MARKETING EMPLOYEE & PROFILE
  // ==========================================

  /// Get Logged-in Employee Profile
  Future<Map<String, dynamic>> getProfile() async {
    final response = await _client.get('/api/marketing/profile');
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getEmployeeStartOfDay() async {
    final response = await _client.get('/api/marketing/start-of-day');
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createEmployeeStartOfDay(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.post(
      '/api/marketing/start-of-day',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> patchEmployeeStartOfDay(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.patch(
      '/api/marketing/start-of-day',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getEmployeeEndOfDay() async {
    final response = await _client.get('/api/marketing/end-of-day');
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createEmployeeEndOfDay(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.post(
      '/api/marketing/end-of-day',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getEmployeeTasks() async {
    final response = await _client.get('/api/marketing/tasks');
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createEmployeeTask(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.post('/api/marketing/tasks', data: payload);
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> patchEmployeeTask(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.patch('/api/marketing/tasks', data: payload);
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getEmployeeAssets() async {
    final response = await _client.get('/api/marketing/assets');
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> patchEmployeeAsset(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.patch(
      '/api/marketing/assets',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getEmployeeProjects() async {
    final response = await _client.get('/api/marketing/projects');
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createEmployeeProject(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.post(
      '/api/marketing/projects',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> patchEmployeeProject(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.patch(
      '/api/marketing/projects',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> deleteEmployeeProject(String id) async {
    final response = await _client.delete(
      '/api/marketing/projects',
      queryParameters: {'id': id},
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getEmployeePayroll() async {
    final response = await _client.get('/api/marketing/payroll');
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getEmployeeAnnouncements() async {
    final response = await _client.get('/api/marketing/announcements');
    return _responseMap(response.data);
  }

  // ==========================================
  // EMAIL MARKETING APIS
  // ==========================================

  Future<Map<String, dynamic>> getEmailCampaigns({int? id}) async {
    final response = await _client.get(
      '/api/marketing/email-campaigns',
      queryParameters: {if (id != null) 'id': id},
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createEmailCampaign(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.post(
      '/api/marketing/email-campaigns',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> updateEmailCampaign(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.patch(
      '/api/marketing/email-campaigns',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> deleteEmailCampaign(int id) async {
    final response = await _client.delete(
      '/api/marketing/email-campaigns',
      queryParameters: {'id': id},
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> sendEmailCampaign({
    required int campaignId,
    required List<String> recipients,
  }) async {
    final response = await _client.post(
      '/api/marketing/email-campaigns/send',
      data: {'campaignId': campaignId, 'recipients': recipients},
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getEmailProviders({
    int? id,
    bool includeInactive = false,
  }) async {
    final response = await _client.get(
      '/api/marketing/email-providers',
      queryParameters: {
        if (id != null) 'id': id,
        if (includeInactive) 'includeInactive': true,
      },
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createEmailProvider(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.post(
      '/api/marketing/email-providers',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> updateEmailProvider(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.patch(
      '/api/marketing/email-providers',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> deleteEmailProvider(int id) async {
    final response = await _client.delete(
      '/api/marketing/email-providers',
      queryParameters: {'id': id},
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getEmailResources({
    required String kind,
    int? id,
    bool includeInactive = false,
  }) async {
    final response = await _client.get(
      '/api/marketing/email-resources',
      queryParameters: {
        'kind': kind,
        if (id != null) 'id': id,
        if (includeInactive) 'includeInactive': true,
      },
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createEmailResource({
    required String kind,
    required Map<String, dynamic> payload,
  }) async {
    final response = await _client.post(
      '/api/marketing/email-resources',
      queryParameters: {'kind': kind},
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> updateEmailResource({
    required String kind,
    required Map<String, dynamic> payload,
  }) async {
    final response = await _client.patch(
      '/api/marketing/email-resources',
      queryParameters: {'kind': kind},
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> deleteEmailResource({
    required String kind,
    required int id,
  }) async {
    final response = await _client.delete(
      '/api/marketing/email-resources',
      queryParameters: {'kind': kind, 'id': id},
    );
    return _responseMap(response.data);
  }

  // ==========================================
  // SMS MARKETING APIS
  // ==========================================

  Future<Map<String, dynamic>> getSmsCampaigns({int? id}) async {
    final response = await _client.get(
      '/api/marketing/sms-campaigns',
      queryParameters: id != null ? {'id': id} : null,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createSmsCampaign(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.post(
      '/api/marketing/sms-campaigns',
      data: data,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> updateSmsCampaign(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.patch(
      '/api/marketing/sms-campaigns',
      data: data,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> deleteSmsCampaign(int id) async {
    final response = await _client.delete(
      '/api/marketing/sms-campaigns',
      queryParameters: {'id': id},
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getSmsProviders({
    bool includeInactive = false,
  }) async {
    final response = await _client.get(
      '/api/marketing/sms-providers',
      queryParameters: includeInactive ? {'includeInactive': true} : null,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createSmsProvider(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.post(
      '/api/marketing/sms-providers',
      data: data,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> updateSmsProvider(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.patch(
      '/api/marketing/sms-providers',
      data: data,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> deleteSmsProvider(int id) async {
    final response = await _client.delete(
      '/api/marketing/sms-providers',
      queryParameters: {'id': id},
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getSmsResources({
    required String kind,
    int? id,
    bool includeInactive = false,
  }) async {
    final response = await _client.get(
      '/api/marketing/sms-resources',
      queryParameters: {
        'kind': kind,
        if (id != null) 'id': id,
        if (includeInactive) 'includeInactive': true,
      },
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createSmsResource({
    required String kind,
    required Map<String, dynamic> payload,
  }) async {
    final response = await _client.post(
      '/api/marketing/sms-resources',
      queryParameters: {'kind': kind},
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> updateSmsResource({
    required String kind,
    required Map<String, dynamic> payload,
  }) async {
    final response = await _client.patch(
      '/api/marketing/sms-resources',
      queryParameters: {'kind': kind},
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> deleteSmsResource({
    required String kind,
    required int id,
  }) async {
    final response = await _client.delete(
      '/api/marketing/sms-resources',
      queryParameters: {'kind': kind, 'id': id},
    );
    return _responseMap(response.data);
  }

  // ==========================================
  // WHATSAPP MARKETING APIS
  // ==========================================

  Future<Map<String, dynamic>> getWhatsappCampaigns({int? id}) async {
    final response = await _client.get(
      '/api/marketing/whatsapp-campaigns',
      queryParameters: id != null ? {'id': id} : null,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createWhatsappCampaign(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.post(
      '/api/marketing/whatsapp-campaigns',
      data: data,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> updateWhatsappCampaign(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.patch(
      '/api/marketing/whatsapp-campaigns',
      data: data,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> deleteWhatsappCampaign(int id) async {
    final response = await _client.delete(
      '/api/marketing/whatsapp-campaigns',
      queryParameters: {'id': id},
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> sendWhatsappCampaign(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.post(
      '/api/marketing/whatsapp-campaigns/send',
      data: data,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getWhatsappProviders({
    bool includeInactive = false,
  }) async {
    final response = await _client.get(
      '/api/marketing/whatsapp-providers',
      queryParameters: includeInactive ? {'includeInactive': true} : null,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createWhatsappProvider(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.post(
      '/api/marketing/whatsapp-providers',
      data: data,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> updateWhatsappProvider(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.patch(
      '/api/marketing/whatsapp-providers',
      data: data,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> deleteWhatsappProvider(int id) async {
    final response = await _client.delete(
      '/api/marketing/whatsapp-providers',
      queryParameters: {'id': id},
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getWhatsappTemplates({
    bool includeInactive = false,
  }) async {
    final response = await _client.get(
      '/api/marketing/whatsapp-templates',
      queryParameters: includeInactive ? {'includeInactive': true} : null,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createWhatsappTemplate(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.post(
      '/api/marketing/whatsapp-templates',
      data: data,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> updateWhatsappTemplate(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.patch(
      '/api/marketing/whatsapp-templates',
      data: data,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> deleteWhatsappTemplate(int id) async {
    final response = await _client.delete(
      '/api/marketing/whatsapp-templates',
      queryParameters: {'id': id},
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getAnnouncements({
    String? status,
    String? type,
    String? search,
    bool? pinned,
    int? limit,
  }) async {
    final response = await _client.get(
      '/api/announcements',
      queryParameters: {
        if (status != null) 'status': status,
        if (type != null) 'type': type,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (pinned != null) 'pinned': pinned,
        if (limit != null) 'limit': limit,
      },
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getAnnouncement(String id) async {
    final response = await _client.get(
      '/api/announcements/${Uri.encodeComponent(id)}',
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createAnnouncement(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.post('/api/announcements', data: payload);
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> updateAnnouncement(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.patch(
      '/api/announcements/${Uri.encodeComponent(id)}',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> deleteAnnouncement(String id) async {
    final response = await _client.delete(
      '/api/announcements',
      queryParameters: {'id': id},
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getEmployeeHelpDesk() async {
    final response = await _client.get('/api/marketing/help-desk');
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createEmployeeHelpDesk(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.post(
      '/api/marketing/help-desk',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> patchEmployeeHelpDesk(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.patch(
      '/api/marketing/help-desk',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> getEmployeeResignation() async {
    final response = await _client.get('/api/marketing/resignation');
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> createEmployeeResignation(
    Map<String, dynamic> payload,
  ) async {
    final response = await _client.post(
      '/api/marketing/resignation',
      data: payload,
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> deleteEmployeeResignation() async {
    final response = await _client.delete('/api/marketing/resignation');
    return _responseMap(response.data);
  }

  /// Get Dashboard Summary Data
  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _client.get('/api/marketing/dashboard');
    return response.data as Map<String, dynamic>;
  }

  /// Get Marketing Analytics
  Future<Map<String, dynamic>> getAnalytics() async {
    final response = await _client.get('/api/marketing/analytics');
    return response.data as Map<String, dynamic>;
  }

  /// List Marketing Employees & Team Users
  Future<List<User>> getUsers() async {
    final response = await _client.get('/api/marketing/users');
    final rawData = response.data;
    if (rawData is Map && rawData.containsKey('data')) {
      final list = rawData['data'] as List?;
      return list?.map((e) => User.fromJson(e)).toList() ?? [];
    } else if (rawData is List) {
      return rawData.map((e) => User.fromJson(e)).toList();
    }
    return [];
  }

  /// Get Notifications
  Future<Map<String, dynamic>> getNotifications({
    bool unreadOnly = false,
  }) async {
    final response = await _client.get(
      '/api/marketing/notifications',
      queryParameters: {'unreadOnly': unreadOnly},
    );
    return response.data as Map<String, dynamic>;
  }

  /// Mark Notification Read
  Future<Map<String, dynamic>> markNotificationRead({
    String? notificationId,
    bool all = false,
  }) async {
    final response = await _client.patch(
      '/api/marketing/notifications',
      data: {
        if (notificationId != null) 'notificationId': notificationId,
        'all': all,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  /// Get Resignation & Exit Status
  Future<Map<String, dynamic>> getResignation() => getEmployeeResignation();

  /// Submit Formal Resignation
  Future<Map<String, dynamic>> submitResignation({
    required String lastWorkingDay,
    required String detailedReason,
    String? reasonCategory,
    bool earlyReliefRequested = false,
    bool agreementConfirmed = true,
  }) async {
    return createEmployeeResignation({
      'lastWorkingDay': lastWorkingDay,
      'detailedReason': detailedReason,
      if (reasonCategory != null) 'reasonCategory': reasonCategory,
      'earlyReliefRequested': earlyReliefRequested,
      'agreementConfirmed': agreementConfirmed,
    });
  }

  /// Withdraw Resignation
  Future<Map<String, dynamic>> withdrawResignation() async {
    return deleteEmployeeResignation();
  }

  /// Start of Day: Get Record
  Future<Map<String, dynamic>> getStartOfDay() async {
    return getEmployeeStartOfDay();
  }

  /// Start of Day: Submit Plan
  Future<Map<String, dynamic>> submitStartOfDay(StartOfDayTask task) async {
    return createEmployeeStartOfDay(task.toJson());
  }

  /// Start of Day: Update Status
  Future<Map<String, dynamic>> updateStartOfDayStatus(
    int id,
    String status,
  ) async {
    return patchEmployeeStartOfDay({'id': id, 'status': status});
  }

  /// End of Day: Get Report
  Future<Map<String, dynamic>> getEndOfDay() async {
    return getEmployeeEndOfDay();
  }

  /// End of Day: Submit Report
  Future<Map<String, dynamic>> submitEndOfDay(EndOfDayReport report) async {
    return createEmployeeEndOfDay(report.toJson());
  }

  // --- ATTENDANCE APIS (OpenAPI 3.0.3 Spec) ---

  /// GET /api/marketing/attendance/biometric
  /// Returns today's attendance record (data), history (records), and employee profile info
  Future<Map<String, dynamic>> getBiometricAttendance() async {
    final response = await _client.get('/api/marketing/attendance/biometric');
    return response.data as Map<String, dynamic>;
  }

  /// Biometric Attendance Face Scan Upload (POST /api/marketing/attendance/biometric)
  Future<Map<String, dynamic>> submitBiometricAttendance({
    required String deviceId,
    required String action,
    required String filePath,
    required double latitude,
    required double longitude,
    required bool faceMatch,
    required double faceSimilarity,
    String? timestamp,
  }) async {
    final normalizedAction = (action == 'punchin' || action == 'checkin')
        ? 'checkin'
        : 'checkout';

    final formData = FormData.fromMap({
      'deviceId': deviceId,
      'action': normalizedAction,
      'latitude': latitude,
      'longitude': longitude,
      'faceMatch': faceMatch,
      'faceSimilarity': faceSimilarity,
      'timestamp': timestamp ?? DateTime.now().toUtc().toIso8601String(),
      'imageFile': await MultipartFile.fromFile(filePath),
    });

    final response = await _client.uploadMultipart(
      '/api/marketing/attendance/biometric',
      formData: formData,
    );
    return response.data as Map<String, dynamic>;
  }

  /// GET /api/marketing/attendance
  /// List marketing attendance records
  Future<Map<String, dynamic>> getAttendanceList() async {
    final response = await _client.get('/api/marketing/attendance');
    return response.data as Map<String, dynamic>;
  }

  /// POST /api/marketing/attendance
  /// Standard marketing attendance check-in / check-out
  Future<Map<String, dynamic>> markStandardAttendance({
    required String action,
    double? latitude,
    double? longitude,
    int? attendanceId,
    String? remarks,
    String? filePath,
    double? faceSimilarity,
  }) async {
    final normalizedAction = (action == 'punchin' || action == 'checkin')
        ? 'checkin'
        : 'checkout';

    final formData = FormData.fromMap({
      'action': normalizedAction,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (attendanceId != null) 'attendanceId': attendanceId,
      if (remarks != null) 'remarks': remarks,
      if (faceSimilarity != null) 'faceSimilarity': faceSimilarity,
      if (filePath != null && filePath.isNotEmpty)
        'biometricImage': await MultipartFile.fromFile(filePath),
    });

    final response = await _client.uploadMultipart(
      '/api/marketing/attendance',
      formData: formData,
    );
    return response.data as Map<String, dynamic>;
  }

  /// GET /api/marketing/attendance/geoip
  /// Resolve approximate attendance location from request IP
  Future<Map<String, dynamic>> getAttendanceGeoIp() async {
    final response = await _client.get('/api/marketing/attendance/geoip');
    return response.data as Map<String, dynamic>;
  }

  // ==========================================
  // 3. MARKETING CAMPAIGNS & TYPES
  // ==========================================

  /// List Campaigns
  Future<List<MarketingCampaign>> getCampaigns() async {
    final response = await _client.get('/api/marketing/campaigns');
    final rawData = response.data;
    if (rawData is Map && rawData.containsKey('data')) {
      final list = rawData['data'] as List?;
      return list?.map((e) => MarketingCampaign.fromJson(e)).toList() ?? [];
    }
    return [];
  }

  /// Create Campaign
  Future<MarketingCampaign> createCampaign(MarketingCampaign campaign) async {
    final response = await _client.post(
      '/api/marketing/campaigns',
      data: campaign.toJson(),
    );
    final rawData = response.data;
    if (rawData is Map && rawData.containsKey('data')) {
      return MarketingCampaign.fromJson(rawData['data']);
    }
    return MarketingCampaign.fromJson(rawData);
  }

  /// Update Campaign
  Future<MarketingCampaign> updateCampaign(MarketingCampaign campaign) async {
    final response = await _client.patch(
      '/api/marketing/campaigns',
      data: campaign.toJson(),
    );
    final rawData = response.data;
    if (rawData is Map && rawData.containsKey('data')) {
      return MarketingCampaign.fromJson(rawData['data']);
    }
    return MarketingCampaign.fromJson(rawData);
  }

  /// Delete Campaign
  Future<bool> deleteCampaign(int id) async {
    final response = await _client.delete(
      '/api/marketing/campaigns',
      queryParameters: {'id': id},
    );
    return response.statusCode == 200;
  }

  /// List Campaign Types
  Future<List<MarketingCampaignType>> getCampaignTypes({
    bool includeInactive = false,
  }) async {
    final response = await _client.get(
      '/api/marketing/campaign-types',
      queryParameters: {'includeInactive': includeInactive},
    );
    final rawData = response.data;
    if (rawData is Map && rawData.containsKey('data')) {
      final list = rawData['data'] as List?;
      return list?.map((e) => MarketingCampaignType.fromJson(e)).toList() ?? [];
    }
    return [];
  }

  // ==========================================
  // 4. CAPTURED LEADS & FORM BUILDER
  // ==========================================

  /// List or View Captured Leads
  Future<List<MarketingCapturedLead>> getCapturedLeads({
    int? id,
    int? employeeId,
    String? startDate,
    String? endDate,
  }) async {
    final response = await _client.get(
      '/api/marketing/lead-capture/leads',
      queryParameters: {
        if (id != null) 'id': id,
        if (employeeId != null) 'employeeId': employeeId,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      },
    );
    final rawData = response.data;
    if (rawData is Map && rawData.containsKey('data')) {
      final dataField = rawData['data'];
      if (dataField is List) {
        return dataField.map((e) => MarketingCapturedLead.fromJson(e)).toList();
      } else if (dataField is Map<String, dynamic>) {
        return [MarketingCapturedLead.fromJson(dataField)];
      }
    }
    return [];
  }

  /// Create Manual Captured Lead
  Future<MarketingCapturedLead> createCapturedLead(
    MarketingCapturedLead lead,
  ) async {
    final response = await _client.post(
      '/api/marketing/lead-capture/leads',
      data: lead.toJson(),
    );
    final rawData = response.data;
    return MarketingCapturedLead.fromJson(rawData['data'] ?? rawData);
  }

  /// Edit Captured Lead
  Future<MarketingCapturedLead> updateCapturedLead(
    MarketingCapturedLead lead,
  ) async {
    final response = await _client.patch(
      '/api/marketing/lead-capture/leads',
      data: lead.toJson(),
    );
    final rawData = response.data;
    return MarketingCapturedLead.fromJson(rawData['data'] ?? rawData);
  }

  /// Delete Captured Lead
  Future<bool> deleteCapturedLead(int id) async {
    final response = await _client.delete(
      '/api/marketing/lead-capture/leads',
      queryParameters: {'id': id},
    );
    return response.statusCode == 200;
  }

  /// Upload Leads CSV/Excel File
  Future<Map<String, dynamic>> uploadLeadsFile({
    required String filePath,
    int? captureFormId,
    int? leaderId,
    bool skipDuplicates = true,
  }) async {
    final formData = FormData.fromMap({
      if (captureFormId != null) 'captureFormId': captureFormId,
      if (leaderId != null) 'leaderId': leaderId,
      'skipDuplicates': skipDuplicates,
      'file': await MultipartFile.fromFile(filePath),
    });

    final response = await _client.uploadMultipart(
      '/api/marketing/lead-capture/upload',
      formData: formData,
    );
    return response.data as Map<String, dynamic>;
  }

  /// List Lead Capture Forms
  Future<List<MarketingLeadCaptureForm>> getLeadForms() async {
    final response = await _client.get('/api/marketing/lead-capture/forms');
    final rawData = response.data;
    if (rawData is Map && rawData.containsKey('data')) {
      final list = rawData['data'] as List?;
      return list?.map((e) => MarketingLeadCaptureForm.fromJson(e)).toList() ??
          [];
    }
    return [];
  }

  /// Create Lead Capture Form
  Future<MarketingLeadCaptureForm> createLeadForm(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.post(
      '/api/marketing/lead-capture/forms',
      data: data,
    );
    final rawData = response.data;
    return MarketingLeadCaptureForm.fromJson(rawData['data'] ?? rawData);
  }

  /// Edit Lead Capture Form
  Future<MarketingLeadCaptureForm> updateLeadForm(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.patch(
      '/api/marketing/lead-capture/forms',
      data: data,
    );
    final rawData = response.data;
    return MarketingLeadCaptureForm.fromJson(rawData['data'] ?? rawData);
  }

  /// Delete Lead Capture Form
  Future<bool> deleteLeadForm(int id) async {
    final response = await _client.delete(
      '/api/marketing/lead-capture/forms',
      queryParameters: {'id': id},
    );
    return response.statusCode == 200;
  }

  // ==========================================
  // LANDING PAGES APIS
  // ==========================================

  /// List or View Landing Pages
  Future<List<MarketingLandingPage>> getLandingPages({
    int? id,
    String? status,
    String? search,
  }) async {
    final response = await _client.get(
      '/api/marketing/landing-pages',
      queryParameters: {
        if (id != null) 'id': id,
        if (status != null && status != 'ALL') 'status': status,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
    final rawData = response.data;
    if (rawData is Map && rawData.containsKey('data')) {
      final dataField = rawData['data'];
      if (dataField is List) {
        return dataField.map((e) => MarketingLandingPage.fromJson(e)).toList();
      } else if (dataField is Map<String, dynamic>) {
        return [MarketingLandingPage.fromJson(dataField)];
      }
    }
    return [];
  }

  /// Create Landing Page
  Future<MarketingLandingPage> createLandingPage(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.post(
      '/api/marketing/landing-pages',
      data: data,
    );
    final rawData = response.data;
    return MarketingLandingPage.fromJson(rawData['data'] ?? rawData);
  }

  /// Update Landing Page
  Future<MarketingLandingPage> updateLandingPage(
    Map<String, dynamic> data,
  ) async {
    final response = await _client.patch(
      '/api/marketing/landing-pages',
      data: data,
    );
    final rawData = response.data;
    return MarketingLandingPage.fromJson(rawData['data'] ?? rawData);
  }

  /// Delete Landing Page
  Future<bool> deleteLandingPage(int id) async {
    final response = await _client.delete(
      '/api/marketing/landing-pages',
      queryParameters: {'id': id},
    );
    return response.statusCode == 200;
  }

  // ==========================================
  // 5. CONTENT CREATION & SOCIAL STUDIO
  // ==========================================

  /// Get Content List or Single Record
  Future<List<MarketingStudioContent>> getContentList({
    String? type,
    String? id,
  }) async {
    final response = await _client.get(
      '/api/marketing/content-creation',
      queryParameters: {
        if (type != null) 'type': type,
        if (id != null) 'id': id,
      },
    );
    final rawData = response.data;
    if (rawData is Map && rawData.containsKey('data')) {
      final dataField = rawData['data'];
      if (dataField is Map<String, dynamic>) {
        // Grouped response or single item
        List<MarketingStudioContent> items = [];
        if (dataField.containsKey('captures') &&
            dataField['captures'] is List) {
          items.addAll(
            (dataField['captures'] as List).map(
              (e) => MarketingStudioContent.fromJson(e),
            ),
          );
        }
        if (dataField.containsKey('reels') && dataField['reels'] is List) {
          items.addAll(
            (dataField['reels'] as List).map(
              (e) => MarketingStudioContent.fromJson(e),
            ),
          );
        }
        if (dataField.containsKey('videos') && dataField['videos'] is List) {
          items.addAll(
            (dataField['videos'] as List).map(
              (e) => MarketingStudioContent.fromJson(e),
            ),
          );
        }
        if (items.isNotEmpty) return items;
        return [MarketingStudioContent.fromJson(dataField)];
      } else if (dataField is List) {
        return dataField
            .map((e) => MarketingStudioContent.fromJson(e))
            .toList();
      }
    }
    return [];
  }

  /// Create Content Studio Record (JSON)
  Future<MarketingStudioContent> createContent(
    MarketingStudioContent content,
  ) async {
    final response = await _client.post(
      '/api/marketing/content-creation',
      data: content.toJson(),
    );
    final rawData = response.data;
    if (rawData is Map && rawData['success'] == false) {
      throw StateError(
        rawData['message']?.toString() ?? 'Content creation failed.',
      );
    }
    final data = rawData is Map ? rawData['data'] ?? rawData : rawData;
    if (data is! Map) {
      throw const FormatException(
        'Content creation returned an invalid record.',
      );
    }
    return MarketingStudioContent.fromJson(Map<String, dynamic>.from(data));
  }

  /// Delete Content Studio Record
  Future<bool> deleteContent({
    required String id,
    required String entityType,
  }) async {
    final response = await _client.delete(
      '/api/marketing/content-creation',
      queryParameters: {'id': id, 'entityType': entityType},
    );
    return response.statusCode == 200;
  }

  /// Upload Video via Multipart Form
  Future<MarketingStudioContent> uploadVideoMultipart({
    required String filePath,
    required String title,
    bool isReel = true,
    String? hook,
    String? audioTrack,
    String? format,
    String? director,
    int? durationSeconds,
    List<String>? platforms,
    ProgressCallback? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      'title': title,
      'isReel': isReel.toString(),
      if (hook != null) 'hook': hook,
      if (audioTrack != null) 'audioTrack': audioTrack,
      if (format != null) 'format': format,
      if (director != null) 'director': director,
      if (durationSeconds != null)
        'durationSeconds': durationSeconds.toString(),
      if (platforms != null) 'platforms': platforms.toString(),
      'video': await MultipartFile.fromFile(filePath),
    });

    final response = await _client.uploadMultipart(
      '/api/videos',
      formData: formData,
      onSendProgress: onSendProgress,
    );

    final rawData = response.data;
    return MarketingStudioContent.fromJson(rawData['data'] ?? rawData);
  }

  // ==========================================
  // 6. VISITS & FIELD MARKETING
  // ==========================================

  /// Get Field Visits
  Future<List<FieldVisit>> getVisits() async {
    final response = await _client.get('/api/marketing/visits');
    dynamic data = response.data;
    if (data is Map) {
      data = data['data'] ?? data;
      if (data is Map) {
        data = data['items'] ?? data['records'] ?? data['visits'] ?? data;
      }
    }
    if (data is! List) {
      throw const FormatException('Visits API returned an invalid list.');
    }
    return data
        .whereType<Map>()
        .map((item) => FieldVisit.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  /// Create Field Visit
  Future<FieldVisit> createVisit(FieldVisit visit) async {
    final response = await _client.post(
      '/api/marketing/visits',
      data: visit.toJson(),
    );
    final rawData = response.data;
    if (rawData is Map && rawData['success'] == false) {
      throw StateError(
        rawData['message']?.toString() ?? 'Visit creation failed.',
      );
    }
    final data = rawData is Map ? rawData['data'] ?? rawData : rawData;
    if (data is! Map) {
      throw const FormatException('Visit creation returned an invalid record.');
    }
    return FieldVisit.fromJson(Map<String, dynamic>.from(data));
  }

  /// Submit and Verify Field Visit Outcome
  Future<Map<String, dynamic>> submitAndVerifyVisit({
    required String id,
    required String status,
    String? outcomeNotes,
    String? verifiedLocation,
  }) async {
    final response = await _client.put(
      '/api/marketing/visits',
      data: {
        'id': id,
        'status': status,
        if (outcomeNotes != null) 'outcomeNotes': outcomeNotes,
        if (verifiedLocation != null) 'verifiedLocation': verifiedLocation,
      },
    );
    if (response.data == null) return {'success': true};
    if (response.data is Map<String, dynamic>) {
      return response.data as Map<String, dynamic>;
    }
    if (response.data is Map) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    throw const FormatException(
      'Visit submission returned an invalid response.',
    );
  }

  // ==========================================
  // 7. TASKS, HELPDESK & ASSETS
  // ==========================================

  /// List Marketing Tasks
  Future<List<MarketingTask>> getTasks() async {
    final response = await getEmployeeTasks();
    return _responseList(response).map(MarketingTask.fromJson).toList();
  }

  /// Create Task
  Future<MarketingTask> createTask(MarketingTask task) async {
    final response = await createEmployeeTask(task.toJson());
    return MarketingTask.fromJson(_responseRecord(response));
  }

  /// Update Task Status (TODO -> IN_PROGRESS -> COMPLETED)
  Future<MarketingTask> updateTaskStatus(int taskId, String status) async {
    final response = await patchEmployeeTask({
      'taskId': taskId,
      'status': status,
    });
    return MarketingTask.fromJson(_responseRecord(response));
  }

  /// Create Help Desk Ticket
  Future<HelpDeskTicket> createHelpDeskTicket(HelpDeskTicket ticket) async {
    final response = await createEmployeeHelpDesk(ticket.toJson());
    return HelpDeskTicket.fromJson(_responseRecord(response));
  }

  /// List Assigned Assets
  Future<List<Map<String, dynamic>>> getAssets() async {
    return _responseList(await getEmployeeAssets());
  }

  /// Return Asset or Request Maintenance
  Future<Map<String, dynamic>> updateAssetAction({
    required int assetId,
    required String action, // "return" or "maintenance"
    String? notes,
  }) async {
    return patchEmployeeAsset({
      'assetId': assetId,
      'action': action,
      if (notes != null) 'notes': notes,
    });
  }

  // ==========================================
  // 8. SYSTEM API KEYS & AUDIT
  // ==========================================

  /// Audit System API Keys & Credentials
  Future<Map<String, dynamic>> auditApiKeys() async {
    final response = await _client.get('/api/system/api-keys');
    return response.data as Map<String, dynamic>;
  }

  /// Generate Cryptographic API Key
  Future<Map<String, dynamic>> generateApiKey({
    String keyType = 'API_KEY',
    String prefix = 'nyxora',
  }) async {
    final response = await _client.post(
      '/api/system/api-keys/generate',
      data: {'keyType': keyType, 'prefix': prefix},
    );
    return response.data as Map<String, dynamic>;
  }
}
