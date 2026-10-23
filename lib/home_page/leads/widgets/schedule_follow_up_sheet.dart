import 'package:flutter/material.dart';
import '../models/lead_models.dart';
import '../state/lead_state.dart';
import '../utils/lead_time_utils.dart';

/// Opens the "Schedule follow-up" bottom sheet for [lead].
Future<void> showScheduleFollowUpSheet(
    BuildContext context, {
      required LeadState leadState,
      required Lead lead,
    }) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
      child: _ScheduleFollowUpForm(leadState: leadState, lead: lead),
    ),
  );
}

class _ScheduleFollowUpForm extends StatefulWidget {
  final LeadState leadState;
  final Lead lead;

  const _ScheduleFollowUpForm({required this.leadState, required this.lead});

  @override
  State<_ScheduleFollowUpForm> createState() => _ScheduleFollowUpFormState();
}

class _ScheduleFollowUpFormState extends State<_ScheduleFollowUpForm> {
  late DateTime _date;
  late TimeOfDay _time;
  final TextEditingController _noteController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _date = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
    _time = const TimeOfDay(hour: 10, minute: 0);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _setQuick(DateTime when) {
    setState(() {
      _date = DateTime(when.year, when.month, when.day);
      _time = TimeOfDay(hour: when.hour, minute: when.minute);
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    final due = DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    final messenger = ScaffoldMessenger.of(context);
    if (!due.isAfter(DateTime.now())) {
      messenger.showSnackBar(const SnackBar(content: Text('Please pick a future date and time.')));
      return;
    }
    setState(() => _saving = true);
    final note = _noteController.text.trim();
    await widget.leadState.scheduleFollowUp(
      widget.lead.id,
      due,
      note.isEmpty ? 'Follow up with ${widget.lead.name}' : note,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text('Follow-up scheduled for ${formatDue(due)}.')),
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
          Row(
            children: [
              Expanded(
                child: Text(
                  'Schedule follow-up',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          Text(widget.lead.name, style: TextStyle(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                label: const Text('In 1 hour'),
                onPressed: () => _setQuick(DateTime.now().add(const Duration(hours: 1))),
              ),
              ActionChip(
                label: const Text('Tomorrow 10 AM'),
                onPressed: () {
                  final t = DateTime.now().add(const Duration(days: 1));
                  _setQuick(DateTime(t.year, t.month, t.day, 10));
                },
              ),
              ActionChip(
                label: const Text('Next week'),
                onPressed: () {
                  final t = DateTime.now().add(const Duration(days: 7));
                  _setQuick(DateTime(t.year, t.month, t.day, 10));
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(formatDateOnly(_date)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.access_time, size: 18),
                  label: Text(_time.format(context)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Note (optional)',
              hintText: 'e.g. Call back about the quote',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Save follow-up'),
            ),
          ),
        ],
      ),
    );
  }
}