/// Compact relative timestamps used across chat, notifications, leads.
String timeAgo(DateTime at) {
  final d = DateTime.now().difference(at);
  if (d.inMinutes < 1) return 'now';
  if (d.inMinutes < 60) return '${d.inMinutes}m';
  if (d.inHours < 24) return '${d.inHours}h';
  final days = DateTime.now().difference(at).inDays;
  if (days == 1) return 'Yesterday';
  if (days < 7) return '${days}d';
  return '${at.day}/${at.month}';
}

/// 'Today' / 'Yesterday' / 'Earlier' day bucketing for inboxes.
String dayBucket(DateTime at) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final that = DateTime(at.year, at.month, at.day);
  final diff = today.difference(that).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return 'Earlier';
}
