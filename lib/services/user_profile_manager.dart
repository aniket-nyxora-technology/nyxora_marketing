import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class UserProfileManager {
  static final UserProfileManager instance = UserProfileManager._();
  UserProfileManager._();

  static const String _prefsKey = 'user_profile_cache_v1';

  // Default initial profile
  static final Map<String, dynamic> _defaultProfile = {
    'name': 'Aniket Raj',
    'role': 'Marketing Lead',
    'emp_id': 'DOC-2041',
    'email': 'aniket.raj@nyxora.com',
    'phone': '+91 98765 43210',
    'date_of_joining': 'January 15, 2024',
    'department': 'Marketing & Growth',
    'employment_type': 'Full-Time (Permanent)',
    'address': 'Flat 402, Skyline Residency, Sector 62, Noida, UP - 201301',
    'emergency_contact': 'Rahul Raj (Brother) • +91 91234 56789',
    'avatar_url': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
  };

  // Shared ValueNotifier to link Employee Profile and Home Screen in real-time
  static final ValueNotifier<Map<String, dynamic>> profileNotifier =
      ValueNotifier<Map<String, dynamic>>(Map<String, dynamic>.from(_defaultProfile));

  static Map<String, dynamic> get currentProfile => profileNotifier.value;

  static String get employeeName =>
      profileNotifier.value['name']?.toString() ?? 'Aniket Raj';

  static String get avatarUrl =>
      profileNotifier.value['avatar_url']?.toString() ??
      'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150';

  // Initialize and load saved profile from local cache and sync with live database/API
  static Future<void> initialize() async {
    await loadFromCache();
    await syncWithApi();
  }

  // Load cached profile
  static Future<void> loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedString = prefs.getString(_prefsKey);
      if (cachedString != null && cachedString.isNotEmpty) {
        final decoded = jsonDecode(cachedString) as Map<String, dynamic>;
        profileNotifier.value = {
          ...profileNotifier.value,
          ...decoded,
        };
      }
    } catch (e) {
      debugPrint('UserProfileManager loadFromCache error: $e');
    }
  }

  // Update profile in real-time across all listening screens (Home Page, Profile Card, Details)
  static void updateProfile(Map<String, dynamic> newFields, {bool syncRemote = true}) {
    profileNotifier.value = {
      ...profileNotifier.value,
      ...newFields,
    };
    _saveToCache();
    if (syncRemote) {
      ApiService.updateProfile(newFields);
    }
  }

  static Future<void> _saveToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(profileNotifier.value));
    } catch (e) {
      debugPrint('UserProfileManager saveToCache error: $e');
    }
  }

  // Fetch live profile from database via ApiService and update shared state
  static Future<Map<String, dynamic>?> syncWithApi() async {
    try {
      final res = await ApiService.getProfile();
      if (res != null) {
        final profile = (res['data'] is Map<String, dynamic>)
            ? res['data'] as Map<String, dynamic>
            : (res['user'] is Map<String, dynamic>)
                ? res['user'] as Map<String, dynamic>
                : res;

        final Map<String, dynamic> mapped = {};

        final name = profile['name'] ?? profile['full_name'] ?? profile['employee_name'];
        if (name != null && name.toString().trim().isNotEmpty) {
          mapped['name'] = name.toString().trim();
        }

        final role = profile['role'] ?? profile['designation'];
        if (role != null && role.toString().trim().isNotEmpty) {
          mapped['role'] = role.toString().trim();
        }

        final empId = profile['employee_id'] ?? profile['emp_id'] ?? profile['id'];
        if (empId != null && empId.toString().trim().isNotEmpty) {
          mapped['emp_id'] = empId.toString().trim();
        }

        final email = profile['email'] ?? profile['work_email'];
        if (email != null && email.toString().trim().isNotEmpty) {
          mapped['email'] = email.toString().trim();
        }

        final phone = profile['phone'] ?? profile['phone_number'] ?? profile['mobile'];
        if (phone != null && phone.toString().trim().isNotEmpty) {
          mapped['phone'] = phone.toString().trim();
        }

        final doj = profile['date_of_joining'] ?? profile['joining_date'] ?? profile['created_at'];
        if (doj != null && doj.toString().trim().isNotEmpty) {
          mapped['date_of_joining'] = doj.toString().trim();
        }

        final department = profile['department'] ?? profile['division'];
        if (department != null && department.toString().trim().isNotEmpty) {
          mapped['department'] = department.toString().trim();
        }

        final empType = profile['employment_type'] ?? profile['employment'];
        if (empType != null && empType.toString().trim().isNotEmpty) {
          mapped['employment_type'] = empType.toString().trim();
        }

        final address = profile['address'] ?? profile['residential_address'] ?? profile['branch'];
        if (address != null && address.toString().trim().isNotEmpty) {
          mapped['address'] = address.toString().trim();
        }

        final emergency = profile['emergency_contact'] ?? profile['emergencyContact'];
        if (emergency != null && emergency.toString().trim().isNotEmpty) {
          mapped['emergency_contact'] = emergency.toString().trim();
        }

        final avatar = profile['avatar_url'] ?? profile['avatar'] ?? profile['profile_photo'] ?? profile['image'];
        if (avatar != null && avatar.toString().trim().isNotEmpty) {
          mapped['avatar_url'] = avatar.toString().trim();
        }

        if (mapped.isNotEmpty) {
          updateProfile(mapped);
        }
        return profileNotifier.value;
      }
    } catch (e) {
      debugPrint('UserProfileManager syncWithApi error: $e');
    }
    return profileNotifier.value;
  }
}
