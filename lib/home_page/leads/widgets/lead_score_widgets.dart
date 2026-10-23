import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../utils/lead_score_helper.dart';

class LeadScoreBadge extends StatelessWidget {
  final int score;
  final bool compact;
  final VoidCallback? onTap;

  const LeadScoreBadge({
    super.key,
    required this.score,
    this.compact = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final temp = LeadScoreHelper.temperatureOf(score);
    final color = LeadScoreHelper.colorOf(temp);
    final label = LeadScoreHelper.labelOf(temp);

    final chip = Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: compact ? 3 : 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LeadScoreHelper.iconOf(temp), size: compact ? 12 : 15, color: color),
          const SizedBox(width: 4),
          Text(
            compact ? '$label $score' : '$label \u2022 $score/100',
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Icon(Icons.info_outline, size: 13, color: color),
          ],
        ],
      ),
    );

    if (onTap == null) return chip;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: chip,
      ),
    );
  }
}

Future<void> showLeadScoreSheet(BuildContext context, Lead lead) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => _LeadScoreSheet(lead: lead),
  );
}

class _LeadScoreSheet extends StatelessWidget {
  final Lead lead;

  const _LeadScoreSheet({required this.lead});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final temp = LeadScoreHelper.temperatureOf(lead.score);
    final color = LeadScoreHelper.colorOf(temp);
    final factors = LeadScoreHelper.breakdown(lead);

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
                    'Why this score?',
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
            Text(lead.name, style: TextStyle(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 84,
                  height: 84,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 84,
                        height: 84,
                        child: CircularProgressIndicator(
                          value: lead.score.clamp(0, 100) / 100,
                          strokeWidth: 8,
                          color: color,
                          backgroundColor: color.withValues(alpha: 0.15),
                        ),
                      ),
                      Text(
                        '${lead.score}',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: color),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LeadScoreBadge(score: lead.score),
                      const SizedBox(height: 8),
                      Text(
                        LeadScoreHelper.adviceOf(temp),
                        style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Score breakdown', style: TextStyle(fontWeight: FontWeight.bold)),
            const Divider(),
            for (final f in factors)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(child: Text(f.label, style: const TextStyle(fontSize: 13))),
                    Text(
                      f.points >= 0 ? '+${f.points}' : '${f.points}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: f.points >= 0 ? scheme.primary : scheme.error,
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(),
            Row(
              children: [
                const Expanded(
                  child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                Text(
                  '${lead.score}',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Sample scoring for the UI phase. Real rules will be set with the backend.',
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}