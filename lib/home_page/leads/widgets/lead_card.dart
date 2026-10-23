import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../utils/lead_status_helper.dart';
import 'lead_action_sheets.dart';
import 'lead_widgets.dart';
import 'lead_score_widgets.dart';

class LeadCard extends StatelessWidget {
  final Lead lead;
  final String assigneeName;
  final VoidCallback onTap;
  final ValueChanged<LeadQuickAction>? onAction;

  const LeadCard({
    super.key,
    required this.lead,
    required this.assigneeName,
    required this.onTap,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sourceColor = LeadStatusHelper.getSourceColor(lead.source);
    final sourceIcon = LeadStatusHelper.getSourceIcon(lead.source);
    final muted = scheme.onSurfaceVariant;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (!lead.isRead) ...[
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Expanded(
                    child: Text(
                      lead.name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: lead.isRead ? FontWeight.bold : FontWeight.w900,
                      ),
                    ),
                  ),
                  LeadStatusBadge(status: lead.status),
                  if (onAction != null) ...[
                    const SizedBox(width: 4),
                    PopupMenuButton<LeadQuickAction>(
                      icon: const Icon(Icons.more_vert, size: 18),
                      onSelected: onAction,
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: LeadQuickAction.changeStatus, child: Text('Status')),
                        PopupMenuItem(value: LeadQuickAction.assign, child: Text('Assign')),
                        PopupMenuItem(value: LeadQuickAction.addNote, child: Text('Note')),
                        PopupMenuItem(value: LeadQuickAction.followUp, child: Text('Follow-up')),
                      ],
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(sourceIcon, size: 14, color: sourceColor),
                  const SizedBox(width: 6),
                  Text(
                    LeadStatusHelper.getSourceLabel(lead.source),
                    style: TextStyle(fontSize: 12, color: sourceColor, fontWeight: FontWeight.bold),
                  ),
                  if (lead.campaign != null && lead.campaign!.isNotEmpty) ...[
                    Text(' \u2022 ', style: TextStyle(color: muted)),
                    Expanded(
                      child: Text(
                        lead.campaign!,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Text(
                lead.phone ?? lead.email ?? 'No contact info',
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.person_outline, size: 14, color: muted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      assigneeName,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                  ),
                  LeadScoreBadge(score: lead.score, compact: true),
                  const SizedBox(width: 10),
                  Text(
                    LeadStatusHelper.formatTimeAgo(lead.createdAt),
                    style: TextStyle(fontSize: 11, color: muted, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
