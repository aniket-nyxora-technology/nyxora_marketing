// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../repositories/lead_repository.dart';
import '../utils/lead_status_helper.dart';

class LeadState extends ChangeNotifier {
  final LeadRepository _leadRepository;
  final NotificationRepository _notificationRepository;
  final AnalyticsRepository _analyticsRepository;
  final TeamRepository _teamRepository;
  final VisitRepository _visitRepository;

  StreamSubscription<Lead>? _leadSubscription;
  Function(Lead)? onNewLeadArrived;

  LeadState({
    required LeadRepository leadRepository,
    required NotificationRepository notificationRepository,
    required AnalyticsRepository analyticsRepository,
    required TeamRepository teamRepository,
    required VisitRepository visitRepository,
  })  : _leadRepository = leadRepository,
        _notificationRepository = notificationRepository,
        _analyticsRepository = analyticsRepository,
        _teamRepository = teamRepository,
        _visitRepository = visitRepository {
    _initStream();
    loadData();
  }

  void _initStream() {
    _leadSubscription = _leadRepository.incomingLeadStream.listen((newLead) {
      _leads.insert(0, newLead);
      notifyListeners();
      if (onNewLeadArrived != null) {
        onNewLeadArrived!(newLead);
      }
    });
  }

  @override
  void dispose() {
    _leadSubscription?.cancel();
    super.dispose();
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isOffline = false;
  bool get isOffline => _isOffline;

  List<Lead> _leads = [];
  List<Lead> get leads => _leads;

  Lead? leadById(String id) {
    try {
      return _leads.firstWhere((l) => l.id == id);
    } catch (_) {
      return null;
    }
  }

  String teamMemberName(String? id) {
    if (id == null || id.isEmpty) return 'Unassigned';
    try {
      final member = _teamMembers.firstWhere((m) => m.id == id);
      return member.name;
    } catch (_) {
      return 'Unknown';
    }
  }

  List<AppNotificationItem> _notifications = [];
  List<AppNotificationItem> get notifications => _notifications;

  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

  int get dueFollowUpCount => _leads
      .expand((l) => l.followUps)
      .where((f) => !f.isCompleted && f.dueDate.isBefore(DateTime.now()))
      .length;

  static const Duration untouchedThreshold = Duration(hours: 24);

  List<LeadFollowUp> get allFollowUps {
    final list = <LeadFollowUp>[];
    for (final lead in _leads) {
      for (final fu in lead.followUps) {
        list.add(LeadFollowUp(lead: lead, followUp: fu));
      }
    }
    return list;
  }

  List<Lead> get untouchedLeads {
    final now = DateTime.now();
    return _leads.where((lead) {
      if (lead.status != LeadStatus.New && lead.status != LeadStatus.Contacted) return false;
      final lastAction = lead.lastActivityAt ?? lead.createdAt;
      return now.difference(lastAction) >= untouchedThreshold;
    }).toList();
  }

  List<Lead> get dormantLeads {
    final now = DateTime.now();
    return _leads.where((lead) {
      if (lead.status == LeadStatus.Won || lead.status == LeadStatus.Lost) return false;
      final lastAction = lead.lastActivityAt ?? lead.createdAt;
      return now.difference(lastAction).inDays >= 14;
    }).toList();
  }

  List<CampaignStats> _campaignStats = [];
  List<CampaignStats> get campaignStats => _campaignStats;

  List<TeamMember> _teamMembers = [];
  List<TeamMember> get teamMembers => _teamMembers;

  LeadSource? _selectedSource;
  LeadSource? get selectedSource => _selectedSource;

  LeadStatus? _selectedStatus;
  LeadStatus? get selectedStatus => _selectedStatus;

  static const String unassignedId = '__unassigned__';
  String? _selectedAssignee;
  String? get selectedAssignee => _selectedAssignee;

  DateTimeRange? _dateRange;
  DateTimeRange? get dateRange => _dateRange;

  LeadSort _sort = LeadSort.newest;
  LeadSort get sort => _sort;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  int get advancedFilterCount =>
      (_selectedStatus != null ? 1 : 0) +
      (_selectedSource != null ? 1 : 0) +
      (_selectedAssignee != null ? 1 : 0) +
      (_dateRange != null ? 1 : 0);

  List<String> get assigneeOptions => _teamMembers.map((m) => m.id).toList();

  // Step 8 In-memory settings for Auto-Assign & Automation
  String assignMode = 'Round robin';
  final Map<String, bool> memberReceivesLeads = {
    'team_1': true,
    'team_2': true,
    'team_3': true,
    'team_4': true,
  };
  final Map<String, List<String>> memberCities = {
    'team_1': ['Bangalore', 'Mumbai'],
    'team_2': ['Delhi', 'Noida'],
    'team_3': ['Chennai', 'Hyderabad'],
    'team_4': ['Pune', 'Ahmedabad'],
  };

  final List<AutomationRule> automationRules = [
    AutomationRule(
      id: 'ar_1',
      triggerSource: 'Meta',
      condition: 'City: Bangalore',
      action: 'Assign to Rahul Varma',
      isEnabled: true,
    ),
    AutomationRule(
      id: 'ar_2',
      triggerSource: 'IndiaMART',
      condition: 'Source: IndiaMART',
      action: 'Send WhatsApp Welcome',
      isEnabled: false,
    ),
  ];

  void setAssignMode(String mode) {
    assignMode = mode;
    notifyListeners();
  }

  void setMemberReceivesLeads(String memberId, bool val) {
    memberReceivesLeads[memberId] = val;
    notifyListeners();
  }

  void updateMemberCities(String memberId, List<String> cities) {
    memberCities[memberId] = cities;
    notifyListeners();
  }

  void addAutomationRule(AutomationRule rule) {
    automationRules.add(rule);
    notifyListeners();
  }

  void toggleAutomationRule(String id) {
    final rule = automationRules.firstWhere((r) => r.id == id);
    rule.isEnabled = !rule.isEnabled;
    notifyListeners();
  }

  // Step 6A Dashboard Computed Getters
  int get totalLeads => _leads.length;

  int get todaysLeads {
    final now = DateTime.now();
    return _leads.where((l) =>
        l.createdAt.year == now.year &&
        l.createdAt.month == now.month &&
        l.createdAt.day == now.day).length;
  }

  double get conversionRate {
    if (_leads.isEmpty) return 0.0;
    final won = _leads.where((l) => l.status == LeadStatus.Won).length;
    return won / _leads.length;
  }

  double get openPipelineValue {
    return _leads
        .where((l) => l.status != LeadStatus.Won && l.status != LeadStatus.Lost)
        .fold(0.0, (sum, l) => sum + (l.dealValue ?? 0.0));
  }

  Map<LeadSource, int> get leadsPerSource {
    final map = <LeadSource, int>{};
    for (final s in LeadSource.values) {
      map[s] = _leads.where((l) => l.source == s).length;
    }
    return map;
  }

  Map<String, int> get leadsPerCampaign {
    final map = <String, int>{};
    for (final l in _leads) {
      final c = l.campaign ?? 'Direct / Organic';
      map[c] = (map[c] ?? 0) + 1;
    }
    return map;
  }

  Map<DateTime, int> leadsPerDay(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final map = <DateTime, int>{};
    for (int i = days - 1; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      map[d] = 0;
    }
    for (final l in _leads) {
      final d = DateTime(l.createdAt.year, l.createdAt.month, l.createdAt.day);
      if (map.containsKey(d)) {
        map[d] = map[d]! + 1;
      }
    }
    return map;
  }

  // Step 6B Analytics Getters
  Future<FunnelStats> getFunnelStats({LeadSource? source}) {
    return _analyticsRepository.getFunnelStats(source: source);
  }

  Future<List<TeamStats>> getTeamStats() async {
    final members = _teamMembers;
    final targets = await _analyticsRepository.getWeeklyTargets();
    final list = <TeamStats>[];

    for (final member in members) {
      final memberLeads = _leads.where((l) => l.assignedTo == member.id).toList();
      final leadsHandled = memberLeads.length;
      final won = memberLeads.where((l) => l.status == LeadStatus.Won).length;
      final conversionRate = leadsHandled > 0 ? won / leadsHandled : 0.0;
      final target = targets[member.id] ?? 5;
      final weeklyWon = won > target ? target : (won > 0 ? won : (memberLeads.isNotEmpty ? 1 : 0));

      list.add(
        TeamStats(
          member: member,
          leadsHandled: leadsHandled,
          won: won,
          conversionRate: conversionRate,
          weeklyWonTarget: target,
          weeklyWon: weeklyWon,
        ),
      );
    }

    list.sort((a, b) {
      if (b.won != a.won) return b.won.compareTo(a.won);
      return b.leadsHandled.compareTo(a.leadsHandled);
    });

    return list;
  }

  // Step 7 Methods
  Future<List<MessageTemplate>> getMessageTemplates() {
    return _leadRepository.getMessageTemplates();
  }

  Future<List<Visit>> getTodaysVisits() {
    return _visitRepository.getTodaysVisits();
  }

  // Duplicate detection & merging
  final Set<String> _ignoredDuplicates = <String>{};

  List<Lead> duplicatesOf(String leadId) {
    final lead = leadById(leadId);
    if (lead == null || lead.phone == null || lead.phone!.isEmpty) return [];
    return _leads.where((l) {
      if (l.id == leadId) return false;
      if (l.phone == null || l.phone != lead.phone) return false;
      final pairKey = '${lead.id}_${l.id}';
      final reverseKey = '${l.id}_${lead.id}';
      if (_ignoredDuplicates.contains(pairKey) || _ignoredDuplicates.contains(reverseKey)) {
        return false;
      }
      return true;
    }).toList();
  }

  void ignoreDuplicate(String leadId, String otherId) {
    _ignoredDuplicates.add('${leadId}_$otherId');
    notifyListeners();
  }

  Future<bool> mergeLeads(String keepId, String removeId) async {
    try {
      await _leadRepository.mergeLeads(keepId, removeId);
      _leads = List<Lead>.of(await _leadRepository.getLeads());
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('mergeLeads failed: $e');
      return false;
    }
  }

  List<Lead> get filteredLeads {
    final list = _leads.where((lead) {
      final matchesSource = _selectedSource == null || lead.source == _selectedSource;
      final matchesStatus = _selectedStatus == null || lead.status == _selectedStatus;

      bool matchesAssignee = true;
      if (_selectedAssignee != null) {
        if (_selectedAssignee == unassignedId) {
          matchesAssignee = lead.assignedTo == null || lead.assignedTo!.isEmpty;
        } else {
          matchesAssignee = lead.assignedTo == _selectedAssignee;
        }
      }

      bool matchesDate = true;
      if (_dateRange != null) {
        final leadDate = DateTime(lead.createdAt.year, lead.createdAt.month, lead.createdAt.day);
        final start = DateTime(_dateRange!.start.year, _dateRange!.start.month, _dateRange!.start.day);
        final end = DateTime(_dateRange!.end.year, _dateRange!.end.month, _dateRange!.end.day);
        matchesDate = !leadDate.isBefore(start) && !leadDate.isAfter(end);
      }

      final query = _searchQuery.toLowerCase();
      final matchesQuery = query.isEmpty ||
          lead.name.toLowerCase().contains(query) ||
          (lead.phone != null && lead.phone!.contains(query)) ||
          (lead.email != null && lead.email!.toLowerCase().contains(query)) ||
          (lead.campaign != null && lead.campaign!.toLowerCase().contains(query));
      return matchesSource && matchesStatus && matchesAssignee && matchesDate && matchesQuery;
    }).toList();

    list.sort((a, b) {
      switch (_sort) {
        case LeadSort.newest:
          return b.createdAt.compareTo(a.createdAt);
        case LeadSort.oldest:
          return a.createdAt.compareTo(b.createdAt);
        case LeadSort.highestScore:
          return b.score.compareTo(a.score);
        case LeadSort.lowestScore:
          return a.score.compareTo(b.score);
      }
    });

    return list;
  }

  void setSourceFilter(LeadSource? source) {
    _selectedSource = source;
    notifyListeners();
  }

  void setStatusFilter(LeadStatus? status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void setAssigneeFilter(String? assigneeId) {
    _selectedAssignee = assigneeId;
    notifyListeners();
  }

  void setDateRange(DateTimeRange? range) {
    _dateRange = range;
    notifyListeners();
  }

  void setSort(LeadSort s) {
    _sort = s;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearAdvancedFilters() {
    _selectedStatus = null;
    _selectedAssignee = null;
    _dateRange = null;
    notifyListeners();
  }

  void clearAllFilters() {
    _selectedSource = null;
    _selectedStatus = null;
    _selectedAssignee = null;
    _dateRange = null;
    _searchQuery = '';
    _sort = LeadSort.newest;
    notifyListeners();
  }

  List<Lead> pageOf(List<Lead> leadsList) {
    return leadsList;
  }

  Future<void> loadMore() async {
    if (_isLoadingMore) return;
    _isLoadingMore = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));
    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    await loadData();
  }

  Future<void> loadData({bool simulateError = false, bool simulateOffline = false}) async {
    _isLoading = true;
    _errorMessage = null;
    _isOffline = simulateOffline;
    notifyListeners();

    try {
      if (simulateOffline) {
        throw Exception('No internet connection');
      }
      if (simulateError) {
        throw Exception('Failed to load marketing leads data');
      }

      final results = await Future.wait([
        _leadRepository.getLeads(),
        _notificationRepository.getNotifications(),
        _analyticsRepository.getCampaignStats(),
        _teamRepository.getTeamMembers(),
      ]);

      _leads = results[0] as List<Lead>;
      _notifications = results[1] as List<AppNotificationItem>;
      _campaignStats = results[2] as List<CampaignStats>;
      _teamMembers = results[3] as List<TeamMember>;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Notifications helpers
  // ---------------------------------------------------------------------------

  Future<void> markAllNotificationsRead() async {
    for (var i = 0; i < _notifications.length; i++) {
      final n = _notifications[i];
      if (!n.isRead) {
        await _notificationRepository.markAsRead(n.id);
        _notifications[i] = AppNotificationItem(
          id: n.id,
          title: n.title,
          body: n.body,
          timestamp: n.timestamp,
          isRead: true,
          type: n.type,
        );
      }
    }
    notifyListeners();
  }

  Future<void> dismissNotification(String notificationId) async {
    _notifications.removeWhere((n) => n.id == notificationId);
    notifyListeners();
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _notificationRepository.markAsRead(notificationId);
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      final n = _notifications[index];
      _notifications[index] = AppNotificationItem(
        id: n.id,
        title: n.title,
        body: n.body,
        timestamp: n.timestamp,
        isRead: true,
        type: n.type,
      );
      notifyListeners();
    }
  }

  Lead? findLeadForNotification(AppNotificationItem item) {
    for (final lead in _leads) {
      if (item.body.contains(lead.name) || item.title.contains(lead.name)) {
        return lead;
      }
    }
    if (_leads.isNotEmpty) return _leads.first;
    return null;
  }

  // ---------------------------------------------------------------------------
  // Step 4B: status change, assignment, notes
  // ---------------------------------------------------------------------------

  static const String statusChangePrefix = 'Status changed';
  static const String assignmentPrefix = 'Assigned to';
  static const String unassignedNote = 'Unassigned';

  /// Changes the status, logs it on the timeline and optionally adds a note.
  Future<bool> changeStatus(
    String leadId,
    LeadStatus newStatus, {
    String? note,
    required String author,
  }) async {
    final lead = leadById(leadId);
    if (lead == null || lead.status == newStatus) return false;
    try {
      final from = LeadStatusHelper.getStatusLabel(lead.status);
      final to = LeadStatusHelper.getStatusLabel(newStatus);
      await _leadRepository.updateLeadStatus(leadId, newStatus);
      await _leadRepository.addNote(leadId, '$statusChangePrefix: $from to $to', 'System');
      final extra = note?.trim() ?? '';
      if (extra.isNotEmpty) {
        await _leadRepository.addNote(leadId, extra, author);
      }
      _leads = List<Lead>.of(await _leadRepository.getLeads());
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('changeStatus failed: $e');
      return false;
    }
  }

  /// Assigns the lead to a team member, or unassigns it when [teamMemberId] is null.
  Future<bool> assignLead(String leadId, String? teamMemberId) async {
    final lead = leadById(leadId);
    if (lead == null || lead.assignedTo == teamMemberId) return false;
    try {
      await _leadRepository.assignLead(leadId, teamMemberId);
      await _leadRepository.addNote(
        leadId,
        teamMemberId == null
            ? unassignedNote
            : '$assignmentPrefix ${teamMemberName(teamMemberId)}',
        'System',
      );
      _leads = List<Lead>.of(await _leadRepository.getLeads());
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('assignLead failed: $e');
      return false;
    }
  }

  /// Saves a note without putting the whole inbox into an error state on failure.
  Future<bool> saveNote(String leadId, String text, String author) async {
    try {
      await _leadRepository.addNote(leadId, text, author);
      _leads = List<Lead>.of(await _leadRepository.getLeads());
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('saveNote failed: $e');
      return false;
    }
  }

  Future<void> snoozeFollowUp(String leadId, String followUpId, Duration by) async {
    final lead = leadById(leadId);
    if (lead == null) return;
    final fuIndex = lead.followUps.indexWhere((f) => f.id == followUpId);
    if (fuIndex == -1) return;
    final fu = lead.followUps[fuIndex];
    final updated = fu.copyWith(dueDate: fu.dueDate.add(by));
    await _leadRepository.updateFollowUp(leadId, updated);
    _leads = List<Lead>.of(await _leadRepository.getLeads());
    notifyListeners();
  }

  Future<void> completeFollowUp(String leadId, String followUpId) async {
    final lead = leadById(leadId);
    if (lead == null) return;
    final fuIndex = lead.followUps.indexWhere((f) => f.id == followUpId);
    if (fuIndex == -1) return;
    final fu = lead.followUps[fuIndex];
    final updated = fu.copyWith(isCompleted: true);
    await _leadRepository.updateFollowUp(leadId, updated);
    _leads = List<Lead>.of(await _leadRepository.getLeads());
    notifyListeners();
  }

  Future<void> updateStatus(String leadId, LeadStatus newStatus) async {
    await changeStatus(leadId, newStatus, author: 'System');
  }

  Future<void> markAsRead(String leadId) async {
    try {
      await _leadRepository.markLeadAsRead(leadId);
      final index = _leads.indexWhere((l) => l.id == leadId);
      if (index != -1) {
        _leads[index] = _leads[index].copyWith(isRead: true);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> addNoteToLead(String leadId, String noteText, String author) async {
    await saveNote(leadId, noteText, author);
  }

  Future<void> scheduleFollowUp(String leadId, DateTime dueDate, String note) async {
    try {
      await _leadRepository.addFollowUp(leadId, dueDate, note);
      _leads = await _leadRepository.getLeads();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void simulateIncomingLead() {
    _leadRepository.simulateIncomingLead();
  }
}
