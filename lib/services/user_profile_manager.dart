import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';

class UserProfileManager {
  static final UserProfileManager instance = UserProfileManager._();
  UserProfileManager._();

  static const String _prefsKey = 'user_profile_cache_v1';
  static const String _cacheEmailKey = 'user_profile_cache_email_v1';
  static const String _currentEmailKey = 'att_current_user_email';
  static Future<Map<String, dynamic>?>? _initialization;

  static const Map<String, String> _sampleProfileValues = {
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
    'avatar_url':
        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
  };

  static final ValueNotifier<Map<String, dynamic>> profileNotifier =
      ValueNotifier<Map<String, dynamic>>(_emptyProfile());

  static Map<String, dynamic> _emptyProfile() => {
    for (final field in _sampleProfileValues.keys) field: '',
  };

  static Map<String, dynamic> get currentProfile => profileNotifier.value;

  static String get employeeName =>
      _valueAsText(profileNotifier.value['name']) ?? 'Employee';

  static String get avatarUrl =>
      _valueAsText(profileNotifier.value['avatar_url']) ?? '';

  // Initialize and load saved profile from local cache and sync with live database/API
  static Future<Map<String, dynamic>?> initialize() async {
    final pending = _initialization;
    if (pending != null) return pending;

    final request = _initialize();
    late final Future<Map<String, dynamic>?> trackedRequest;
    trackedRequest = request.whenComplete(() {
      if (identical(_initialization, trackedRequest)) {
        _initialization = null;
      }
    });
    _initialization = trackedRequest;
    return trackedRequest;
  }

  static Future<Map<String, dynamic>?> _initialize() async {
    await loadFromCache();
    return syncWithApi();
  }

