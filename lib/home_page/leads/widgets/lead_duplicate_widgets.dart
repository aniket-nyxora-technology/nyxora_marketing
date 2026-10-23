import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../utils/lead_status_helper.dart';
import '../utils/lead_time_utils.dart';
import 'lead_widgets.dart';

/// Banner shown on the lead detail when another lead has the same phone number.
class DuplicateLeadBanner extends StatelessWidget {
  final Lead lead;
  final LeadState leadState;

  /// Called with the id of the lead that was kept after a merge.
  final ValueChanged<String> onMerged;

  const DuplicateLeadBanner({
    super.key,
    required this.lead,
    required this.leadState,
    required this.onMerged,
  });

  @override
  Widget build(BuildContext context) {
    final duplicates = leadState.duplicatesOf(lead.id);
    if (duplicates.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final other = duplicates.first;
    final more = duplicates.length > 1 ? ' (+${duplicates.length - 1} more)' : '';

    return Card(
      elevation: 0,
      color: scheme.tertiaryContainer,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.copy_all_outlined, color: scheme.onTertiaryContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Possible duplicate: same phone number',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: scheme.onTertiaryContainer,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${other.name} via ${LeadStatusHelper.getSourceLabel(other.source)}, '
                            '${shortTimeAgo(other.createdAt)}$more',
                        style: TextStyle(fontSize: 13, color: scheme.onTertiaryContainer),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => leadState.ignoreDuplicate(lead.id, other.id),
                  child: const Text('Ignore'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () async {
                    final keptId = await showMergeDuplicateSheet(
                      context,
                      leadState: leadState,
                      first: lead,
                      second: other,
                    );
                    if (keptId != null) onMerged(keptId);
                  },
                  child: const Text('Review & merge'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Returns the id of the lead that was kept, or null if nothing was merged.
Future<String?> showMergeDuplicateSheet(
    BuildContext context, {
      required LeadState leadState,
      required Lead first,
      required Lead second,
    }) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => _MergeForm(leadState: leadState, first: first, second: second),
  );
}

class _MergeForm extends StatefulWidget {
  final LeadState leadState;
  final Lead first;
  final Lead second;

  const _MergeForm({required this.leadState, required this.first, required this.second});

  @override
  State<_MergeForm> createState() => _MergeFormState();
}

class _MergeFormState extends State<_MergeForm> {
  late String _keepId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Default: keep the older lead.
    _keepId = widget.first.createdAt.isBefore(widget.second.createdAt)
        ? widget.first.id
        : widget.second.id;
  }

  Future<void> _merge() async {
    final messenger = ScaffoldMessenger.of(context);
    final removeId = _keepId == widget.first.id ? widget.second.id : widget.first.id;
    setState(() => _saving = true);
    final ok = await widget.leadState.mergeLeads(_keepId, removeId);
    if (!mounted) return;
    Navigator.of(context).pop(ok ? _keepId : null);
    messenger.showSnackBar(
      SnackBar(content: Text(ok ? 'Leads merged.' : 'Could not merge the leads.')),
    );
  }

  Widget _choice(Lead lead) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _keepId == lead.id;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _keepId = lead.id),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            lead.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ),
                        LeadStatusBadge(status: lead.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${LeadStatusHelper.getSourceLabel(lead.source)}, ${shortTimeAgo(lead.createdAt)}',
                      style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${lead.notes.length} notes, ${lead.followUps.length} follow-ups',
                      style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                    ),
                    if (selected) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Keep this lead',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Merge duplicate leads',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Text(
              'Both leads share ${widget.first.phone ?? 'a phone number'}. Choose the lead to keep.',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            _choice(widget.first),
            _choice(widget.second),
            Text(
              'Notes and follow-ups from the other lead are moved to the lead you keep. '
                  'The other lead is removed.',
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _saving ? null : _merge,
                    child: _saving
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Text('Merge'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}