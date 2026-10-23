import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../repositories/mock_lead_repository.dart';
import '../state/lead_state.dart';
import '../utils/lead_status_helper.dart';
import '../widgets/lead_card.dart';
import '../widgets/lead_filter_sheet.dart';
import '../widgets/lead_widgets.dart';
import 'follow_ups_screen.dart';
import 'lead_detail_screen.dart';
import 'lead_sources_screen.dart';
import 'notification_center_screen.dart';
import '../widgets/lead_action_sheets.dart';
import 'pipeline_screen.dart';
import 'lead_dashboard_screen.dart';
import 'roas_cpl_screen.dart';
import 'conversion_funnel_screen.dart';
import 'sales_leaderboard_screen.dart';
import 'broadcast_messenger_screen.dart';
import 'dormant_leads_screen.dart';
import 'visit_planner_screen.dart';
import 'reports_screen.dart';
import 'weekly_summary_screen.dart';
import 'auto_assign_rules_screen.dart';
import 'automation_rules_screen.dart';

class LeadInboxScreen extends StatefulWidget {
  const LeadInboxScreen({super.key});

  @override
  State<LeadInboxScreen> createState() => _LeadInboxScreenState();
}

class _LeadInboxScreenState extends State<LeadInboxScreen> {
  late final LeadState _leadState;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final mockRepo = MockLeadRepository();
    _leadState = LeadState(
      leadRepository: mockRepo,
      notificationRepository: mockRepo,
      analyticsRepository: mockRepo,
      teamRepository: mockRepo,
      visitRepository: mockRepo,
    );

    _scrollController.addListener(() {
      final position = _scrollController.position;
      if (position.pixels >= position.maxScrollExtent - 200) {
        _leadState.loadMore();
      }
    });

