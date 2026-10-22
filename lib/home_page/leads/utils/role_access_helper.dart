import 'package:flutter/foundation.dart';
import '../../../services/user_profile_manager.dart';
import '../models/lead_models.dart';

class RoleAccessHelper {
  static ValueNotifier<UserRole?> debugRoleOverride = ValueNotifier<UserRole?>(null);

  static UserRole getCurrentRole() {
    if (debugRoleOverride.value != null) {
      return debugRoleOverride.value!;
    }
    try {
      final profile = UserProfileManager.currentProfile;
      final roleStr = (profile['role'] ?? profile['accessRole'] ?? profile['access_role'] ?? '').toString().toLowerCase();
      if (roleStr.contains('admin') || roleStr.contains('administrator')) {
        return UserRole.admin;
      }
      if (roleStr.contains('manager') || roleStr.contains('lead') || roleStr.contains('head')) {
        return UserRole.manager;
      }
    } catch (_) {}
    return UserRole.salesExecutive;
  }

  static bool canViewFinancials() {
    final role = getCurrentRole();
    return role == UserRole.admin || role == UserRole.manager;
  }

  static void setDebugRole(UserRole? role) {
    if (kDebugMode) {
      debugRoleOverride.value = role;
    }
  }
}
