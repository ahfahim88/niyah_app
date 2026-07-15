/// Stored result of a participant's daily check-in.
enum DailyStatus { completed, failed }

/// A single day's progress record under
/// `/dailyProgress/{goalId}/{uid}/{yyyy-MM-dd}`.
class DailyEntry {
  const DailyEntry({
    required this.dateKey,
    required this.status,
    required this.points,
    this.ts,
  });

  final String dateKey;
  final DailyStatus status;
  final int points;
  final int? ts;

  bool get isCompleted => status == DailyStatus.completed;

  factory DailyEntry.fromMap(String dateKey, Map<dynamic, dynamic> m) {
    final s = m['status'] == 'completed'
        ? DailyStatus.completed
        : DailyStatus.failed;
    return DailyEntry(
      dateKey: dateKey,
      status: s,
      points: (m['points'] as num?)?.toInt() ?? (s == DailyStatus.completed ? 1 : 0),
      ts: (m['ts'] as num?)?.toInt(),
    );
  }
}
