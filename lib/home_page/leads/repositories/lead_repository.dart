import 'dart:async';
import '../models/lead_models.dart';

abstract class LeadRepository {
  Future<List<Lead>> getLeads();
  Future<Lead> getLeadById(String id);
  Future<void> updateLeadStatus(String leadId, LeadStatus newStatus);
  Future<void> markLeadAsRead(String leadId);
  Future<void> addNote(String leadId, String noteText, String author);
  Future<void> addFollowUp(String leadId, DateTime dueDate, String note);
  Future<void> updateFollowUp(String leadId, FollowUp updated);
  Future<void> assignLead(String leadId, String? teamMemberId);
  Future<void> mergeLeads(String keepId, String removeId);
  Future<List<MessageTemplate>> getMessageTemplates();
  Stream<Lead> get incomingLeadStream;
  void simulateIncomingLead();
}

abstract class NotificationRepository {
  Future<List<AppNotificationItem>> getNotifications();
  Future<void> markAsRead(String notificationId);
}

abstract class AnalyticsRepository {
  Future<List<CampaignStats>> getCampaignStats();
  Future<FunnelStats> getFunnelStats({LeadSource? source});
  Future<Map<String, int>> getWeeklyTargets();
}

abstract class TeamRepository {
  Future<List<TeamMember>> getTeamMembers();
}

abstract class VisitRepository {
  Future<List<Visit>> getTodaysVisits();
}
