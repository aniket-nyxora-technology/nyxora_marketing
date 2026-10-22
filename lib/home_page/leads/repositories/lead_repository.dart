import '../models/lead_models.dart';

abstract class LeadRepository {
  Future<List<Lead>> getLeads();
  Future<Lead> getLeadById(String id);
  Future<void> updateLeadStatus(String leadId, LeadStatus newStatus);
  Future<void> addNote(String leadId, String noteText, String author);
  Future<void> addFollowUp(String leadId, DateTime dueDate, String note);
}

abstract class NotificationRepository {
  Future<List<AppNotificationItem>> getNotifications();
  Future<void> markAsRead(String notificationId);
}

abstract class AnalyticsRepository {
  Future<List<CampaignStats>> getCampaignStats();
}

abstract class TeamRepository {
  Future<List<TeamMember>> getTeamMembers();
}
