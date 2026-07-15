/// A goal invitation stored under `/invites/{id}` in Realtime Database.
class Invite {
  const Invite({
    required this.id,
    required this.goalId,
    required this.goalTitle,
    required this.fromUid,
    required this.fromName,
    required this.toUid,
    required this.toEmail,
    this.status = 'pending',
    this.createdAt,
  });

  final String id;
  final String goalId;
  final String goalTitle;
  final String fromUid;
  final String fromName;
  final String toUid;
  final String toEmail;

  /// pending | accepted | declined
  final String status;
  final int? createdAt;

  bool get isPending => status == 'pending';

  factory Invite.fromMap(String id, Map<dynamic, dynamic> m) {
    return Invite(
      id: id,
      goalId: (m['goalId'] ?? '') as String,
      goalTitle: (m['goalTitle'] ?? m['goalName'] ?? '') as String,
      fromUid: (m['fromUid'] ?? '') as String,
      fromName: (m['fromName'] ?? '') as String,
      toUid: (m['toUid'] ?? '') as String,
      toEmail: (m['toEmail'] ?? '') as String,
      status: (m['status'] ?? 'pending') as String,
      createdAt: (m['createdAt'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toMap() => {
    'goalId': goalId,
    'goalTitle': goalTitle,
    'fromUid': fromUid,
    'fromName': fromName,
    'toUid': toUid,
    'toEmail': toEmail,
    'status': status,
  };
}
