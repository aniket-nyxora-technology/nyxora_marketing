import 'dart:async';
import '../models/lead_models.dart';
import 'lead_repository.dart';

class MockLeadRepository implements LeadRepository, NotificationRepository, AnalyticsRepository, TeamRepository, VisitRepository {
  final List<Lead> _leads = List.generate(45, (index) {
    final sources = [LeadSource.meta, LeadSource.indiamart, LeadSource.justdial, LeadSource.website, LeadSource.manual];
    final statuses = [LeadStatus.New, LeadStatus.Contacted, LeadStatus.Qualified, LeadStatus.Proposal, LeadStatus.Won, LeadStatus.Lost];
    final campaigns = [
      'Diwali B2B Software Promo',
      'Bulk Textile Machinery',
      'Fleet Tracking Services',
      'SaaS ERP Enterprise',
      'Instagram Reels B2C Lead Form',
      'Industrial Valves Direct',
      'Local Classifieds Delhi NCR',
      'Google Search SEM Brand',
    ];
    final names = [
      'Rajesh Sharma', 'Priya Patel', 'Amit Kumar', 'Sneha Gupta', 'Vikram Singh',
      'Ananya Roy', 'Rahul Verma', 'Neha Joshi', 'Karan Mehta', 'Pooja Iyer',
      'Suresh Nair', 'Divya Pillai', 'Manoj Kumar', 'Sunita Rao', 'Kunal Shah',
    ];

    final source = sources[index % sources.length];
    // Ensure at least 8 leads are dormant (15+ days old, status New/Contacted)
    final status = (index < 8) ? (index.isEven ? LeadStatus.New : LeadStatus.Contacted) : statuses[index % statuses.length];
    final campaign = campaigns[index % campaigns.length];
    final name = '${names[index % names.length]} ${index + 1}';
    final createdAt = (index < 8)
        ? DateTime.now().subtract(Duration(days: 16 + index))
        : DateTime.now().subtract(Duration(days: index % 30, hours: (index * 4) % 24));
    final lastActivityAt = (index < 8) ? createdAt : createdAt.add(const Duration(hours: 2));
    final dealValue = (index % 5 != 0) ? 25000.0 + ((index * 37500) % 475000) : null;
    final phone = (index == 1) ? '+91 98765 43210' : ((index == 2) ? '+91 98765 43210' : '+91 9${(800000000 + index * 123456) % 999999999}');
    final assignedTo = 'team_${(index % 4) + 1}';

    return Lead(
      id: 'lead_${index + 1}',
      name: name,
      phone: phone,
      email: '${name.toLowerCase().replaceAll(' ', '.')}${index + 1}@example.in',
      source: source,
      campaign: campaign,
      adSet: 'AdSet ${(index % 4) + 1}',
      ad: 'Creative ${(index % 3) + 1}',
      formAnswers: {'Budget': '\u20B9${50000 + (index * 10000) % 200000}/mo', 'Company Size': '${(index % 3 + 1) * 15} employees'},
      sourceDetails: {'campaign': campaign, 'source': source.name},
      status: status,
      score: 60 + (index * 7) % 39,
      assignedTo: assignedTo,
      createdAt: createdAt,
      lastActivityAt: lastActivityAt,
      isRead: index % 3 != 0,
      dealValue: dealValue,
      notes: [
        LeadNote(
          id: 'n_${index}_1',
          text: 'Initial inquiry captured automatically.',
          author: 'System',
          createdAt: createdAt,
        ),
      ],
      followUps: index % 4 == 0
          ? [
              FollowUp(
                id: 'fu_${index}_1',
                dueDate: DateTime.now().add(Duration(days: (index % 5) - 2)),
                note: 'Follow up regarding demo and pricing.',
                isCompleted: index % 8 == 0,
              ),
            ]
          : [],
    );
  });

