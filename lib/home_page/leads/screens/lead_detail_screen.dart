import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../utils/lead_status_helper.dart';
import '../utils/lead_time_utils.dart';
import '../widgets/lead_widgets.dart';
import '../widgets/schedule_follow_up_sheet.dart';
import '../widgets/lead_action_sheets.dart';
import '../widgets/lead_score_widgets.dart';
import '../widgets/lead_duplicate_widgets.dart';

class LeadDetailScreen extends StatelessWidget {
  final Lead lead;
  final LeadState leadState;

  const LeadDetailScreen({
    super.key,
    required this.lead,
    required this.leadState,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: leadState,
      builder: (context, _) {
        // Always show the freshest copy from state.
        final current = leadState.leadById(lead.id) ?? lead;
        final scheme = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(current.name),
            backgroundColor: scheme.primary,
            foregroundColor: scheme.onPrimary,
            actions: [
              IconButton(
                tooltip: 'Schedule follow-up',
                icon: const Icon(Icons.alarm_add_outlined),
                onPressed: () => showScheduleFollowUpSheet(
                  context,
                  leadState: leadState,
                  lead: current,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildHeader(context, current),
              _buildQuickActions(context, current),
              DuplicateLeadBanner(
                lead: current,
                leadState: leadState,
                onMerged: (keptId) => _onMerged(context, current, keptId),
              ),
              _buildContact(context, current),
              _SectionCard(
                title: 'Pipeline Status',
                icon: Icons.timeline,
                child: _StatusStepper(status: current.status),
              ),
              _buildFollowUps(context, current),
              _buildSourceDetails(context, current),
              _buildTimeline(context, current),
            ],
          ),
          bottomNavigationBar: _ActionBar(lead: current),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------

  void _onMerged(BuildContext context, Lead viewed, String keptId) {
    if (keptId == viewed.id) return;
    final kept = leadState.leadById(keptId);
    if (kept == null) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => LeadDetailScreen(lead: kept, leadState: leadState),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, Lead lead) {
    Widget button(IconData icon, String label, LeadQuickAction action) {
      return Expanded(
        child: OutlinedButton.icon(
          onPressed: () => handleLeadAction(context, leadState, lead, action),
          icon: Icon(icon, size: 18),
          label: Text(label),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          button(Icons.swap_horiz, 'Status', LeadQuickAction.changeStatus),
          const SizedBox(width: 8),
          button(Icons.person_add_alt_1_outlined, 'Assign', LeadQuickAction.assign),
          const SizedBox(width: 8),
          button(Icons.note_add_outlined, 'Note', LeadQuickAction.addNote),
        ],
      ),
    );
  }

  static IconData _noteIcon(LeadNote n) {
    final text = n.text;
    if (text.startsWith(LeadState.statusChangePrefix)) return Icons.swap_horiz;
    if (text.startsWith(LeadState.assignmentPrefix) || text == LeadState.unassignedNote) {
      return Icons.person_add_alt_1_outlined;
    }
    return Icons.sticky_note_2_outlined;
  }

  Widget _buildHeader(BuildContext context, Lead lead) {
    final scheme = Theme.of(context).colorScheme;
    final sourceLabel = LeadStatusHelper.getSourceLabel(lead.source);
    final sourceColor = LeadStatusHelper.getSourceColor(lead.source);

    var headerLine = 'Came from $sourceLabel';
    final campaign = lead.campaign ?? lead.sourceDetails['campaign']?.toString();
    if (campaign != null && campaign.isNotEmpty) {
      headerLine += ', $campaign campaign';
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: sourceColor.withValues(alpha: 0.15),
              child: Icon(LeadStatusHelper.getSourceIcon(lead.source), color: sourceColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    headerLine,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    LeadStatusHelper.formatTimeAgo(lead.createdAt),
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContact(BuildContext context, Lead lead) {
    final scheme = Theme.of(context).colorScheme;

    Widget row(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: SelectableText(
              text,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );

    return _SectionCard(
      title: 'Contact Information',
      icon: Icons.contact_phone_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (lead.phone != null) row(Icons.phone_outlined, lead.phone!),
          if (lead.email != null) row(Icons.email_outlined, lead.email!),
          row(Icons.person_outline, 'Assigned to: ${leadState.teamMemberName(lead.assignedTo)}'),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LeadScoreBadge(
                score: lead.score,
                onTap: () => showLeadScoreSheet(context, lead),
              ),
              LeadStatusBadge(status: lead.status),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFollowUps(BuildContext context, Lead lead) {
    final scheme = Theme.of(context).colorScheme;
    final followUps = [...lead.followUps]..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    return _SectionCard(
      title: 'Follow-ups',
      icon: Icons.event_available_outlined,
      trailing: TextButton.icon(
        onPressed: () => showScheduleFollowUpSheet(context, leadState: leadState, lead: lead),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Schedule'),
      ),
      child: followUps.isEmpty
          ? Text(
        'No follow-ups scheduled.',
        style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
      )
          : Column(
        children: [
          for (final f in followUps)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(
                f.isCompleted ? Icons.check_circle : Icons.schedule,
                color: f.isCompleted
                    ? scheme.primary
                    : (f.dueDate.isBefore(DateTime.now()) ? scheme.error : scheme.onSurfaceVariant),
              ),
              title: Text(
                f.note,
                style: TextStyle(
                  fontSize: 13,
                  decoration: f.isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text(
                f.isCompleted
                    ? 'Done'
                    : (f.dueDate.isBefore(DateTime.now())
                    ? formatOverdue(f.dueDate)
                    : formatDue(f.dueDate)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSourceDetails(BuildContext context, Lead lead) {
    final scheme = Theme.of(context).colorScheme;
    final d = lead.sourceDetails;

    String text(Object? v) => (v == null || v.toString().isEmpty) ? 'N/A' : v.toString();

    final rows = <Widget>[];
    switch (lead.source) {
      case LeadSource.meta:
        rows.addAll([
          _DetailRow('Campaign', text(lead.campaign ?? d['campaign'])),
          _DetailRow('Ad Set', text(lead.adSet ?? d['adSet'])),
          _DetailRow('Ad Creative', text(lead.ad ?? d['ad'])),
        ]);
        if (lead.formAnswers.isNotEmpty) {
          rows.add(const SizedBox(height: 8));
          rows.add(Text(
            'Form Answers',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: scheme.onSurfaceVariant),
          ));
          for (final e in lead.formAnswers.entries) {
            rows.add(Padding(
              padding: const EdgeInsets.only(left: 8, top: 4),
              child: Text('${e.key}: ${e.value}', style: const TextStyle(fontSize: 13)),
            ));
          }
        }
      case LeadSource.indiamart:
        rows.addAll([
          _DetailRow('Product Enquired', text(d['productEnquired'])),
          _DetailRow('Quantity', text(d['quantity'])),
          _DetailRow('City', text(d['city'])),
          _DetailRow('Company', text(d['company'])),
          _DetailRow('Enquiry Message', text(d['enquiryMessage'])),
        ]);
      case LeadSource.justdial:
        rows.addAll([
          _DetailRow('Searched Keyword', text(d['searchedKeyword'])),
          _DetailRow('City', text(d['city'])),
          _DetailRow('Area', text(d['area'])),
        ]);
      case LeadSource.website:
      case LeadSource.manual:
        for (final e in d.entries) {
          rows.add(_DetailRow(e.key, text(e.value)));
        }
    }

    if (rows.isEmpty) rows.add(const Text('No extra details.'));

    return _SectionCard(
      title: 'Source Details',
      icon: LeadStatusHelper.getSourceIcon(lead.source),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows),
    );
  }

  Widget _buildTimeline(BuildContext context, Lead lead) {
    final scheme = Theme.of(context).colorScheme;

    final entries = <_TimelineEntry>[
      _TimelineEntry(
        icon: Icons.inbox_outlined,
        title: 'Lead received from ${LeadStatusHelper.getSourceLabel(lead.source)}',
        time: lead.createdAt,
      ),
      for (final n in lead.notes)
        _TimelineEntry(
          icon: _noteIcon(n),
          title: n.author,
          subtitle: n.text,
          time: n.createdAt,
        ),
      for (final f in lead.followUps)
        _TimelineEntry(
          icon: f.isCompleted ? Icons.check_circle_outline : Icons.event_outlined,
          title: f.isCompleted ? 'Follow-up done' : 'Follow-up scheduled',
          subtitle: f.note,
          time: f.dueDate,
        ),
    ]..sort((a, b) => b.time.compareTo(a.time));

    return _SectionCard(
      title: 'Activity Timeline',
      icon: Icons.history,
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 32,
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: scheme.primary.withValues(alpha: 0.12),
                          child: Icon(entries[i].icon, size: 15, color: scheme.primary),
                        ),
                        if (i != entries.length - 1)
                          Expanded(child: Container(width: 2, color: scheme.outlineVariant)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entries[i].title,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          if (entries[i].subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(entries[i].subtitle!, style: const TextStyle(fontSize: 13)),
                          ],
                          const SizedBox(height: 2),
                          Text(
                            formatDue(entries[i].time),
                            style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Small building blocks
// -----------------------------------------------------------------------------

class _TimelineEntry {
  final IconData icon;
  final String title;
  final String? subtitle;
  final DateTime time;

  const _TimelineEntry({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.time,
  });
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Widget? trailing;
  final Widget child;

  const _SectionCard({
    required this.title,
    this.icon,
    this.trailing,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                ?trailing,
              ],
            ),
            const Divider(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _StatusStepper extends StatelessWidget {
  final LeadStatus status;

  const _StatusStepper({required this.status});

  static const List<LeadStatus> _flow = [
    LeadStatus.New,
    LeadStatus.Contacted,
    LeadStatus.Qualified,
    LeadStatus.Proposal,
    LeadStatus.Won,
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLost = status == LeadStatus.Lost;
    final currentIndex = isLost ? -1 : _flow.indexOf(status);
    final activeColor = LeadStatusHelper.getStatusColor(status, scheme);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < _flow.length; i++)
              Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 2,
                            color: i == 0
                                ? Colors.transparent
                                : (i <= currentIndex ? activeColor : scheme.outlineVariant),
                          ),
                        ),
                        CircleAvatar(
                          radius: 11,
                          backgroundColor:
                          i <= currentIndex ? activeColor : scheme.surfaceContainerHighest,
                          child: i < currentIndex
                              ? const Icon(Icons.check, size: 13, color: Colors.white)
                              : (i == currentIndex
                              ? const Icon(Icons.circle, size: 8, color: Colors.white)
                              : null),
                        ),
                        Expanded(
                          child: Container(
                            height: 2,
                            color: i == _flow.length - 1
                                ? Colors.transparent
                                : (i < currentIndex ? activeColor : scheme.outlineVariant),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      LeadStatusHelper.getStatusLabel(_flow[i]),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: i == currentIndex ? FontWeight.bold : FontWeight.normal,
                        color: i <= currentIndex ? scheme.onSurface : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (isLost) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              LeadStatusBadge(status: status),
              const SizedBox(width: 8),
              Text(
                'This lead was marked as lost.',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ActionBar extends StatelessWidget {
  final Lead lead;

  const _ActionBar({required this.lead});

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    const failMessage = SnackBar(content: Text('Could not open an app for this action.'));
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) messenger.showSnackBar(failMessage);
    } catch (_) {
      messenger.showSnackBar(failMessage);
    }
  }

  String _digits(String phone) => phone.replaceAll(RegExp(r'[^0-9]'), '');

  @override
  Widget build(BuildContext context) {
    final phone = lead.phone;
    final email = lead.email;

    return Material(
      elevation: 12,
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              _ActionButton(
                icon: Icons.call_outlined,
                label: 'Call',
                onTap: phone == null
                    ? null
                    : () => _open(
                  context,
                  Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^0-9+]'), '')),
                ),
              ),
              _ActionButton(
                icon: Icons.chat_outlined,
                label: 'WhatsApp',
                onTap: phone == null
                    ? null
                    : () {
                  var digits = _digits(phone);
                  if (digits.length == 10) digits = '91$digits';
                  final message = Uri.encodeComponent(
                    'Hi ${lead.name}, thanks for your enquiry. How can we help you?',
                  );
                  _open(context, Uri.parse('https://wa.me/$digits?text=$message'));
                },
              ),
              _ActionButton(
                icon: Icons.sms_outlined,
                label: 'SMS',
                onTap: phone == null
                    ? null
                    : () => _open(
                  context,
                  Uri(scheme: 'sms', path: phone.replaceAll(RegExp(r'[^0-9+]'), '')),
                ),
              ),
              _ActionButton(
                icon: Icons.email_outlined,
                label: 'Email',
                onTap: email == null
                    ? null
                    : () => _open(
                  context,
                  Uri.parse(
                    'mailto:$email?subject=${Uri.encodeComponent('Regarding your enquiry')}',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ActionButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(label), // placeholder or action button implementation
    );
  }
}
