import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'nyxora_marketing_api_service.dart';

class ApiService {
  static const String baseUrl = 'https://nyxoratechnology.com/api';
  static String? authToken; // <-- Token store karne ke liye static variable
  static final NyxoraMarketingApiService _authApi = NyxoraMarketingApiService();

  static String get authHeader {
    if (authToken == null || authToken!.trim().isEmpty) return '';
    final cleaned = authToken!.trim().replaceFirst(
      RegExp(r'^(Bearer\s+)+', caseSensitive: false),
      '',
    );
    return 'Bearer $cleaned';
  }

  // --- 1. Login API ---
  static Future<Map<String, dynamic>?> login(
    String email,
    String password, {
    bool rememberMe = false,
  }) async {
    final response = await _authApi.login(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );
    authToken = response.token;
    return response.toJson();
  }

  static Future<Map<String, dynamic>?> loginMarketingEmployee(
    String email,
    String password, {
    bool rememberMe = false,
  }) async {
    final response = await _authApi.loginMarketingEmployee(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );
    authToken = response.token;
    return response.toJson();
  }

  // --- 2. GET Attendance Status (via OpenAPI /marketing/attendance/biometric) ---
  static Future<Map<String, dynamic>?> getAttendanceStatus() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/attendance/biometric'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (authHeader.isNotEmpty) 'Authorization': authHeader,
        },
      );

      print('Attendance Biometric Status Code: ${response.statusCode}');
      print('Attendance Biometric Status Body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      }
      return null;
    } catch (e) {
      print('Get Attendance Error: $e');
      return null;
    }
  }

  // --- 2b. GET Full Attendance Records (via /marketing/attendance) ---
  static Future<Map<String, dynamic>?> getAttendanceRecords() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/attendance'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (authHeader.isNotEmpty) 'Authorization': authHeader,
        },
      );

      print('Attendance Records Status Code: ${response.statusCode}');
      print('Attendance Records Body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      }
      return null;
    } catch (e) {
      print('Get Attendance Records Error: $e');
      return null;
    }
  }

  // --- 3. POST Mark Attendance (Punch In / Out) via Multipart ---
  static Future<Map<String, dynamic>?> markAttendance({
    required String action, // "checkin" ya "checkout"
    double latitude = 28.6139,
    double longitude = 77.2090,
    int? attendanceId,
    String remarks = "Out Location: Office Gate",
    String? biometricImagePath,
    double faceSimilarity = 0.95,
    String deviceId = 'mobile-app',
    String? employeeId,
    String? profilePhotoUrl,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/marketing/attendance/biometric');
      final request = http.MultipartRequest('POST', uri);

      // Headers
      request.headers['Accept'] = '*/*';
      if (authHeader.isNotEmpty) {
        request.headers['Authorization'] = authHeader;
      }

      // Fields matching OpenAPI Spec
      request.fields['deviceId'] = deviceId;
      request.fields['action'] = action == 'punchin'
          ? 'checkin'
          : (action == 'punchout' ? 'checkout' : action);
      request.fields['latitude'] = latitude.toString();
      request.fields['longitude'] = longitude.toString();
      request.fields['faceMatch'] = 'true';
      request.fields['faceSimilarity'] = faceSimilarity.toString();
      request.fields['timestamp'] = DateTime.now().toUtc().toIso8601String();
      if (attendanceId != null) {
        request.fields['attendanceId'] = attendanceId.toString();
      }
      request.fields['remarks'] = remarks;

      // Add employee ID and profile photo for face verification
      if (employeeId != null && employeeId.isNotEmpty) {
        request.fields['employeeId'] = employeeId;
      }
      if (profilePhotoUrl != null && profilePhotoUrl.isNotEmpty) {
        request.fields['profilePhotoUrl'] = profilePhotoUrl;
      }

      // Biometric image file upload (Key must be 'imageFile' per OpenAPI spec)
      if (biometricImagePath != null && biometricImagePath.isNotEmpty) {
        final file = File(biometricImagePath);
        if (await file.exists()) {
          request.files.add(
            await http.MultipartFile.fromPath('imageFile', biometricImagePath),
          );
        } else {
          print(
            'Warning: biometricImage file does not exist at $biometricImagePath',
          );
        }
      }

      print('Sending Multipart Attendance POST to: $uri');
      print('Fields: ${request.fields}');
      print(
        'Files attached: ${request.files.map((f) => '${f.field} (${f.length} bytes)').toList()}',
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Attendance Response Status: ${response.statusCode}');
      print('Attendance Response Body: ${response.body}');

      if (response.body.isNotEmpty) {
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            return {
              ...decoded,
              'statusCode': response.statusCode,
              'success':
                  response.statusCode == 200 ||
                  response.statusCode == 201 ||
                  (decoded['success'] == true),
            };
          }
        } catch (_) {}
      }

      final isSuccess =
          response.statusCode == 200 || response.statusCode == 201;
      return {
        'success': isSuccess,
        'statusCode': response.statusCode,
        'message': isSuccess
            ? 'Attendance recorded successfully'
            : 'Failed with status ${response.statusCode}',
      };
    } catch (e) {
      print('Mark Attendance Exception: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  // --- 3b. POST Biometric Attendance via Face Scanner ---
  static Future<Map<String, dynamic>?> submitBiometricAttendanceApi({
    required String action, // "checkin" ya "checkout"
    required String imagePath,
    String deviceId = 'mobile-app',
    double latitude = 0.0,
    double longitude = 0.0,
    double faceSimilarity = 0.95,
  }) async {
    return markAttendance(
      action: action,
      biometricImagePath: imagePath,
      deviceId: deviceId,
      latitude: latitude,
      longitude: longitude,
      faceSimilarity: faceSimilarity,
    );
  }

  static Future<Map<String, dynamic>?> getDashboardData() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/dashboard'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      // --- 4. GET Dashboard Metrics ---
      print('Dashboard Response Status: ${response.statusCode}');
      print('Dashboard Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Dashboard Error: $e');
      return null;
    }
  }

  // --- 5. GET User Profile ---
  static Future<Map<String, dynamic>?> getProfile() async {
    return _authApi.getProfile();
  }

  // --- 5b. Update User Profile ---
  static Future<bool> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/profile/update'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode(data),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Update Profile Error: $e');
      return false;
    }
  }

  // --- 6. GET Analytics Data---
  static Future<Map<String, dynamic>?> getAnalytics() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/analytics'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
          // Make sure 'Bearer ' is not duplicated elsewhere
        },
      );

      print('Analytics Response Status: ${response.statusCode}');
      print('Analytics Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Analytics Error: $e');
      return null;
    }
  }

  // --- 7. GET Accounts Data---
  static Future<Map<String, dynamic>?> getAccounts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/accounts'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
          // Make sure 'Bearer ' is not duplicated elsewhere
        },
      );

      print('Accounts Response Status: ${response.statusCode}');
      print('Accounts Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Accounts Error: $e');
      return null;
    }
  }

  // --- 8. POST Create Marketing Account ---
  static Future<Map<String, dynamic>?> createAccount({
    required String name,
    required String externalAccountId,
    required int platformId,
    required String currency,
    required String connectedUser,
    required String integrationType,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/marketing/accounts');

      final body = jsonEncode({
        'name': name,
        'externalAccountId': externalAccountId,
        'platformId': platformId,
        'currency': currency,
        'status': 'ACTIVE',
        'connectedUser': connectedUser,
        'integrationType': integrationType,
        'lastSync': DateTime.now().toIso8601String(),
        // Add lastSync just in case backend expects it
      });

      print('Sending Account POST to: $uri');
      print('Payload: $body');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: body,
      );

      print('Account POST Status: ${response.statusCode}');
      print('Account POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      print('Create Account Exception: $e');
      return null;
    }
  }

  // --- 9. DELETE Marketing Account ---
  static Future<bool> deleteAccount(int accountId) async {
    try {
      final uri = Uri.parse('$baseUrl/marketing/accounts/$accountId');
      print('Sending DELETE request to: $uri');

      final response = await http.delete(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Account DELETE Status: ${response.statusCode}');
      print('Account DELETE Body: ${response.body}');

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204) {
        return true;
      }
      return false;
    } catch (e) {
      print('Delete Account Exception: $e');
      return false;
    }
  }

  // --- 10. GET Campaigns List ---
  static Future<Map<String, dynamic>?> getCampaigns() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/campaigns'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Campaigns GET Status: ${response.statusCode}');
      print('Campaigns GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Campaigns Error: $e');
      return null;
    }
  }

  // --- 11. POST Create Campaign ---
  static Future<Map<String, dynamic>?> createCampaign({
    required String name,
    required String code,
    required String status,
    required int objectiveId,
    required String campaignType,
    required int productId,
    required int channelId,
    required String startDate, // Send as ISO string or YYYY-MM-DD
    required String endDate,
    required double budget,
    required double dailyBudget,
    required double actualSpend,
    required double expectedRevenue,
    required double actualRevenue,
    required int ownerId,
    required String targetAudience,
    required String region,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/marketing/campaigns');
      final body = jsonEncode({
        'name': name,
        'code': code,
        'status': status,
        'objectiveId': objectiveId,
        'campaignType': campaignType,
        'productId': productId,
        'channelId': channelId,
        'startDate': startDate,
        'endDate': endDate,
        'budget': budget,
        'dailyBudget': dailyBudget,
        'actualSpend': actualSpend,
        'expectedRevenue': expectedRevenue,
        'actualRevenue': actualRevenue,
        'ownerId': ownerId,
        'targetAudience': targetAudience,
        'region': region,
      });

      print('Sending Campaign POST to: $uri');
      print('Payload: $body');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: body,
      );

      print('Campaign POST Status: ${response.statusCode}');
      print('Campaign POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('Create Campaign Exception: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> updateCampaign(
    Map<String, dynamic> campaign,
  ) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/marketing/campaigns'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': '****** ?? ""}',
      },
      body: jsonEncode(campaign),
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>?> deleteCampaign(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/marketing/campaigns')
          .replace(queryParameters: {'id': id.toString()}),
      headers: {'Accept': 'application/json', 'Authorization': '****** ?? ""}'},
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<dynamic> getProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: {'Accept': 'application/json', 'Authorization': '****** ?? ""}'},
    );
    return jsonDecode(response.body);
  }

  static Future<dynamic> getMarketingUsers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/marketing/users'),
      headers: {'Accept': 'application/json', 'Authorization': '****** ?? ""}'},
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>?> getCampaignAdSets(int campaignId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/marketing/ad-sets')
          .replace(queryParameters: {'campaignId': campaignId.toString()}),
      headers: {'Accept': 'application/json', 'Authorization': '****** ?? ""}'},
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>?> createCampaignAdSet({
    required int campaignId,
    required String name,
    required double budget,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/marketing/ad-sets'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': '****** ?? ""}',
      },
      body: jsonEncode({
        'campaignId': campaignId,
        'name': name,
        'budget': budget,
      }),
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>?> deleteCampaignAdSet(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/marketing/ad-sets')
          .replace(queryParameters: {'id': id.toString()}),
      headers: {'Accept': 'application/json', 'Authorization': '****** ?? ""}'},
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>?> getCampaignAds({
    int? campaignId,
    int? adSetId,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/marketing/ads').replace(
        queryParameters: {
          if (campaignId != null) 'campaignId': campaignId.toString(),
          if (adSetId != null) 'adSetId': adSetId.toString(),
        },
      ),
      headers: {'Accept': 'application/json', 'Authorization': '****** ?? ""}'},
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>?> createCampaignAd({
    required int adSetId,
    required String name,
    required String creativeUrl,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/marketing/ads'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': '****** ?? ""}',
      },
      body: jsonEncode({
        'adSetId': adSetId,
        'name': name,
        'creativeUrl': creativeUrl,
      }),
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>?> updateCampaignAdMetrics({
    required int id,
    required double spend,
    required int impressions,
    required int clicks,
    required int leads,
    required int conversions,
    required double revenue,
  }) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/marketing/ads'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': '****** ?? ""}',
      },
      body: jsonEncode({
        'id': id,
        'spend': spend,
        'impressions': impressions,
        'clicks': clicks,
        'leads': leads,
        'conversions': conversions,
        'revenue': revenue,
      }),
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>?> getCampaignAdData(int adId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/marketing/ads/data')
          .replace(queryParameters: {'adId': adId.toString()}),
      headers: {'Accept': 'application/json', 'Authorization': '****** ?? ""}'},
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>?> addCampaignAdData({
    required int adId,
    required DateTime recordedDate,
    required double spend,
    required int impressions,
    required int clicks,
    required int leads,
    required int conversions,
    required double revenue,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/marketing/ads/data'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': '****** ?? ""}',
      },
      body: jsonEncode({
        'adId': adId,
        'recordedDate': recordedDate.toIso8601String(),
        'spend': spend,
        'impressions': impressions,
        'clicks': clicks,
        'leads': leads,
        'conversions': conversions,
        'revenue': revenue,
      }),
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>?> deleteCampaignAd(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/marketing/ads')
          .replace(queryParameters: {'id': id.toString()}),
      headers: {'Accept': 'application/json', 'Authorization': '****** ?? ""}'},
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // --- 12. GET End-of-Day Report ---
  static Future<Map<String, dynamic>?> getEndOfDay() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/end-of-day'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('End-of-Day GET Status: ${response.statusCode}');
      print('End-of-Day GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get End-of-Day Error: $e');
      return null;
    }
  }

  // --- 13. POST Submit End-of-Day Report ---
  static Future<Map<String, dynamic>?> submitEndOfDay({
    required String summary,
    required String achievements,
    required String challenges,
    required String planForTomorrow,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/marketing/end-of-day');
      final body = jsonEncode({
        'summary': summary,
        'achievements': achievements,
        'challenges': challenges,
        'planForTomorrow': planForTomorrow,
      });

      print('Sending End-of-Day POST to: $uri');
      print('Payload: $body');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: body,
      );

      print('End-of-Day POST Status: ${response.statusCode}');
      print('End-of-Day POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('Submit End-of-Day Exception: $e');
      return null;
    }
  }

  // --- 14. GET Start of Day ---
  static Future<Map<String, dynamic>?> getStartOfDay() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/start-of-day'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );
      print('Start of Day GET Status: ${response.statusCode}');
      print('Start of Day GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Start of Day Error: $e');
      return null;
    }
  }

  // --- 15. POST Create Start of Day ---
  static Future<Map<String, dynamic>?> createStartOfDay({
    required String plan,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/start-of-day'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'plan': plan}),
      );
      print('Start of Day POST Status: ${response.statusCode}');
      print('Start of Day POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create Start of Day Error: $e');
      return null;
    }
  }

  // --- 16. PATCH Update Start of Day ---
  static Future<Map<String, dynamic>?> updateStartOfDay({
    required String plan,
  }) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/marketing/start-of-day'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'plan': plan}),
      );
      print('Start of Day PATCH Status: ${response.statusCode}');
      print('Start of Day PATCH Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Update Start of Day Error: $e');
      return null;
    }
  }

  // --- 17. GET Marketing Projects ---
  static Future<Map<String, dynamic>?> getProjects() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/projects'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Projects GET Status: ${response.statusCode}');
      print('Projects GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Projects Error: $e');
      return null;
    }
  }

  // --- 18. POST Create Marketing Project ---
  static Future<Map<String, dynamic>?> createProject({
    required String name,
    required String description,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/projects'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'name': name, 'description': description}),
      );

      print('Projects POST Status: ${response.statusCode}');
      print('Projects POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create Project Error: $e');
      return null;
    }
  }

  // --- 19. GET Help Desk Records ---
  static Future<Map<String, dynamic>?> getHelpDesk() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/help-desk'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Help Desk GET Status: ${response.statusCode}');
      print('Help Desk GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Help Desk Error: $e');
      return null;
    }
  }

  // --- 20. POST Create Help Desk Item ---
  static Future<Map<String, dynamic>?> createHelpDeskItem({
    required String subject,
    required String description,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/help-desk'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'subject': subject, 'description': description}),
      );

      print('Help Desk POST Status: ${response.statusCode}');
      print('Help Desk POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create Help Desk Error: $e');
      return null;
    }
  }

  // --- 21. GET Marketing Assets ---
  static Future<Map<String, dynamic>?> getAssets() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/assets'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Assets GET Status: ${response.statusCode}');
      print('Assets GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Assets Error: $e');
      return null;
    }
  }

  // --- 22. POST Upload Marketing Asset ---
  static Future<Map<String, dynamic>?> uploadAsset({
    required String name,
    required String type,
    required String url,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/assets'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'name': name, 'type': type, 'url': url}),
      );

      print('Assets POST Status: ${response.statusCode}');
      print('Assets POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Upload Asset Error: $e');
      return null;
    }
  }

  // --- GET Marketing Landing Pages ---
  static Future<Map<String, dynamic>?> getLandingPages() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/landing-pages'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Landing Pages GET Status: ${response.statusCode}');
      print('Landing Pages GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Landing Pages Error: $e');
      return null;
    }
  }

  // --- POST Create Landing Page ---
  static Future<Map<String, dynamic>?> createLandingPage({
    required String name,
    required String url,
    required String campaign,
    required String product,
    required String form,
    required String cta,
    required String status,
    required String seoTitle,
    required String trackingId,
    required String seoDescription,
  }) async {
    try {
      final cleanCampaign = campaign.startsWith('Select')
          ? 'Lead Generation'
          : campaign;
      final cleanProduct = product.startsWith('Select')
          ? 'CRM Software'
          : product;
      final cleanForm = form.startsWith('Select') ? 'Website Lead Form' : form;

      final bodyData = {
        'name': name,
        'title': name,
        'url': url,
        'slug': url,
        'campaign': cleanCampaign,
        'product': cleanProduct,
        'form': cleanForm,
        'cta': cta.isEmpty ? 'Get started' : cta,
        'status': status,
        'seoTitle': seoTitle,
        'trackingId': trackingId,
        'seoDescription': seoDescription,
      };

      print('Landing Pages POST Payload: ${jsonEncode(bodyData)}');

      final response = await http.post(
        Uri.parse('$baseUrl/marketing/landing-pages'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode(bodyData),
      );

      print('Landing Pages POST Status: ${response.statusCode}');
      print('Landing Pages POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create Landing Page Error: $e');
      return null;
    }
  }

  // --- PATCH Update Landing Page ---
  static Future<Map<String, dynamic>?> updateLandingPage(Map<String, dynamic> data) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/marketing/landing-pages'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode(data),
      );

      print('Landing Pages PATCH Status: ${response.statusCode}');
      print('Landing Pages PATCH Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Update Landing Page Error: $e');
      return null;
    }
  }

  // --- DELETE Landing Page ---
  static Future<bool> deleteLandingPage(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/marketing/landing-pages').replace(queryParameters: {'id': id.toString()}),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Landing Pages DELETE Status: ${response.statusCode}');
      print('Landing Pages DELETE Body: ${response.body}');

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print('Delete Landing Page Error: $e');
      return false;
    }
  }

  // --- GET Marketing Channels ---
  static Future<Map<String, dynamic>?> getChannels() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/channels'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Channels GET Status: ${response.statusCode}');
      print('Channels GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Channels Error: $e');
      return null;
    }
  }

  // --- GET Marketing Tasks ---
  static Future<Map<String, dynamic>?> getTasks() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/tasks'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Tasks GET Status: ${response.statusCode}');
      print('Tasks GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Tasks Error: $e');
      return null;
    }
  }

  // --- POST Create Marketing Task ---
  static Future<Map<String, dynamic>?> createTask({
    required String title,
    String? description,
    String? priority,
    String? status,
    String? dueDate,
  }) async {
    try {
      final Map<String, dynamic> bodyData = {
        'title': title,
        'description': description,
        'priority': priority,
        'status': status,
        'dueDate': dueDate,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/marketing/tasks'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode(bodyData),
      );

      print('Tasks POST Status: ${response.statusCode}');
      print('Tasks POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create Task Error: $e');
      return null;
    }
  }

  // --- 21. GET Email Campaigns ---
  static Future<Map<String, dynamic>?> getEmailCampaigns() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/email-campaigns'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );
      print('Email Campaigns GET Status: ${response.statusCode}');
      print('Email Campaigns GET Body: ${response.body}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Email Campaigns Error: $e');
      return null;
    }
  }

  // --- 22. POST Create Email Campaign ---
  static Future<Map<String, dynamic>?> createEmailCampaign({
    required String name,
    required String subject,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/email-campaigns'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'name': name, 'subject': subject}),
      );
      print('Email Campaigns POST Status: ${response.statusCode}');
      print('Email Campaigns POST Body: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create Email Campaign Error: $e');
      return null;
    }
  }

  // --- 23. GET Email Providers ---
  static Future<Map<String, dynamic>?> getEmailProviders() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/email-providers'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );
      print('Email Providers GET Status: ${response.statusCode}');
      print('Email Providers GET Body: ${response.body}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Email Providers Error: $e');
      return null;
    }
  }

  // --- 24. POST Create Email Provider ---
  static Future<Map<String, dynamic>?> createEmailProvider({
    required String name,
    required String providerType,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/email-providers'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'name': name, 'providerType': providerType}),
      );
      print('Email Providers POST Status: ${response.statusCode}');
      print('Email Providers POST Body: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create Email Provider Error: $e');
      return null;
    }
  }

  // --- 25. GET Email Resources ---
  static Future<Map<String, dynamic>?> getEmailResources() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/email-resources'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );
      print('Email Resources GET Status: ${response.statusCode}');
      print('Email Resources GET Body: ${response.body}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Email Resources Error: $e');
      return null;
    }
  }

  // --- 26. POST Create Email Resource ---
  static Future<Map<String, dynamic>?> createEmailResource({
    required String title,
    required String link,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/email-resources'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'title': title, 'link': link}),
      );
      print('Email Resources POST Status: ${response.statusCode}');
      print('Email Resources POST Body: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create Email Resource Error: $e');
      return null;
    }
  }

  // --- 27. GET SMS Campaigns ---
  static Future<Map<String, dynamic>?> getSmsCampaigns() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/sms-campaigns'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );
      print('SMS Campaigns GET Status: ${response.statusCode}');
      print('SMS Campaigns GET Body: ${response.body}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get SMS Campaigns Error: $e');
      return null;
    }
  }

  // --- 28. POST Create SMS Campaign ---
  static Future<Map<String, dynamic>?> createSmsCampaign({
    required String name,
    required String message,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/sms-campaigns'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'name': name, 'message': message}),
      );
      print('SMS Campaigns POST Status: ${response.statusCode}');
      print('SMS Campaigns POST Body: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create SMS Campaign Error: $e');
      return null;
    }
  }

  // --- 29. GET SMS Providers ---
  static Future<Map<String, dynamic>?> getSmsProviders() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/sms-providers'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );
      print('SMS Providers GET Status: ${response.statusCode}');
      print('SMS Providers GET Body: ${response.body}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get SMS Providers Error: $e');
      return null;
    }
  }

  // --- 30. POST Create SMS Provider ---
  static Future<Map<String, dynamic>?> createSmsProvider({
    required String name,
    required String providerType,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/sms-providers'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'name': name, 'providerType': providerType}),
      );
      print('SMS Providers POST Status: ${response.statusCode}');
      print('SMS Providers POST Body: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create SMS Provider Error: $e');
      return null;
    }
  }

  // --- 31. GET SMS Resources ---
  static Future<Map<String, dynamic>?> getSmsResources() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/sms-resources'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );
      print('SMS Resources GET Status: ${response.statusCode}');
      print('SMS Resources GET Body: ${response.body}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get SMS Resources Error: $e');
      return null;
    }
  }

  // --- 32. POST Create SMS Resource ---
  static Future<Map<String, dynamic>?> createSmsResource({
    required String title,
    required String link,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/sms-resources'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'title': title, 'link': link}),
      );
      print('SMS Resources POST Status: ${response.statusCode}');
      print('SMS Resources POST Body: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create SMS Resource Error: $e');
      return null;
    }
  }

  // --- 33. GET WhatsApp Campaigns ---
  static Future<Map<String, dynamic>?> getWhatsappCampaigns() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/whatsapp-campaigns'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );
      print('WhatsApp Campaigns GET Status: ${response.statusCode}');
      print('WhatsApp Campaigns GET Body: ${response.body}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get WhatsApp Campaigns Error: $e');
      return null;
    }
  }

  // --- 34. POST Create WhatsApp Campaign ---
  static Future<Map<String, dynamic>?> createWhatsappCampaign({
    required String name,
    required String message,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/whatsapp-campaigns'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'name': name, 'message': message}),
      );
      print('WhatsApp Campaigns POST Status: ${response.statusCode}');
      print('WhatsApp Campaigns POST Body: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create WhatsApp Campaign Error: $e');
      return null;
    }
  }

  // --- 35. GET WhatsApp Providers ---
  static Future<Map<String, dynamic>?> getWhatsappProviders() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/whatsapp-providers'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );
      print('WhatsApp Providers GET Status: ${response.statusCode}');
      print('WhatsApp Providers GET Body: ${response.body}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get WhatsApp Providers Error: $e');
      return null;
    }
  }

  // --- 36. POST Create WhatsApp Provider ---
  static Future<Map<String, dynamic>?> createWhatsappProvider({
    required String name,
    required String providerType,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/whatsapp-providers'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'name': name, 'providerType': providerType}),
      );
      print('WhatsApp Providers POST Status: ${response.statusCode}');
      print('WhatsApp Providers POST Body: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create WhatsApp Provider Error: $e');
      return null;
    }
  }

  // --- 37. GET WhatsApp Templates ---
  static Future<Map<String, dynamic>?> getWhatsappTemplates() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/whatsapp-templates'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );
      print('WhatsApp Templates GET Status: ${response.statusCode}');
      print('WhatsApp Templates GET Body: ${response.body}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get WhatsApp Templates Error: $e');
      return null;
    }
  }

  // --- 38. POST Create WhatsApp Template ---
  static Future<Map<String, dynamic>?> createWhatsappTemplate({
    required String name,
    required String content,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/whatsapp-templates'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'name': name, 'content': content}),
      );
      print('WhatsApp Templates POST Status: ${response.statusCode}');
      print('WhatsApp Templates POST Body: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create WhatsApp Template Error: $e');
      return null;
    }
  }

  // --- GET Marketing Platforms ---
  static Future<Map<String, dynamic>?> getPlatforms() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/platforms'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Platforms GET Status: ${response.statusCode}');
      print('Platforms GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Platforms Error: $e');
      return null;
    }
  }

  // --- POST Create Marketing Platform ---
  static Future<Map<String, dynamic>?> createPlatform({
    required String name,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/platforms'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode({'name': name}),
      );

      print('Platforms POST Status: ${response.statusCode}');
      print('Platforms POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create Platform Error: $e');
      return null;
    }
  }

  // --- GET Campaign Objectives ---
  static Future<Map<String, dynamic>?> getObjectives() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/objectives'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Objectives GET Status: ${response.statusCode}');
      print('Objectives GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Objectives Error: $e');
      return null;
    }
  }

  // --- POST Create Marketing Objective ---
  static Future<Map<String, dynamic>?> createObjective({
    required String name,
    String status = 'ACTIVE',
  }) async {
    try {
      final bodyData = {'name': name, 'status': status};

      print('Objective POST Payload: ${jsonEncode(bodyData)}');

      final response = await http.post(
        Uri.parse('$baseUrl/marketing/objectives'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode(bodyData),
      );

      print('Objective POST Status: ${response.statusCode}');
      print('Objective POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create Objective Error: $e');
      return null;
    }
  }

  // --- GET Campaign Types ---
  static Future<Map<String, dynamic>?> getCampaignTypes() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/campaign-types'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Campaign Types GET Status: ${response.statusCode}');
      print('Campaign Types GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Campaign Types Error: $e');
      return null;
    }
  }

  // --- POST Create Campaign Type ---
  static Future<Map<String, dynamic>?> createCampaignType({
    required String name,
    required String code,
    required String category,
    String status = 'ACTIVE',
  }) async {
    try {
      final bodyData = {
        'name': name,
        'code': code,
        'category': category,
        'status': status,
      };

      print('Campaign Type POST Payload: ${jsonEncode(bodyData)}');

      final response = await http.post(
        Uri.parse('$baseUrl/marketing/campaign-types'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode(bodyData),
      );

      print('Campaign Types POST Status: ${response.statusCode}');
      print('Campaign Types POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create Campaign Type Error: $e');
      return null;
    }
  }

  // --- GET Lead Capture Forms ---
  static Future<Map<String, dynamic>?> getLeadCaptureForms() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/lead-capture/forms'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Lead Capture Forms GET Status: ${response.statusCode}');
      print('Lead Capture Forms GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Lead Capture Forms Error: $e');
      return null;
    }
  }

  // --- POST Create Lead Capture Form ---
  static Future<Map<String, dynamic>?> createLeadCaptureForm({
    required String name,
    required String status,
    required List<Map<String, dynamic>> fields,
  }) async {
    try {
      final bodyData = {'name': name, 'status': status, 'fields': fields};

      print('Lead Capture Form POST Payload: ${jsonEncode(bodyData)}');

      final response = await http.post(
        Uri.parse('$baseUrl/marketing/lead-capture/forms'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode(bodyData),
      );

      print('Lead Capture Forms POST Status: ${response.statusCode}');
      print('Lead Capture Forms POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create Lead Capture Form Error: $e');
      return null;
    }
  }

  // --- PATCH Update Lead Capture Form ---
  static Future<Map<String, dynamic>?> updateLeadCaptureForm(Map<String, dynamic> data) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/marketing/lead-capture/forms'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode(data),
      );

      print('Lead Capture Forms PATCH Status: ${response.statusCode}');
      print('Lead Capture Forms PATCH Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Update Lead Capture Form Error: $e');
      return null;
    }
  }

  // --- DELETE Lead Capture Form ---
  static Future<bool> deleteLeadCaptureForm(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/marketing/lead-capture/forms').replace(queryParameters: {'id': id.toString()}),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Lead Capture Forms DELETE Status: ${response.statusCode}');
      print('Lead Capture Forms DELETE Body: ${response.body}');

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print('Delete Lead Capture Form Error: $e');
      return false;
    }
  }

  // --- GET Captured Leads ---
  static Future<Map<String, dynamic>?> getCapturedLeads({
    int? id,
    int? employeeId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (id != null) queryParams['id'] = id.toString();
      if (employeeId != null) queryParams['employeeId'] = employeeId.toString();
      if (startDate != null) queryParams['startDate'] = startDate;
      if (endDate != null) queryParams['endDate'] = endDate;

      final response = await http.get(
        Uri.parse('$baseUrl/marketing/lead-capture/leads').replace(queryParameters: queryParams),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Captured Leads GET Status: ${response.statusCode}');
      print('Captured Leads GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Captured Leads Error: $e');
      return null;
    }
  }

  // --- POST Create Captured Lead ---
  static Future<Map<String, dynamic>?> createCapturedLead(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/marketing/lead-capture/leads'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode(data),
      );

      print('Captured Leads POST Status: ${response.statusCode}');
      print('Captured Leads POST Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Create Captured Lead Error: $e');
      return null;
    }
  }

  // --- PATCH Update Captured Lead ---
  static Future<Map<String, dynamic>?> updateCapturedLead(Map<String, dynamic> data) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/marketing/lead-capture/leads'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode(data),
      );

      print('Captured Leads PATCH Status: ${response.statusCode}');
      print('Captured Leads PATCH Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Update Captured Lead Error: $e');
      return null;
    }
  }

  // --- DELETE Captured Lead ---
  static Future<bool> deleteCapturedLead(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/marketing/lead-capture/leads').replace(queryParameters: {'id': id.toString()}),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Captured Leads DELETE Status: ${response.statusCode}');
      print('Captured Leads DELETE Body: ${response.body}');

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print('Delete Captured Lead Error: $e');
      return false;
    }
  }

  // --- GET Payroll Records ---
  static Future<Map<String, dynamic>?> getPayroll() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/payroll'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Payroll GET Status: ${response.statusCode}');
      print('Payroll GET Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Get Payroll Error: $e');
      return null;
    }
  }

  // --- Forgot Password API ---
  static Future<Map<String, dynamic>?> forgotPassword(String email) async {
    return _authApi.forgotPassword(email: email);
  }

  static Future<Map<String, dynamic>> requestMarketingPasswordReset(
    String email,
  ) {
    return _authApi.requestMarketingPasswordReset(email: email);
  }

  static Future<Map<String, dynamic>> resetMarketingPassword({
    required String email,
    String? currentPassword,
    String? resetCode,
    String? newPassword,
  }) {
    return _authApi.resetMarketingPassword(
      email: email,
      currentPassword: currentPassword,
      resetCode: resetCode,
      newPassword: newPassword,
    );
  }

  // --- Reset Password API ---
  static Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
    String? confirmPassword,
  }) async {
    return _authApi.resetPassword(
      token: token,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
  }

  static Future<Map<String, dynamic>> setFirstLoginPassword({
    required String password,
    required String confirmPassword,
  }) {
    return _authApi.setPassword(
      password: password,
      confirmPassword: confirmPassword,
    );
  }

  static Future<Map<String, dynamic>> verifyAuthToken(String token) {
    return _authApi.verifyToken(token);
  }

  static Future<Map<String, dynamic>> getMarketingPermissions() {
    return _authApi.getPermissions();
  }

  static Future<Map<String, dynamic>> lookupMarketingEmployee(String email) {
    return _authApi.lookupMarketingEmployee(email: email);
  }

  // --- GET Resignation Status ---
  static Future<Map<String, dynamic>?> getResignationStatus() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/resignation'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );
      print('Get Resignation Status: ${response.statusCode}');
      print('Get Resignation Body: ${response.body}');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Get Resignation Error: $e');
      return null;
    }
  }

  // --- POST Submit Resignation ---
  static Future<Map<String, dynamic>?> submitResignationApi({
    required int employeeId,
    required String reasonCategory,
    required String lastWorkingDay,
    required String detailedReason,
    required bool earlyReliefRequested,
    required bool agreementConfirmed,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/marketing/resignation');
      final bodyData = {
        'employeeId': employeeId,
        'reasonCategory': reasonCategory,
        'lastWorkingDay': lastWorkingDay,
        'detailedReason': detailedReason,
        'earlyReliefRequested': earlyReliefRequested,
        'agreementConfirmed': agreementConfirmed,
      };

      print('Submit Resignation Payload: ${jsonEncode(bodyData)}');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
        body: jsonEncode(bodyData),
      );

      print('Submit Resignation Status: ${response.statusCode}');
      print('Submit Resignation Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Submit Resignation Error: $e');
      return null;
    }
  }

  // --- DELETE Withdraw Resignation ---
  static Future<Map<String, dynamic>?> withdrawResignationApi() async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/marketing/resignation'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${authToken ?? ""}',
        },
      );

      print('Withdraw Resignation Status: ${response.statusCode}');
      print('Withdraw Resignation Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return jsonDecode(response.body);
    } catch (e) {
      print('Withdraw Resignation Error: $e');
      return null;
    }
  }

  // --- GET Marketing Notifications ---
  static Future<Map<String, dynamic>?> getNotifications({
    bool unreadOnly = false,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/marketing/notifications')
            .replace(queryParameters: {'unreadOnly': unreadOnly.toString()}),
        headers: {
          'accept': '*/*',
          if (authHeader.isNotEmpty) 'Authorization': authHeader,
        },
      );
      print('Notifications GET Status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) return decoded;
        throw const FormatException(
          'Notifications response must be an object.',
        );
      }
      return null;
    } catch (e) {
      print('Get Notifications Error: $e');
      return null;
    }
  }

  // --- PATCH Mark Notification as Read ---
  static Future<Map<String, dynamic>?> markNotificationAsRead({
    String? notificationId,
    required bool all,
  }) async {
    try {
      final bodyData = <String, dynamic>{'all': all};
      if (notificationId != null) {
        bodyData['notificationId'] = notificationId;
      }

      final response = await http.patch(
        Uri.parse('$baseUrl/marketing/notifications'),
        headers: {
          'accept': '*/*',
          'Content-Type': 'application/json',
          if (authHeader.isNotEmpty) 'Authorization': authHeader,
        },
        body: jsonEncode(bodyData),
      );
      print('Mark Notification Status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) return decoded;
        throw const FormatException(
          'Mark notification response must be an object.',
        );
      }
      return null;
    } catch (e) {
      print('Mark Notification Error: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> deleteNotification(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/notifications')
            .replace(queryParameters: {'id': id}),
        headers: {
          'accept': '*/*',
          if (authHeader.isNotEmpty) 'Authorization': authHeader,
        },
      );
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) return decoded;
        throw const FormatException(
          'Delete notification response must be an object.',
        );
      }
      return null;
    } catch (e) {
      print('Delete Notification Error: $e');
      return null;
    }
  }
}