  final List<MessageTemplate> _templates = [
    const MessageTemplate(
      id: 'tpl_1',
      title: 'Welcome',
      body: 'Hi {name}, thank you for your enquiry with Nyxora Marketing. We are excited to help you scale your business!',
      channel: 'WhatsApp',
    ),
    const MessageTemplate(
      id: 'tpl_2',
      title: 'Follow-up reminder',
      body: 'Hi {name}, checking in on your software evaluation. Are you available for a quick demo call today?',
      channel: 'WhatsApp',
    ),
    const MessageTemplate(
      id: 'tpl_3',
      title: 'Festive offer',
      body: 'Special festive discount of 20% on all enterprise plans for {name} and team. Claim today!',
      channel: 'SMS',
    ),
    const MessageTemplate(
      id: 'tpl_4',
      title: 'Brochure',
      body: 'Hi {name}, here is our latest product catalog and pricing sheet: https://nyxora.in/catalog.pdf',
      channel: 'WhatsApp',
    ),
  ];

  final List<AppNotificationItem> _notifications = [
    AppNotificationItem(
      id: 'notif_1',
      title: 'New High Intent Lead',
      body: 'Rajesh Sharma submitted an inquiry via Instagram ad.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      isRead: false,
      type: 'lead',
    ),
    AppNotificationItem(
      id: 'notif_2',
      title: 'Follow-up Due',
      body: 'Follow up with Priya Patel scheduled for today.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      isRead: true,
      type: 'followup',
    ),
  ];

  final StreamController<Lead> _leadStreamController = StreamController<Lead>.broadcast();

  @override
  Stream<Lead> get incomingLeadStream => _leadStreamController.stream;

  @override
  void simulateIncomingLead() {
    final timestamp = DateTime.now();
    final newLead = Lead(
      id: 'sim_${timestamp.millisecondsSinceEpoch}',
      name: 'Rahul Verma',
      phone: '+91 98112 33445',
      email: 'rahul.verma@nyxora.in',
      source: LeadSource.meta,
      campaign: 'Diwali B2B Software Promo',
      adSet: 'Tech Founders Bangalore',
      ad: 'Video Ad v2',
      formAnswers: {'Budget': '\u20B91,50,000/mo', 'Team Size': '25+'},
      sourceDetails: {
        'campaign': 'Diwali B2B Software Promo',
        'adSet': 'Tech Founders Bangalore',
        'ad': 'Video Ad v2',
      },
      status: LeadStatus.New,
      score: 91,
      assignedTo: 'team_1',
      createdAt: timestamp,
      lastActivityAt: timestamp,
      isRead: false,
      dealValue: 250000.0,
      notes: [LeadNote(id: 'note_sim_${timestamp.millisecondsSinceEpoch}', text: 'Auto-captured via Meta Lead Ads integration.', author: 'System', createdAt: timestamp)],
      followUps: [],
    );

    _leads.insert(0, newLead);
    _notifications.insert(
      0,
      AppNotificationItem(
        id: 'notif_sim_${timestamp.millisecondsSinceEpoch}',
        title: 'New Meta Lead',
        body: 'Rahul Verma submitted Diwali B2B Software Promo lead form.',
        timestamp: timestamp,
        isRead: false,
        type: 'lead',
      ),
    );

    _leadStreamController.add(newLead);
  }

