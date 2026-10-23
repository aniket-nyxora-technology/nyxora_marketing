import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../utils/lead_current_user.dart';
import '../utils/lead_status_helper.dart';
import 'schedule_follow_up_sheet.dart';

enum LeadQuickAction { changeStatus, assign, addNote, followUp }

/// Opens the right sheet for a quick action (used by the lead list and detail).
void handleLeadAction(
    BuildContext context,
    LeadState leadState,
    Lead lead,
    LeadQuickAction action,
    ) {
  switch (action) {
    case LeadQuickAction.changeStatus:
      showChangeStatusSheet(context, leadState: leadState, lead: lead);
    case LeadQuickAction.assign:
      showAssignLeadSheet(context, leadState: leadState, lead: lead);
    case LeadQuickAction.addNote:
      showAddNoteSheet(context, leadState: leadState, lead: lead);
    case LeadQuickAction.followUp:
      showScheduleFollowUpSheet(context, leadState: leadState, lead: lead);
  }
}

Future<void> _showSheet(BuildContext context, Widget child) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
      child: child,
    ),
  );
}

Future<void> showChangeStatusSheet(
    BuildContext context, {
      required LeadState leadState,
      required Lead lead,
    }) =>
    _showSheet(context, _ChangeStatusForm(leadState: leadState, lead: lead));

Future<void> showAssignLeadSheet(
    BuildContext context, {
      required LeadState leadState,
      required Lead lead,
    }) =>
    _showSheet(context, _AssignLeadForm(leadState: leadState, lead: lead));

Future<void> showAddNoteSheet(
    BuildContext context, {
      required LeadState leadState,
      required Lead lead,
    }) =>
    _showSheet(context, _AddNoteForm(leadState: leadState, lead: lead));

class _SheetHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SheetHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(subtitle, style: TextStyle(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Change status
// -----------------------------------------------------------------------------

class _ChangeStatusForm extends StatefulWidget {
  final LeadState leadState;
  final Lead lead;

  const _ChangeStatusForm({required this.leadState, required this.lead});

  @override
  State<_ChangeStatusForm> createState() => _ChangeStatusFormState();
}

class _ChangeStatusFormState extends State<_ChangeStatusForm> {
  late LeadStatus _selected;
  final TextEditingController _noteController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.lead.status;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final label = LeadStatusHelper.getStatusLabel(_selected);
    setState(() => _saving = true);
    final ok = await widget.leadState.changeStatus(
      widget.lead.id,
      _selected,
      note: _noteController.text,
      author: currentUserName(),
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text(ok ? 'Status updated to $label.' : 'Could not update the status.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SheetHeader(title: 'Change status', subtitle: widget.lead.name),
          const SizedBox(height: 8),
          for (final status in LeadStatus.values)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                _selected == status ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: LeadStatusHelper.getStatusColor(status, scheme),
              ),
              title: Text(
                LeadStatusHelper.getStatusLabel(status),
                style: TextStyle(
                  fontWeight: _selected == status ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              trailing: status == widget.lead.status
                  ? Text('Current', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant))
                  : null,
              onTap: () => setState(() => _selected = status),
            ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: _selected == LeadStatus.Lost ? 'Reason (optional)' : 'Note (optional)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: (_saving || _selected == widget.lead.status) ? null : _save,
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Update status'),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Assign lead
// -----------------------------------------------------------------------------

class _AssignLeadForm extends StatefulWidget {
  final LeadState leadState;
  final Lead lead;

  const _AssignLeadForm({required this.leadState, required this.lead});

  @override
  State<_AssignLeadForm> createState() => _AssignLeadFormState();
}

class _AssignLeadFormState extends State<_AssignLeadForm> {
  String _query = '';

  Future<void> _assign(String? memberId) async {
    final messenger = ScaffoldMessenger.of(context);
    final name = memberId == null ? null : widget.leadState.teamMemberName(memberId);
    Navigator.of(context).pop();
    final ok = await widget.leadState.assignLead(widget.lead.id, memberId);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          !ok
              ? 'No change made.'
              : (name == null ? 'Lead unassigned.' : 'Assigned to $name.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final query = _query.trim().toLowerCase();
    final members = widget.leadState.teamMembers.where((m) {
      return query.isEmpty ||
          m.name.toLowerCase().contains(query) ||
          m.role.toLowerCase().contains(query);
    }).toList();
    final current = widget.lead.assignedTo;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SheetHeader(title: 'Assign lead', subtitle: widget.lead.name),
          const SizedBox(height: 8),
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search team members',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.45),
            child: ListView(
              shrinkWrap: true,
              children: [
                if (query.isEmpty)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: scheme.surfaceContainerHighest,
                      child: Icon(Icons.person_off_outlined, color: scheme.onSurfaceVariant),
                    ),
                    title: const Text('Unassigned'),
                    trailing: (current == null || current.isEmpty) ? const Icon(Icons.check) : null,
                    onTap: () => _assign(null),
                  ),
                for (final member in members)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: scheme.primary.withValues(alpha: 0.12),
                      child: Text(
                        member.name.isEmpty ? '?' : member.name[0].toUpperCase(),
                        style: TextStyle(color: scheme.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(member.name),
                    subtitle: Text(member.role),
                    trailing: member.id == current ? const Icon(Icons.check) : null,
                    onTap: () => _assign(member.id),
                  ),
                if (members.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        'No team members found.',
                        style: TextStyle(color: scheme.onSurfaceVariant),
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
// Add note
// -----------------------------------------------------------------------------

const List<String> _quickTags = [
  'High Budget',
  'Needs Callback',
  'Send Brochure',
  'Wants Demo',
  'Not Reachable',
  'Price Concern',
];

class _AddNoteForm extends StatefulWidget {
  final LeadState leadState;
  final Lead lead;

  const _AddNoteForm({required this.leadState, required this.lead});

  @override
  State<_AddNoteForm> createState() => _AddNoteFormState();
}

class _AddNoteFormState extends State<_AddNoteForm> {
  final TextEditingController _noteController = TextEditingController();
  final Set<String> _tags = <String>{};
  bool _saving = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final body = _noteController.text.trim();
    if (body.isEmpty && _tags.isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('Write a note or pick a tag.')));
      return;
    }
    final tagLine = _tags.isEmpty ? '' : 'Tags: ${_tags.join(', ')}';
    final text = [tagLine, body].where((s) => s.isNotEmpty).join('\n');

    setState(() => _saving = true);
    final ok = await widget.leadState.saveNote(widget.lead.id, text, currentUserName());
    if (!mounted) return;
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text(ok ? 'Note added.' : 'Could not save the note.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SheetHeader(title: 'Add note', subtitle: widget.lead.name),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final tag in _quickTags)
                FilterChip(
                  label: Text(tag),
                  selected: _tags.contains(tag),
                  onSelected: (selected) => setState(() {
                    if (selected) {
                      _tags.add(tag);
                    } else {
                      _tags.remove(tag);
                    }
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Note',
              hintText: 'e.g. Spoke at 2 PM, wants a callback tomorrow',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Save note'),
            ),
          ),
        ],
      ),
    );
  }
}