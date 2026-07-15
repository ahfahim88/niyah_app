/// A member participating in a goal.
class GoalMember {
  const GoalMember({required this.uid, this.name = '', this.joinedAt});
  final String uid;
  final String name;
  final int? joinedAt;

  String get displayName => name.trim().isNotEmpty ? name.trim() : 'Member';
}

/// A shared goal/challenge stored under `/goals/{goalId}`.
///
/// Members are kept in a `members/{uid}` map on the goal so the participant
/// list and leaderboard can be read in one place.
class Goal {
  const Goal({
    required this.id,
    required this.title,
    this.description = '',
    this.reward = '',
    this.durationDays = 7,
    required this.ownerId,
    this.startDate,
    this.endDate,
    this.createdAt,
    this.members = const [],
    this.winnerUid = '',
    this.winnerName = '',
    this.winnerAnnouncedAt,
  });

  final String id;
  final String title;
  final String description;
  final String reward;
  final int durationDays;
  final String ownerId;
  final int? startDate;
  final int? endDate;
  final int? createdAt;
  final List<GoalMember> members;

  /// Set once a winner is announced (manually by the creator, or persisted when
  /// the challenge auto-finishes). Empty until then.
  final String winnerUid;
  final String winnerName;
  final int? winnerAnnouncedAt;

  factory Goal.fromMap(String id, Map<dynamic, dynamic> map) {
    final rawMembers = map['members'];
    final members = <GoalMember>[];
    if (rawMembers is Map) {
      rawMembers.forEach((k, v) {
        final m = v is Map ? v : const {};
        members.add(
          GoalMember(
            uid: '$k',
            name: (m['name'] ?? '') as String,
            joinedAt: (m['joinedAt'] as num?)?.toInt(),
          ),
        );
      });
    }
    return Goal(
      id: id,
      title: (map['title'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      reward: (map['reward'] ?? '') as String,
      durationDays: (map['durationDays'] as num?)?.toInt() ?? 7,
      ownerId: (map['ownerId'] ?? '') as String,
      startDate: (map['startDate'] as num?)?.toInt(),
      endDate: (map['endDate'] as num?)?.toInt(),
      createdAt: (map['createdAt'] as num?)?.toInt(),
      members: members,
      winnerUid: (map['winnerUid'] ?? '') as String,
      winnerName: (map['winnerName'] ?? '') as String,
      winnerAnnouncedAt: (map['winnerAnnouncedAt'] as num?)?.toInt(),
    );
  }

  /// True once a winner has been explicitly announced for this goal.
  bool get hasAnnouncedWinner => winnerUid.isNotEmpty;

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'reward': reward,
    'durationDays': durationDays,
    'ownerId': ownerId,
    'startDate': startDate,
    'endDate': endDate,
  };

  DateTime? get start =>
      startDate != null ? DateTime.fromMillisecondsSinceEpoch(startDate!) : null;
  DateTime? get end =>
      endDate != null ? DateTime.fromMillisecondsSinceEpoch(endDate!) : null;

  /// Whole days remaining until the end date (0 once finished).
  int get remainingDays {
    final e = end;
    if (e == null) return durationDays;
    final today = DateTime.now();
    final diff = DateTime(
      e.year,
      e.month,
      e.day,
    ).difference(DateTime(today.year, today.month, today.day)).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// True once the challenge end date has passed.
  bool get isFinished {
    final e = end;
    if (e == null) return false;
    final today = DateTime.now();
    return DateTime(
      today.year,
      today.month,
      today.day,
    ).isAfter(DateTime(e.year, e.month, e.day));
  }

  bool isMember(String uid) => members.any((m) => m.uid == uid);
}
