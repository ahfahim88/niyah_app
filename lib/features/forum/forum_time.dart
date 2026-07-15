/// Human-friendly relative timestamp for forum posts and comments,
/// e.g. "just now", "5m", "3h", "2d", or a date for older items.
String relativeTime(int? millis) {
  if (millis == null) return '';
  final now = DateTime.now();
  final then = DateTime.fromMillisecondsSinceEpoch(millis);
  final diff = now.difference(then);

  if (diff.inSeconds < 60) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  if (diff.inDays < 7) return '${diff.inDays}d';

  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(then.day)}-${two(then.month)}-${then.year}';
}
