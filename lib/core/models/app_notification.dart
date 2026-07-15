/// An in-app notification under `/notifications/{uid}/{id}`.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    this.read = false,
    this.createdAt,
    this.type = 'info',
    this.inviteId,
  });

  final String id;
  final String title;
  final String message;
  final bool read;
  final int? createdAt;

  /// e.g. 'invite' | 'goal_created' | 'joined' | 'finished' | 'info'
  final String type;

  /// For 'invite' notifications, the invitation this points to.
  final String? inviteId;

  factory AppNotification.fromMap(String id, Map<dynamic, dynamic> m) {
    return AppNotification(
      id: id,
      title: (m['title'] ?? '') as String,
      message: (m['message'] ?? '') as String,
      read: m['read'] == true,
      createdAt: (m['createdAt'] as num?)?.toInt(),
      type: (m['type'] ?? 'info') as String,
      inviteId: m['inviteId'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'message': message,
    'read': read,
    'type': type,
    if (inviteId != null) 'inviteId': inviteId,
  };
}
