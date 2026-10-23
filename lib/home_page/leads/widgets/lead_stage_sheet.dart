import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../utils/lead_current_user.dart';
import '../utils/lead_status_helper.dart';

Future<void> showMoveToStageSheet(
    BuildContext context, {
      required LeadState leadState,
      required Lead lead,
    }) {
  return showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => _MoveToStageSheet(leadState: leadState, lead: lead),
  );
}

class _MoveToStageSheet extends StatelessWidget {
  final LeadState leadState;
  final Lead lead;

  const _MoveToStageSheet({required this.leadState, required this.lead});

  Future<void> _move(BuildContext context, LeadStatus target) async {
    final messenger = ScaffoldMessenger.of(context);
    final previous = leadState.leadById(lead.id)?.status ?? lead.status;
    final label = LeadStatusHelper.getStatusLabel(target);
    Navigator.of(context).pop();

    final ok = await leadState.changeStatus(lead.id, target, author: currentUserName());
    messenger.showSnackBar(
      SnackBar(
        content: Text(ok ? '${lead.name} moved to $label.' : 'Could not move the lead.'),
        action: ok
            ? SnackBarAction(
          label: 'Undo',
          onPressed: () => leadState.changeStatus(
            lead.id,
            previous,
            author: currentUserName(),
          ),
        )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final current = leadState.leadById(lead.id)?.status ?? lead.status;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Move to stage',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(lead.name, style: TextStyle(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final status in LeadStatus.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                enabled: status != current,
                leading: CircleAvatar(
                  radius: 14,
                  backgroundColor:
                  LeadStatusHelper.getStatusColor(status, scheme).withValues(alpha: 0.15),
                  child: Icon(
                    Icons.circle,
                    size: 10,
                    color: LeadStatusHelper.getStatusColor(status, scheme),
                  ),
                ),
                title: Text(LeadStatusHelper.getStatusLabel(status)),
                trailing: status == current
                    ? Text('Current', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant))
                    : Text(
                  '${leadState.leads.where((l) => l.status == status).length}',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                onTap: status == current ? null : () => _move(context, status),
              ),
          ],
        ),
      ),
    );
  }
}