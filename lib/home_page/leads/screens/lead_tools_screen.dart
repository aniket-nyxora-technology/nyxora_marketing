import 'package:flutter/material.dart';
import '../state/lead_state.dart';
import '../widgets/lead_widgets.dart';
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
import 'lead_sources_screen.dart';

class LeadToolsScreen extends StatelessWidget {
  final LeadState leadState;

  const LeadToolsScreen({super.key, required this.leadState});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final tools = [
      _ToolItem('Dashboard', 'Analytics & KPI overview', Icons.dashboard, (ctx) => LeadDashboardScreen(leadState: leadState)),
      _ToolItem('ROAS & CPL', 'Campaign ad spend and returns', Icons.analytics, (ctx) => RoasCplScreen(leadState: leadState)),
      _ToolItem('Conversion Funnel', 'Stage progression & drop-off insights', Icons.filter_alt, (ctx) => ConversionFunnelScreen(leadState: leadState)),
      _ToolItem('Sales Leaderboard', 'Team rankings & weekly targets', Icons.leaderboard, (ctx) => SalesLeaderboardScreen(leadState: leadState)),
      _ToolItem('Broadcast', 'WhatsApp & SMS targeted messaging', Icons.campaign, (ctx) => BroadcastMessengerScreen(leadState: leadState)),
      _ToolItem('Dormant Leads', 'Inactive leads & WhatsApp nudges', Icons.timer_off, (ctx) => DormantLeadsScreen(leadState: leadState)),
      _ToolItem('Visit Planner', 'Today client visits & map routes', Icons.place, (ctx) => VisitPlannerScreen(leadState: leadState)),
      _ToolItem('Reports', 'Export summaries & scheduled reports', Icons.assessment, (ctx) => ReportsScreen(leadState: leadState)),
      _ToolItem('Weekly Summary', 'Plain-language performance brief', Icons.summarize, (ctx) => WeeklySummaryScreen(leadState: leadState)),
      _ToolItem('Auto-Assign Rules', 'Round-robin & city routing', Icons.rule, (ctx) => AutoAssignRulesScreen(leadState: leadState)),
      _ToolItem('Automation Rules', 'When/Then trigger builder', Icons.bolt, (ctx) => AutomationRulesScreen(leadState: leadState)),
      _ToolItem('Lead Sources Hub', 'Meta, IndiaMART & JustDial status', Icons.hub, (ctx) => const LeadSourcesScreen()),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lead Tools & Analytics'),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (leadState.isOffline) const OfflineBanner(),
          const Text('Management & Analytics Hub', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          for (final tool in tools)
            Card(
              elevation: 1,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: scheme.primary.withValues(alpha: 0.15),
                  child: Icon(tool.icon, color: scheme.primary),
                ),
                title: Text(tool.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(tool.subtitle, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: tool.builder),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ToolItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final WidgetBuilder builder;

  const _ToolItem(this.title, this.subtitle, this.icon, this.builder);
}