    _leadState.onNewLeadArrived = (newLead) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'New ${LeadStatusHelper.getSourceLabel(newLead.source)} lead: '
                '${newLead.name}, ${newLead.campaign ?? "Incoming"}',
          ),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'View',
            onPressed: () => _openLead(newLead),
          ),
        ),
      );
    };
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _leadState.dispose();
    super.dispose();
  }

  void _openLead(Lead lead) {
    if (!lead.isRead) _leadState.markAsRead(lead.id);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LeadDetailScreen(lead: lead, leadState: _leadState),
      ),
    );
  }

  void _clearEverything() {
    _searchController.clear();
    _leadState.setSearchQuery('');
    _leadState.clearAllFilters();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _leadState,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final filtered = _leadState.filteredLeads;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Leads Inbox'),
            backgroundColor: scheme.primary,
            foregroundColor: scheme.onPrimary,
            actions: [
              IconButton(
                tooltip: 'Notifications',
                icon: Badge(
                  isLabelVisible: _leadState.unreadNotificationCount > 0,
                  label: Text('${_leadState.unreadNotificationCount}'),
                  child: const Icon(Icons.notifications_outlined),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NotificationCenterScreen(leadState: _leadState),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Follow-ups',
                icon: Badge(
                  isLabelVisible: _leadState.dueFollowUpCount > 0,
                  label: Text('${_leadState.dueFollowUpCount}'),
                  child: const Icon(Icons.event_note_outlined),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FollowUpsScreen(leadState: _leadState),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Pipeline',
                icon: const Icon(Icons.view_kanban_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PipelineScreen(leadState: _leadState),
                    ),
                  );
                },
              ),
              PopupMenuButton<String>(
                tooltip: 'More',
                onSelected: (value) {
                  if (value == 'sources') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LeadSourcesScreen()),
                    );
                  } else if (value == 'dashboard') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LeadDashboardScreen(leadState: _leadState)),
                    );
                  } else if (value == 'roascpl') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => RoasCplScreen(leadState: _leadState)),
                    );
                  } else if (value == 'funnel') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ConversionFunnelScreen(leadState: _leadState)),
                    );
                  } else if (value == 'leaderboard') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SalesLeaderboardScreen(leadState: _leadState)),
                    );
                  } else if (value == 'broadcast') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => BroadcastMessengerScreen(leadState: _leadState)),
                    );
                  } else if (value == 'dormant') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DormantLeadsScreen(leadState: _leadState)),
                    );
                  } else if (value == 'visits') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => VisitPlannerScreen(leadState: _leadState)),
                    );
                  } else if (value == 'reports') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ReportsScreen(leadState: _leadState)),
                    );
                  } else if (value == 'weekly') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => WeeklySummaryScreen(leadState: _leadState)),
                    );
                  } else if (value == 'autoassign') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AutoAssignRulesScreen(leadState: _leadState)),
                    );
                  } else if (value == 'automation') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AutomationRulesScreen(leadState: _leadState)),
                    );
                  } else if (value == 'simulate') {
                    _leadState.simulateIncomingLead();
                  }
                },
                itemBuilder: (context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem(value: 'sources', child: Text('Lead Sources Hub')),
                  const PopupMenuItem(value: 'dashboard', child: Text('Dashboard')),
                  const PopupMenuItem(value: 'roascpl', child: Text('ROAS & CPL')),
                  const PopupMenuItem(value: 'funnel', child: Text('Conversion funnel')),
                  const PopupMenuItem(value: 'leaderboard', child: Text('Leaderboard')),
                  const PopupMenuItem(value: 'broadcast', child: Text('Broadcast')),
                  const PopupMenuItem(value: 'dormant', child: Text('Dormant leads')),
                  const PopupMenuItem(value: 'visits', child: Text('Visit planner')),
                  const PopupMenuItem(value: 'reports', child: Text('Reports')),
                  const PopupMenuItem(value: 'weekly', child: Text('Weekly summary')),
                  const PopupMenuItem(value: 'autoassign', child: Text('Auto-assign rules')),
                  const PopupMenuItem(value: 'automation', child: Text('Automation rules')),
                  if (kDebugMode)
                    const PopupMenuItem(
                      value: 'simulate',
                      child: Text('Simulate incoming lead (debug)'),
                    ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              if (_leadState.isOffline) const OfflineBanner(),
              _buildSearch(),
              _buildSourceChips(),
              _buildStatusChips(scheme),
              _buildToolbar(filtered.length, scheme),
              Expanded(child: _buildContent(filtered, scheme)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => _leadState.setSearchQuery(val),
        decoration: InputDecoration(
          hintText: 'Search by name, phone, email, campaign...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              _leadState.setSearchQuery('');
            },
          )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildSourceChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          FilterChip(
            label: const Text('All Sources'),
            selected: _leadState.selectedSource == null,
            onSelected: (_) => _leadState.setSourceFilter(null),
          ),
          const SizedBox(width: 8),
          for (final source in LeadSource.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                avatar: Icon(
                  LeadStatusHelper.getSourceIcon(source),
                  size: 14,
                  color: LeadStatusHelper.getSourceColor(source),
                ),
                label: Text(LeadStatusHelper.getSourceLabel(source)),
                selected: _leadState.selectedSource == source,
                onSelected: (selected) => _leadState.setSourceFilter(selected ? source : null),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusChips(ColorScheme scheme) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: Row(
        children: [
          FilterChip(
            label: const Text('All Status'),
            selected: _leadState.selectedStatus == null,
            onSelected: (_) => _leadState.setStatusFilter(null),
          ),
          const SizedBox(width: 8),
          for (final status in LeadStatus.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                avatar: Icon(
                  Icons.circle,
                  size: 10,
                  color: LeadStatusHelper.getStatusColor(status, scheme),
                ),
                label: Text(LeadStatusHelper.getStatusLabel(status)),
                selected: _leadState.selectedStatus == status,
                onSelected: (selected) => _leadState.setStatusFilter(selected ? status : null),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildToolbar(int count, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$count lead${count == 1 ? '' : 's'}',
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ),
          TextButton.icon(
            onPressed: () => showLeadFilterSheet(context, leadState: _leadState),
            icon: Badge(
              isLabelVisible: _leadState.advancedFilterCount > 0,
              label: Text('${_leadState.advancedFilterCount}'),
              child: const Icon(Icons.tune, size: 18),
            ),
            label: const Text('Filters'),
          ),
          PopupMenuButton<LeadSort>(
            tooltip: 'Sort',
            initialValue: _leadState.sort,
            onSelected: _leadState.setSort,
            itemBuilder: (context) => <PopupMenuEntry<LeadSort>>[
              for (final option in LeadSort.values)
                PopupMenuItem<LeadSort>(value: option, child: Text(option.label)),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sort, size: 18),
                  const SizedBox(width: 4),
                  Text(_leadState.sort.label, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(List<Lead> filtered, ColorScheme scheme) {
    if (_leadState.isLoading) {
      return ListView.builder(
        itemCount: 6,
        itemBuilder: (context, index) => const ShimmerSkeletonItem(),
      );
    }
    if (_leadState.errorMessage != null) {
      return ErrorRetryCard(
        errorMessage: _leadState.errorMessage!,
        onRetry: () => _leadState.loadData(),
      );
    }
    if (filtered.isEmpty) {
      final noLeadsAtAll = _leadState.leads.isEmpty;
      return EmptyStateWidget(
        title: noLeadsAtAll ? 'No leads yet' : 'No matching leads',
        message: noLeadsAtAll
            ? 'Publish a campaign and leads will appear here automatically.'
            : 'Try changing the search or the filters.',
        actionLabel: noLeadsAtAll ? 'Reload' : 'Clear filters',
        onAction: () {
          if (noLeadsAtAll) {
            _leadState.loadData();
          } else {
            _clearEverything();
          }
        },
      );
    }

    final visible = _leadState.pageOf(filtered);
    return RefreshIndicator(
      onRefresh: _leadState.refresh,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        itemCount: visible.length + 1,
        itemBuilder: (context, index) {
          if (index == visible.length) {
            return _buildFooter(filtered.length - visible.length, scheme);
          }
          final lead = visible[index];
          return LeadCard(
            lead: lead,
            assigneeName: _leadState.teamMemberName(lead.assignedTo),
            onTap: () => _openLead(lead),
            onAction: (action) => handleLeadAction(context, _leadState, lead, action),
          );
        },
      ),
    );
  }

  Widget _buildFooter(int remaining, ColorScheme scheme) {
    if (_leadState.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }
    if (remaining > 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: TextButton(
            onPressed: () => _leadState.loadMore(),
            child: Text('Load more ($remaining remaining)'),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Text(
          'You have reached the end',
          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
