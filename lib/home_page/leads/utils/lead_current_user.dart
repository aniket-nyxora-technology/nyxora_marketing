import '../../../services/user_profile_manager.dart';

/// Name of the logged-in user, used as the author of notes.
String currentUserName() {
  final name = UserProfileManager.profileNotifier.value['name']?.toString().trim();
  return (name == null || name.isEmpty) ? 'Me' : name;
}