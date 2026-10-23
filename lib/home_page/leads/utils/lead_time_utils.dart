const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatClock(DateTime d) {
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  final suffix = d.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $suffix';
}

String formatDateOnly(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// "Today, 4:30 PM", "Tomorrow, 10:00 AM", "25 Oct, 9:00 AM"
String formatDue(DateTime due) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dueDay = DateTime(due.year, due.month, due.day);
  final diff = dueDay.difference(today).inDays;
  final time = formatClock(due);
  if (diff == 0) return 'Today, $time';
  if (diff == 1) return 'Tomorrow, $time';
  if (diff == -1) return 'Yesterday, $time';
  return '${due.day} ${_months[due.month - 1]}, $time';
}

/// "Overdue by 25 min", "Overdue by 3 hr", "Overdue by 2 days"
String formatOverdue(DateTime due) {
  final d = DateTime.now().difference(due);
  if (d.inMinutes < 60) return 'Overdue by ${d.inMinutes < 1 ? 1 : d.inMinutes} min';
  if (d.inHours < 24) return 'Overdue by ${d.inHours} hr';
  return 'Overdue by ${d.inDays} days';
}

/// "Just now", "5m ago", "2h ago", "3d ago"
String shortTimeAgo(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'Just now';
  if (d.inMinutes < 60) return '${d.inMinutes}m ago';
  if (d.inHours < 24) return '${d.inHours}h ago';
  return '${d.inDays}d ago';
}