  // Load cached profile
  static Future<void> loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedString = prefs.getString(_prefsKey);
      if (cachedString != null && cachedString.isNotEmpty) {
        final activeEmail = prefs
            .getString(_currentEmailKey)
            ?.trim()
            .toLowerCase();
        final cachedEmail = prefs
            .getString(_cacheEmailKey)
            ?.trim()
            .toLowerCase();
        if (activeEmail != null &&
            activeEmail.isNotEmpty &&
            cachedEmail != activeEmail) {
          profileNotifier.value = _emptyProfile();
          return;
        }
        final decoded = _withoutSampleValues(
          Map<String, dynamic>.from(jsonDecode(cachedString) as Map),
        );
        final cachedAvatar = resolveAvatarUrl(decoded['avatar_url']);
        if (cachedAvatar != null) decoded['avatar_url'] = cachedAvatar;
        profileNotifier.value = {...profileNotifier.value, ...decoded};
      }
    } catch (e) {
      debugPrint('UserProfileManager loadFromCache error: $e');
    }
  }

  // Update profile in real-time across all listening screens (Home Page, Profile Card, Details)
  static void updateProfile(
    Map<String, dynamic> newFields, {
    bool syncRemote = true,
  }) {
    profileNotifier.value = {...profileNotifier.value, ...newFields};
    _saveToCache();
    if (syncRemote) {
      ApiService.updateProfile(newFields);
    }
  }

  static Future<void> _saveToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(profileNotifier.value));
      final email = prefs.getString(_currentEmailKey);
      if (email != null && email.trim().isNotEmpty) {
        await prefs.setString(_cacheEmailKey, email.trim().toLowerCase());
      }
    } catch (e) {
      debugPrint('UserProfileManager saveToCache error: $e');
    }
  }

  static Future<Map<String, dynamic>?> syncWithApi() async {
    Map<String, dynamic> profileResponse = {};
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_currentEmailKey)?.trim();

    try {
      profileResponse = await ApiService.getProfile() ?? {};
    } catch (e) {
      debugPrint('UserProfileManager profile request failed: $e');
    }

    if (profileResponse.isEmpty || profileResponse['success'] == false) {
      return null;
    }

    final profile = _flattenProfile(profileResponse);
    final mapped = _mapProfile(profile, fallbackEmail: email);
    if (mapped.isEmpty) return null;

    updateProfile(mapped, syncRemote: false);
    return mapped;
  }

  static Map<String, dynamic> _flattenProfile(Map<String, dynamic> source) {
    final flattened = <String, dynamic>{};

    void collect(Map<String, dynamic> current, int depth) {
      if (depth > 6) return;
      flattened.addAll(current);
      for (final key in const [
        'data',
        'employee',
        'marketingEmployee',
        'marketing_employee',
        'employeeDetails',
        'employee_details',
        'employeeProfile',
        'employee_profile',
        'profile',
        'user',
        'result',
        'details',
        'personalInfo',
        'personal_info',
        'contactInfo',
        'contact_info',
      ]) {
        final nested = current[key];
        if (nested is Map) {
          collect(Map<String, dynamic>.from(nested), depth + 1);
        }
      }
    }

    collect(source, 0);
    return flattened;
  }

  static Map<String, dynamic> _mapProfile(
    Map<String, dynamic> profile, {
    String? fallbackEmail,
  }) {
    dynamic firstValue(List<String> keys) {
      for (final key in keys) {
        final value = profile[key];
        if (_valueAsText(value) != null) return value;
      }
      return null;
    }

    final mapped = <String, dynamic>{};
    final firstName = firstValue(['firstName', 'first_name']);
    final lastName = firstValue(['lastName', 'last_name']);
    final name = firstValue([
      'fullLegalName',
      'full_legal_name',
      'legalName',
      'legal_name',
      'employeeName',
      'employee_name',
      'fullName',
      'full_name',
      'displayName',
      'display_name',
      'name',
    ]);
    final combinedName = [
      firstName,
      lastName,
    ].map(_valueAsText).whereType<String>().join(' ');
    _put(mapped, 'name', name ?? combinedName);
    _put(
      mapped,
      'full_legal_name',
      firstValue([
            'fullLegalName',
            'full_legal_name',
            'legalName',
            'legal_name',
          ]) ??
          name ??
          combinedName,
    );
    _put(
      mapped,
      'role',
      firstValue([
        'role',
        'designation',
        'jobTitle',
        'job_title',
        'position',
        'roleAccess',
        'role_access',
      ]),
    );
    _put(
      mapped,
      'emp_id',
      firstValue([
        'employeeId',
        'employee_id',
        'empId',
        'emp_id',
        'employeeCode',
        'employee_code',
        'employeeNumber',
        'employee_number',
      ]),
    );
    _put(
      mapped,
      'role_access',
      firstValue(['roleAccess', 'role_access', 'accessRole', 'access_role']),
    );
    _put(
      mapped,
      'email',
      firstValue([
            'email',
            'workEmail',
            'work_email',
            'emailAddress',
            'email_address',
          ]) ??
          fallbackEmail,
    );
    _put(
      mapped,
      'phone',
      firstValue([
        'phone',
        'phoneNumber',
        'phone_number',
        'mobile',
        'mobileNumber',
        'mobile_number',
        'contactNumber',
        'contact_number',
      ]),
    );
    _put(
      mapped,
      'date_of_joining',
      firstValue([
        'dateOfJoining',
        'date_of_joining',
        'joiningDate',
        'joining_date',
        'joinDate',
        'join_date',
      ]),
    );
    _put(
      mapped,
      'department',
      firstValue([
        'departmentName',
        'department_name',
        'department',
        'division',
        'team',
      ]),
    );
    _put(
      mapped,
      'employment_type',
      firstValue([
        'employmentType',
        'employment_type',
        'employment',
        'employeeType',
        'employee_type',
      ]),
    );
    _put(
      mapped,
      'address',
      firstValue([
        'address',
        'residentialAddress',
        'residential_address',
        'currentAddress',
        'current_address',
        'branch',
      ]),
    );
    _put(
      mapped,
      'emergency_contact',
      firstValue([
        'emergencyContact',
        'emergency_contact',
        'emergencyContactNumber',
        'emergency_contact_number',
      ]),
    );
    _put(
      mapped,
      'avatar_url',
      resolveAvatarUrl(
        firstValue([
          'avatarUrl',
          'avatar_url',
          'profilePhoto',
          'profile_photo',
          'profilePhotoUrl',
          'profile_photo_url',
          'profilePicture',
          'profile_picture',
          'photoUrl',
          'photo_url',
          'secure_url',
          'fileUrl',
          'file_url',
          'src',
          'imageUrl',
          'image_url',
          'avatar',
          'photo',
          'picture',
          'image',
        ]),
      ),
    );
    _put(
      mapped,
      'status',
      firstValue(['status', 'employeeStatus', 'employee_status']),
    );
    _put(
      mapped,
      'personal_email',
      firstValue([
        'personalEmail',
        'personal_email',
        'personalMail',
        'personal_mail',
      ]),
    );
    _put(
      mapped,
      'alternate_contact',
      firstValue([
        'alternateContact',
        'alternate_contact',
        'alternatePhone',
        'alternate_phone',
        'secondaryContact',
        'secondary_contact',
      ]),
    );
    _put(
      mapped,
      'father_husband_name',
      firstValue([
        'fatherHusbandName',
        'father_husband_name',
        'fatherName',
        'father_name',
        'husbandName',
        'husband_name',
      ]),
    );
    _put(
      mapped,
      'date_of_birth',
      firstValue(['dateOfBirth', 'date_of_birth', 'dob', 'birthDate']),
    );
    _put(mapped, 'gender', firstValue(['gender', 'sex']));
    _put(
      mapped,
      'marital_status',
      firstValue(['maritalStatus', 'marital_status']),
    );
    _put(
      mapped,
      'blood_group',
      firstValue(['bloodGroup', 'blood_group', 'bloodType', 'blood_type']),
    );
    _put(mapped, 'nationality', firstValue(['nationality', 'citizenship']));
    _put(
      mapped,
      'branch_location',
      firstValue([
        'branchLocation',
        'branch_location',
        'branchName',
        'branch_name',
        'officeLocation',
        'office_location',
      ]),
    );
    _put(
      mapped,
      'work_location',
      firstValue([
        'workLocation',
        'work_location',
        'locationName',
        'location_name',
        'officeLocation',
        'office_location',
      ]),
    );
    _put(
      mapped,
      'shift',
      firstValue(['shift', 'shiftName', 'shift_name', 'workShift']),
    );
    _put(
      mapped,
      'current_residential_address',
      firstValue([
        'currentResidentialAddress',
        'current_residential_address',
        'currentAddress',
        'current_address',
        'residentialAddress',
        'residential_address',
      ]),
    );
    _put(
      mapped,
      'permanent_address',
      firstValue(['permanentAddress', 'permanent_address']),
    );
    _put(
      mapped,
      'permanent_city',
      firstValue(['permanentCity', 'permanent_city', 'city']),
    );
    _put(
      mapped,
      'permanent_state',
      firstValue(['permanentState', 'permanent_state', 'state']),
    );
    _put(
      mapped,
      'pin_code',
      firstValue(['pinCode', 'pin_code', 'postalCode', 'postal_code', 'zip']),
    );
    _put(
      mapped,
      'aadhaar_number',
      firstValue([
        'aadhaarNumber',
        'aadhaar_number',
        'aadharNumber',
        'aadhar_number',
        'aadhaarCardNumber',
        'aadhaar_card_number',
        'aadharCardNumber',
        'aadhar_card_number',
        'aadhaar',
        'aadhar',
      ]),
    );
    _put(
      mapped,
      'pan_number',
      firstValue([
        'panNumber',
        'pan_number',
        'panCardNumber',
        'pan_card_number',
      ]),
    );
    _put(
      mapped,
      'annual_ctc',
      firstValue([
        'annualCtc',
        'annual_ctc',
        'annualCTC',
        'annualCtcPackage',
        'annual_ctc_package',
        'ctc',
        'annualSalary',
      ]),
    );
    _put(
      mapped,
      'monthly_base_salary',
      firstValue([
        'monthlyBaseSalary',
        'monthly_base_salary',
        'monthlySalary',
        'monthly_salary',
        'baseSalary',
        'base_salary',
      ]),
    );
    _put(
      mapped,
      'bank_institution',
      firstValue([
        'bankInstitution',
        'bank_institution',
        'bankName',
        'bank_name',
      ]),
    );
    _put(
      mapped,
      'account_holder',
      firstValue([
        'accountHolder',
        'account_holder',
        'accountHolderName',
        'account_holder_name',
      ]),
    );
    _put(
      mapped,
      'account_number',
      firstValue(['accountNumber', 'account_number', 'bankAccountNumber']),
    );
    _put(mapped, 'ifsc_code', firstValue(['ifscCode', 'ifsc_code', 'ifsc']));
    _put(
      mapped,
      'upi_virtual_address',
      firstValue([
        'upiVirtualAddress',
        'upi_virtual_address',
        'upiId',
        'upi_id',
      ]),
    );
    final qualifications = firstValue([
      'academicQualifications',
      'academic_qualifications',
      'qualifications',
      'education',
      'educationDetails',
      'education_details',
    ]);
    if (qualifications is Iterable) {
      final text = qualifications
          .map((item) {
            if (item is Map) {
              return [
                    'degree',
                    'qualification',
                    'course',
                    'institution',
                    'school',
                    'university',
                    'year',
                  ]
                  .map((key) => _valueAsText(item[key]))
                  .whereType<String>()
                  .join(' · ');
            }
            return _valueAsText(item) ?? '';
          })
          .where((item) => item.isNotEmpty)
          .join(', ');
      _put(mapped, 'academic_qualifications', text);
    } else {
      _put(mapped, 'academic_qualifications', qualifications);
    }

    return mapped;
  }

  static void _put(Map<String, dynamic> target, String field, dynamic value) {
    final text = _valueAsText(value);
    if (text != null) target[field] = text;
  }

  static String? _valueAsText(dynamic value) {
    if (value is Iterable) {
      final items = value
          .map(_valueAsText)
          .whereType<String>()
          .where((item) => item.isNotEmpty);
      final text = items.join(', ');
      return text.isEmpty ? null : text;
    }
    if (value is Map) {
      for (final key in const [
        'degree',
        'qualification',
        'course',
        'institution',
        'school',
        'university',
        'year',
        'url',
        'publicUrl',
        'public_url',
        'secure_url',
        'fileUrl',
        'file_url',
        'location',
        'path',
        'src',
        'name',
        'title',
        'value',
        'number',
      ]) {
        final text = _valueAsText(value[key]);
        if (text != null) return text;
      }
      return null;
    }
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  static String? resolveAvatarUrl(dynamic value) {
    final rawValue = _valueAsText(value);
    if (rawValue == null) return null;

    final uri = Uri.tryParse(rawValue);
    if (uri == null) return null;
    if (uri.scheme == 'http' || uri.scheme == 'https') {
      return uri.hasAuthority ? uri.toString() : null;
    }

    final relativePath = uri.scheme == 'file' ? uri.path : rawValue;
    if (relativePath.trim().isEmpty) return null;

    final apiUri = Uri.parse(ApiService.baseUrl);
    final origin = Uri(
      scheme: apiUri.scheme,
      host: apiUri.host,
      port: apiUri.hasPort ? apiUri.port : null,
    );
    final normalizedPath = relativePath.startsWith('/')
        ? relativePath
        : '/$relativePath';
    return origin.resolve(normalizedPath).toString();
  }

  static Map<String, dynamic> _withoutSampleValues(
    Map<String, dynamic> profile,
  ) {
    profile.removeWhere((key, value) {
      final sampleValue = _sampleProfileValues[key];
      return sampleValue != null && value.toString().trim() == sampleValue;
    });
    if (profile['name']?.toString() == 'Rohan Sharma') {
      profile.remove('name');
    }
    if (profile['emp_id']?.toString() == 'EMP-1048') {
      profile.remove('emp_id');
    }
    if (profile['email']?.toString() == 'rohan.sharma@nyxora.com') {
      profile.remove('email');
    }
    return profile;
  }
}