  @override
  Future<List<Lead>> getLeads() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_leads);
  }

  @override
  Future<Lead> getLeadById(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _leads.firstWhere(
      (l) => l.id == id,
      orElse: () => _leads.first,
    );
  }

  @override
  Future<void> updateLeadStatus(String leadId, LeadStatus newStatus) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _leads.indexWhere((l) => l.id == leadId);
    if (index != -1) {
      final old = _leads[index];
      _leads[index] = old.copyWith(status: newStatus);
    }
  }

  @override
  Future<void> markLeadAsRead(String leadId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final index = _leads.indexWhere((l) => l.id == leadId);
    if (index != -1) {
      final old = _leads[index];
      _leads[index] = old.copyWith(isRead: true);
    }
  }

  @override
  Future<void> addNote(String leadId, String noteText, String author) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _leads.indexWhere((l) => l.id == leadId);
    if (index != -1) {
      final old = _leads[index];
      final newNotes = List<LeadNote>.from(old.notes)
        ..add(
          LeadNote(
            id: 'note_${DateTime.now().millisecondsSinceEpoch}',
            text: noteText,
            author: author,
            createdAt: DateTime.now(),
          ),
        );
      _leads[index] = old.copyWith(notes: newNotes);
    }
  }

  @override
  Future<void> addFollowUp(String leadId, DateTime dueDate, String note) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _leads.indexWhere((l) => l.id == leadId);
    if (index != -1) {
      final old = _leads[index];
      final newFollowUps = List<FollowUp>.from(old.followUps)
        ..add(
          FollowUp(
            id: 'fu_${DateTime.now().millisecondsSinceEpoch}',
            dueDate: dueDate,
            note: note,
          ),
        );
      _leads[index] = old.copyWith(followUps: newFollowUps);
    }
  }

  @override
  Future<void> updateFollowUp(String leadId, FollowUp updated) async {
    final index = _leads.indexWhere((l) => l.id == leadId);
    if (index == -1) return;
    final lead = _leads[index];
    final updatedList = lead.followUps
        .map((f) => f.id == updated.id ? updated : f)
        .toList();
    _leads[index] = lead.copyWith(followUps: updatedList);
  }

  @override
  Future<void> assignLead(String leadId, String? teamMemberId) async {
    final index = _leads.indexWhere((l) => l.id == leadId);
    if (index == -1) return;
    _leads[index] = _leads[index].copyWith(
      assignedTo: teamMemberId,
      clearAssignedTo: teamMemberId == null,
    );
  }

  @override
  Future<void> mergeLeads(String keepId, String removeId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final keepIndex = _leads.indexWhere((l) => l.id == keepId);
    final removeIndex = _leads.indexWhere((l) => l.id == removeId);
    if (keepIndex != -1 && removeIndex != -1) {
      final keep = _leads[keepIndex];
      final remove = _leads[removeIndex];
      final mergedNotes = [...keep.notes, ...remove.notes];
      final mergedFollowUps = [...keep.followUps, ...remove.followUps];
      _leads[keepIndex] = keep.copyWith(
        notes: mergedNotes,
        followUps: mergedFollowUps,
      );
      _leads.removeAt(removeIndex);
    }
  }

  @override
  Future<List<MessageTemplate>> getMessageTemplates() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return List.from(_templates);
  }

  @override
  Future<List<AppNotificationItem>> getNotifications() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.from(_notifications);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      final old = _notifications[index];
      _notifications[index] = AppNotificationItem(
        id: old.id,
        title: old.title,
        body: old.body,
        timestamp: old.timestamp,
        isRead: true,
        type: old.type,
      );
    }
  }

  @override
  Future<List<CampaignStats>> getCampaignStats() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [
      const CampaignStats(
        campaignName: 'Diwali B2B Software Promo',
        source: LeadSource.meta,
        leadsCount: 22,
        adSpend: 35000.0,
        cpl: 1590.9,
        roas: 4.8,
      ),
      const CampaignStats(
        campaignName: 'Bulk Textile Machinery',
        source: LeadSource.indiamart,
        leadsCount: 18,
        adSpend: 22000.0,
        cpl: 1222.2,
        roas: 4.2,
      ),
      const CampaignStats(
        campaignName: 'Fleet Tracking Services',
        source: LeadSource.justdial,
        leadsCount: 15,
        adSpend: 18000.0,
        cpl: 1200.0,
        roas: 3.9,
      ),
      const CampaignStats(
        campaignName: 'SaaS ERP Enterprise',
        source: LeadSource.website,
        leadsCount: 12,
        adSpend: 30000.0,
        cpl: 2500.0,
        roas: 5.1,
      ),
      const CampaignStats(
        campaignName: 'Instagram Reels B2C Lead Form',
        source: LeadSource.meta,
        leadsCount: 28,
        adSpend: 25000.0,
        cpl: 892.8,
        roas: 3.5,
      ),
      const CampaignStats(
        campaignName: 'Industrial Valves Direct',
        source: LeadSource.indiamart,
        leadsCount: 14,
        adSpend: 16000.0,
        cpl: 1142.8,
        roas: 4.0,
      ),
      const CampaignStats(
        campaignName: 'Local Classifieds Delhi NCR',
        source: LeadSource.justdial,
        leadsCount: 10,
        adSpend: 12000.0,
        cpl: 1200.0,
        roas: 2.8,
      ),
      const CampaignStats(
        campaignName: 'Google Search SEM Brand',
        source: LeadSource.website,
        leadsCount: 20,
        adSpend: 40000.0,
        cpl: 2000.0,
        roas: 4.6,
      ),
    ];
  }

  @override
  Future<FunnelStats> getFunnelStats({LeadSource? source}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final filtered = source == null ? _leads : _leads.where((l) => l.source == source).toList();
    final leads = filtered.length;
    final qualified = filtered.where((l) => l.status == LeadStatus.Qualified || l.status == LeadStatus.Proposal || l.status == LeadStatus.Won).length;
    final won = filtered.where((l) => l.status == LeadStatus.Won).length;

    int impressions;
    int clicks;
    switch (source) {
      case LeadSource.meta:
        impressions = 45000;
        clicks = 3200;
      case LeadSource.indiamart:
        impressions = 25000;
        clicks = 1800;
      case LeadSource.justdial:
        impressions = 15000;
        clicks = 950;
      case LeadSource.website:
        impressions = 30000;
        clicks = 2100;
      case LeadSource.manual:
        impressions = 5000;
        clicks = 300;
      case null:
        impressions = 120000;
        clicks = 8350;
    }

    return FunnelStats(
      impressions: impressions,
      clicks: clicks,
      leads: leads > 0 ? leads : 12,
      qualified: qualified > 0 ? qualified : 6,
      won: won > 0 ? won : 2,
    );
  }

  @override
  Future<Map<String, int>> getWeeklyTargets() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return {
      'team_1': 5,
      'team_2': 4,
      'team_3': 6,
      'team_4': 4,
    };
  }

  @override
  Future<List<TeamMember>> getTeamMembers() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [
      const TeamMember(
        id: 'team_1',
        name: 'Rahul Varma',
        role: 'Marketing Lead',
        email: 'rahul.varma@nyxora.in',
      ),
      const TeamMember(
        id: 'team_2',
        name: 'Anita Roy',
        role: 'Campaign Manager',
        email: 'anita.roy@nyxora.in',
      ),
      const TeamMember(
        id: 'team_3',
        name: 'Suresh Kumar',
        role: 'Sales Executive',
        email: 'suresh.kumar@nyxora.in',
      ),
      const TeamMember(
        id: 'team_4',
        name: 'Pooja Sharma',
        role: 'Senior Account Manager',
        email: 'pooja.sharma@nyxora.in',
      ),
    ];
  }

  @override
  Future<List<Visit>> getTodaysVisits() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return [
      Visit(
        id: 'v_1',
        clientName: 'Apex Textiles Ltd',
        area: 'Surat Industrial Zone',
        address: 'Plot 42, GIDC Phase 2, Surat, Gujarat',
        time: '10:30 AM',
        status: VisitStatus.planned,
      ),
      Visit(
        id: 'v_2',
        clientName: 'Metro Logistics Hub',
        area: 'Okhla Phase 1',
        address: 'B-12, Okhla Industrial Area, New Delhi',
        time: '01:00 PM',
        status: VisitStatus.planned,
      ),
      Visit(
        id: 'v_3',
        clientName: 'Silicon Tech Park',
        area: 'Whitefield',
        address: 'EPIP Zone, Whitefield, Bengaluru, Karnataka',
        time: '04:00 PM',
        status: VisitStatus.planned,
      ),
    ];
  }
}
