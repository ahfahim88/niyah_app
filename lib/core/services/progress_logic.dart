import '../models/daily_entry.dart';
import '../models/goal.dart';

String two(int n) => n.toString().padLeft(2, '0');

/// `yyyy-MM-dd` key used for daily-progress storage.
String dateKey(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';

/// `dd-MM-yyyy` for display.
String formatDate(DateTime d) => '${two(d.day)}-${two(d.month)}-${d.year}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

enum DayStatus { completed, failed, todayPending, upcoming }

class DayProgress {
  const DayProgress({
    required this.dayNumber,
    required this.date,
    required this.status,
  });
  final int dayNumber;
  final DateTime date;
  final DayStatus status;
}

/// Builds Day 1..N with derived statuses. Past days without an entry count as
/// failed (the "missing a day = No" rule), matching the leaderboard scoring.
List<DayProgress> buildDayRows(Goal goal, Map<String, DailyEntry> entries) {
  final start = goal.start != null
      ? dateOnly(goal.start!)
      : dateOnly(DateTime.now());
  final today = dateOnly(DateTime.now());
  return List.generate(goal.durationDays, (i) {
    final date = start.add(Duration(days: i));
    final entry = entries[dateKey(date)];
    final DayStatus status;
    if (entry != null) {
      status = entry.isCompleted ? DayStatus.completed : DayStatus.failed;
    } else if (date.isAfter(today)) {
      status = DayStatus.upcoming;
    } else if (date.isAtSameMomentAs(today)) {
      status = DayStatus.todayPending;
    } else {
      status = DayStatus.failed; // missed
    }
    return DayProgress(dayNumber: i + 1, date: date, status: status);
  });
}

/// Whether today is within the active window and not yet answered.
bool canCheckInToday(Goal goal, Map<String, DailyEntry> entries) {
  if (goal.isFinished) return false;
  final today = dateOnly(DateTime.now());
  final start = goal.start != null ? dateOnly(goal.start!) : today;
  if (today.isBefore(start)) return false;
  return entries[dateKey(today)] == null;
}

DailyEntry? todayEntry(Map<String, DailyEntry> entries) =>
    entries[dateKey(dateOnly(DateTime.now()))];

class LeaderEntry {
  const LeaderEntry({
    required this.uid,
    required this.name,
    required this.points,
  });
  final String uid;
  final String name;
  final int points;
}

/// Ranks members by points (desc). Ties break by who reached the score first
/// (earliest last-completion timestamp).
List<LeaderEntry> computeLeaderboard(
  Goal goal,
  Map<String, Map<String, DailyEntry>> all,
) {
  final scored = goal.members.map((m) {
    final entries = all[m.uid] ?? const <String, DailyEntry>{};
    final completed = entries.values.where((e) => e.isCompleted).toList();
    final points = completed.length;
    final lastTs = completed.isEmpty
        ? 0
        : completed
              .map((e) => e.ts ?? 0)
              .reduce((a, b) => a > b ? a : b);
    return (uid: m.uid, name: m.displayName, points: points, lastTs: lastTs);
  }).toList();

  scored.sort((a, b) {
    if (b.points != a.points) return b.points.compareTo(a.points);
    if (a.lastTs != b.lastTs) {
      final at = a.lastTs == 0 ? 1 << 62 : a.lastTs;
      final bt = b.lastTs == 0 ? 1 << 62 : b.lastTs;
      return at.compareTo(bt);
    }
    return a.name.compareTo(b.name);
  });

  return scored
      .map((s) => LeaderEntry(uid: s.uid, name: s.name, points: s.points))
      .toList();
}
