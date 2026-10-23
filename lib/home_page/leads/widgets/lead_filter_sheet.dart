import 'package:flutter/material.dart';
import '../state/lead_state.dart';
import '../utils/lead_time_utils.dart';

Future<void> showLeadFilterSheet(BuildContext context, {required LeadState leadState}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => _LeadFilterSheet(leadState: leadState),
  );
}

DateTimeRange _lastDays(int days) {
  final now = DateTime.now();
  final end = DateTime(now.year, now.month, now.day);
  return DateTimeRange(start: end.subtract(Duration(days: days - 1)), end: end);
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool _isPreset(DateTimeRange? range, int days) {
  if (range == null) return false;
  final preset = _lastDays(days);
  return _sameDay(range.start, preset.start) && _sameDay(range.end, preset.end);
}

class _LeadFilterSheet extends StatelessWidget {
  final LeadState leadState;

  const _LeadFilterSheet({required this.leadState});

  Future<void> _pickCustom(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
      initialDateRange: leadState.dateRange,
    );
    if (picked != null) leadState.setDateRange(picked);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: leadState,
      builder: (context, _) {
        final range = leadState.dateRange;
        final isCustom = range != null &&
            !_isPreset(range, 1) &&
            !_isPreset(range, 7) &&
            !_isPreset(range, 30);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filters',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (leadState.advancedFilterCount > 0)
                    TextButton(
                      onPressed: leadState.clearAdvancedFilters,
                      child: const Text('Clear'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Assigned to', style: TextStyle(fontWeight: FontWeight.w700, color: scheme.onSurfaceVariant)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: const Text('Anyone'),
                    selected: leadState.selectedAssignee == null,
                    onSelected: (_) => leadState.setAssigneeFilter(null),
                  ),
                  ChoiceChip(
                    label: const Text('Unassigned'),
                    selected: leadState.selectedAssignee == LeadState.unassignedId,
                    onSelected: (_) => leadState.setAssigneeFilter(LeadState.unassignedId),
                  ),
                  for (final id in leadState.assigneeOptions)
                    ChoiceChip(
                      label: Text(leadState.teamMemberName(id)),
                      selected: leadState.selectedAssignee == id,
                      onSelected: (_) => leadState.setAssigneeFilter(id),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Received', style: TextStyle(fontWeight: FontWeight.w700, color: scheme.onSurfaceVariant)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: const Text('Any time'),
                    selected: range == null,
                    onSelected: (_) => leadState.setDateRange(null),
                  ),
                  ChoiceChip(
                    label: const Text('Today'),
                    selected: _isPreset(range, 1),
                    onSelected: (_) => leadState.setDateRange(_lastDays(1)),
                  ),
                  ChoiceChip(
                    label: const Text('Last 7 days'),
                    selected: _isPreset(range, 7),
                    onSelected: (_) => leadState.setDateRange(_lastDays(7)),
                  ),
                  ChoiceChip(
                    label: const Text('Last 30 days'),
                    selected: _isPreset(range, 30),
                    onSelected: (_) => leadState.setDateRange(_lastDays(30)),
                  ),
                  ChoiceChip(
                    label: const Text('Custom range'),
                    selected: isCustom,
                    onSelected: (_) => _pickCustom(context),
                  ),
                ],
              ),
              if (range != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${formatDateOnly(range.start)} - ${formatDateOnly(range.end)}',
                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}