// ignore_for_file: constant_identifier_names

enum LeadStatus {
  New,
  Contacted,
  Qualified,
  Proposal,
  Won,
  Lost,
}

enum LeadSource {
  meta,
  indiamart,
  justdial,
  website,
  manual,
}

enum LeadSort {
  newest('Newest'),
  oldest('Oldest'),
  highestScore('Highest score'),
  lowestScore('Lowest score');

  final String label;
  const LeadSort(this.label);
}

class LeadNote {
  final String id;
  final String text;
  final String author;
  final DateTime createdAt;

  const LeadNote({
    required this.id,
    required this.text,
    required this.author,
    required this.createdAt,
  });
}

class FollowUp {
  final String id;
  final DateTime dueDate;
  final String note;
  final bool isCompleted;

  const FollowUp({
    required this.id,
    required this.dueDate,
    required this.note,
    this.isCompleted = false,
  });

  FollowUp copyWith({
    bool? isCompleted,
    String? note,
    DateTime? dueDate,
  }) {
    return FollowUp(
      id: id,
      dueDate: dueDate ?? this.dueDate,
      note: note ?? this.note,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class LeadFollowUp {
  final Lead lead;
  final FollowUp followUp;

  const LeadFollowUp({required this.lead, required this.followUp});
}

class Lead {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final LeadSource source;
  final String? campaign;
  final String? adSet;
  final String? ad;
  final Map<String, dynamic> formAnswers;
  final Map<String, dynamic> sourceDetails;
  final LeadStatus status;
  final int score;
  final String? assignedTo;
  final DateTime createdAt;
  final DateTime? lastActivityAt;
  final bool isRead;
  final List<LeadNote> notes;
  final List<FollowUp> followUps;
  final double? dealValue;

  const Lead({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    required this.source,
    this.campaign,
    this.adSet,
    this.ad,
    this.formAnswers = const {},
    this.sourceDetails = const {},
    required this.status,
    required this.score,
    this.assignedTo,
    required this.createdAt,
    this.lastActivityAt,
    this.isRead = false,
    this.notes = const [],
    this.followUps = const [],
    this.dealValue,
  });

  Lead copyWith({
    bool? isRead,
    LeadStatus? status,
    List<FollowUp>? followUps,
    List<LeadNote>? notes,
    String? assignedTo,
    bool clearAssignedTo = false,
    double? dealValue,
  }) {
    return Lead(
      id: id,
      name: name,
      phone: phone,
      email: email,
      source: source,
      campaign: campaign,
      adSet: adSet,
      ad: ad,
      formAnswers: formAnswers,
      sourceDetails: sourceDetails,
      status: status ?? this.status,
      score: score,
      assignedTo: clearAssignedTo ? null : (assignedTo ?? this.assignedTo),
      createdAt: createdAt,
      lastActivityAt: lastActivityAt,
      isRead: isRead ?? this.isRead,
      notes: notes ?? this.notes,
      followUps: followUps ?? this.followUps,
      dealValue: dealValue ?? this.dealValue,
    );
  }
}

class AppNotificationItem {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;
  final String type;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
    required this.type,
  });
}

class CampaignStats {
  final String campaignName;
  final LeadSource source;
  final int leadsCount;
  final double adSpend;
  final double cpl;
  final double roas;

  const CampaignStats({
    required this.campaignName,
    required this.source,
    required this.leadsCount,
    required this.adSpend,
    required this.cpl,
    required this.roas,
  });
}

class FunnelStats {
  final int impressions;
  final int clicks;
  final int leads;
  final int qualified;
  final int won;

  const FunnelStats({
    required this.impressions,
    required this.clicks,
    required this.leads,
    required this.qualified,
    required this.won,
  });
}

class TeamMember {
  final String id;
  final String name;
  final String role;
  final String email;
  final String? avatarUrl;

  const TeamMember({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    this.avatarUrl,
  });
}

class TeamStats {
  final TeamMember member;
  final int leadsHandled;
  final int won;
  final double conversionRate;
  final int weeklyWonTarget;
  final int weeklyWon;

  const TeamStats({
    required this.member,
    required this.leadsHandled,
    required this.won,
    required this.conversionRate,
    required this.weeklyWonTarget,
    required this.weeklyWon,
  });
}

class MessageTemplate {
  final String id;
  final String title;
  final String body;
  final String channel; // 'WhatsApp' or 'SMS'

  const MessageTemplate({
    required this.id,
    required this.title,
    required this.body,
    required this.channel,
  });
}

enum VisitStatus { planned, done, skipped }

class Visit {
  final String id;
  final String clientName;
  final String area;
  final String address;
  final String time;
  VisitStatus status;

  Visit({
    required this.id,
    required this.clientName,
    required this.area,
    required this.address,
    required this.time,
    this.status = VisitStatus.planned,
  });
}

class AutomationRule {
  final String id;
  final String triggerSource; // 'Meta', 'IndiaMART', 'JustDial', 'Any'
  final String condition;
  final String action;
  bool isEnabled;

  AutomationRule({
    required this.id,
    required this.triggerSource,
    required this.condition,
    required this.action,
    this.isEnabled = true,
  });
}
