import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../firebase_options.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/daily_entry.dart';
import '../models/forum_post.dart';
import '../models/goal.dart';
import '../models/invite.dart';

/// Realtime Database access for the shared-goal model.
///
/// Layout:
///   /users/{uid}                                  profile
///   /goals/{goalId}                               goal + members/{uid}
///   /userGoals/{uid}/{goalId} = true              membership index
///   /dailyProgress/{goalId}/{uid}/{yyyy-MM-dd}    daily check-ins
///   /invites/{id}                                 invitations (toUid indexed)
///   /notifications/{uid}/{id}                     in-app notifications
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  final DatabaseReference _root = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: databaseUrl,
  ).ref();

  DatabaseReference _user(String uid) => _root.child('users/$uid');
  DatabaseReference get _goals => _root.child('goals');
  DatabaseReference get _invites => _root.child('invites');
  DatabaseReference _userGoals(String uid) => _root.child('userGoals/$uid');
  DatabaseReference _progress(String goalId) =>
      _root.child('dailyProgress/$goalId');
  DatabaseReference _notifs(String uid) => _root.child('notifications/$uid');

  int get _now => DateTime.now().millisecondsSinceEpoch;

  // --- Profile ------------------------------------------------------------

  Future<void> saveProfile(AppUser user) => _user(user.uid).update(user.toMap());

  /// Ensures a signed-in user has a profile node (so they're discoverable).
  Future<void> ensureProfile(
    String uid, {
    String? email,
    String? name,
  }) async {
    final snap = await _user(uid).get();
    final exists = snap.value is Map;
    final data = <String, dynamic>{
      if (email != null && email.isNotEmpty) 'email': email,
      if (name != null && name.isNotEmpty) 'name': name,
    };
    if (!exists) data['createdAt'] = ServerValue.timestamp;
    if (data.isNotEmpty) await _user(uid).update(data);
  }

  Stream<AppUser?> watchProfile(String uid) {
    return _user(uid).onValue.map((e) {
      final v = e.snapshot.value;
      return v is Map ? AppUser.fromMap(uid, v) : null;
    });
  }

  Future<AppUser?> getUser(String uid) async {
    final snap = await _user(uid).get();
    final v = snap.value;
    return v is Map ? AppUser.fromMap(uid, v) : null;
  }

  Stream<List<AppUser>> watchUsers(String excludeUid) {
    return _root.child('users').onValue.map((e) {
      final v = e.snapshot.value;
      if (v is! Map) return <AppUser>[];
      return v.entries
          .where((x) => x.key != excludeUid && x.value is Map)
          .map((x) => AppUser.fromMap(x.key as String, x.value as Map))
          .where((u) => u.email.isNotEmpty || u.phone.isNotEmpty)
          .toList();
    });
  }

  Future<AppUser?> findUserByEmail(String email) =>
      _findUserBy('email', email.trim());
  Future<AppUser?> findUserByPhone(String phone) =>
      _findUserBy('phone', phone.trim());

  Future<AppUser?> _findUserBy(String field, String value) async {
    if (value.isEmpty) return null;
    final snap =
        await _root.child('users').orderByChild(field).equalTo(value).get();
    final v = snap.value;
    if (v is Map && v.isNotEmpty) {
      final entry = v.entries.first;
      return AppUser.fromMap(entry.key as String, entry.value as Map);
    }
    return null;
  }

  // --- Goals --------------------------------------------------------------

  /// Creates a goal, makes the creator the first member, and notifies them.
  Future<String> createGoal({
    required String title,
    required String description,
    required String reward,
    required int durationDays,
    required String ownerId,
    required String ownerName,
  }) async {
    final ref = _goals.push();
    final goalId = ref.key!;
    final start = _now;
    final end = start + durationDays * 86400000;
    await ref.set({
      'title': title,
      'description': description,
      'reward': reward,
      'durationDays': durationDays,
      'ownerId': ownerId,
      'startDate': start,
      'endDate': end,
      'createdAt': ServerValue.timestamp,
      'members': {
        ownerId: {'name': ownerName, 'joinedAt': ServerValue.timestamp},
      },
    });
    await _userGoals(ownerId).child(goalId).set(true);
    await addNotification(
      ownerId,
      title: 'Your challenge has started',
      message: '“$title” is now live. Good luck!',
      type: 'goal_created',
    );
    return goalId;
  }

  /// Streams the goals the user participates in, newest first.
  Stream<List<Goal>> watchUserGoals(String uid) {
    return _goals.onValue.map((e) {
      final v = e.snapshot.value;
      if (v is! Map) return <Goal>[];
      final goals = v.entries
          .where((x) => x.value is Map)
          .map((x) => Goal.fromMap(x.key as String, x.value as Map))
          .where((g) => g.isMember(uid))
          .toList();
      goals.sort((a, b) => (b.createdAt ?? 0).compareTo(a.createdAt ?? 0));
      return goals;
    });
  }

  Stream<Goal?> watchGoal(String goalId) {
    return _goals.child(goalId).onValue.map((e) {
      final v = e.snapshot.value;
      return v is Map ? Goal.fromMap(goalId, v) : null;
    });
  }

  Future<void> addMember(String goalId, AppUser user) async {
    await _goals.child('$goalId/members/${user.uid}').set({
      'name': user.displayName,
      'joinedAt': ServerValue.timestamp,
    });
    await _userGoals(user.uid).child(goalId).set(true);
  }

  /// Removes the user from a goal. If the owner leaves, ownership transfers to
  /// another member, or the goal is archived (deleted) if nobody remains.
  Future<void> leaveGoal(String goalId, String uid) async {
    final snap = await _goals.child(goalId).get();
    if (snap.value is! Map) return;
    final goal = Goal.fromMap(goalId, snap.value as Map);

    await _goals.child('$goalId/members/$uid').remove();
    await _userGoals(uid).child(goalId).remove();
    await _progress(goalId).child(uid).remove();

    if (goal.ownerId == uid) {
      final others = goal.members.where((m) => m.uid != uid).toList();
      if (others.isEmpty) {
        await _goals.child(goalId).remove();
        await _progress(goalId).remove();
      } else {
        await _goals.child('$goalId/ownerId').set(others.first.uid);
      }
    }
  }

  /// Updates a goal's editable fields (creator only — enforced by the UI).
  /// When the duration changes, the end date is recomputed from the start date.
  Future<void> updateGoal(
    String goalId, {
    required String title,
    required String description,
    required String reward,
    required int durationDays,
  }) async {
    final snap = await _goals.child(goalId).get();
    if (snap.value is! Map) return;
    final goal = Goal.fromMap(goalId, snap.value as Map);
    final start = goal.startDate ?? _now;
    final end = start + durationDays * 86400000;
    await _goals.child(goalId).update({
      'title': title,
      'description': description,
      'reward': reward,
      'durationDays': durationDays,
      'endDate': end,
    });
  }

  /// Persists the announced winner on the goal and notifies every member.
  Future<void> announceWinner(
    Goal goal, {
    required String winnerUid,
    required String winnerName,
    required int points,
  }) async {
    await _goals.child(goal.id).update({
      'winnerUid': winnerUid,
      'winnerName': winnerName,
      'winnerPoints': points,
      'winnerAnnouncedAt': ServerValue.timestamp,
    });
    for (final m in goal.members) {
      await addNotification(
        m.uid,
        title: 'Winner announced 🏆',
        message: m.uid == winnerUid
            ? 'You won “${goal.title}”! Congratulations 🎉'
            : '$winnerName won “${goal.title}”.',
        type: 'winner',
      );
    }
  }

  // --- Daily progress -----------------------------------------------------

  /// Records a participant's check-in for [dateKey] (one per day; the UI
  /// prevents overwriting an existing entry).
  Future<void> setDaily(
    String goalId,
    String uid,
    String dateKey,
    bool completed,
  ) {
    return _progress(goalId).child('$uid/$dateKey').set({
      'status': completed ? 'completed' : 'failed',
      'points': completed ? 1 : 0,
      'ts': ServerValue.timestamp,
    });
  }

  /// Streams the current user's entries for a goal, keyed by date.
  Stream<Map<String, DailyEntry>> watchMyEntries(String goalId, String uid) {
    return _progress(goalId).child(uid).onValue.map((e) {
      final v = e.snapshot.value;
      final out = <String, DailyEntry>{};
      if (v is Map) {
        v.forEach((k, val) {
          if (val is Map) out['$k'] = DailyEntry.fromMap('$k', val);
        });
      }
      return out;
    });
  }

  /// Streams every member's entries for a goal (for the leaderboard),
  /// as `{uid: {dateKey: entry}}`.
  Stream<Map<String, Map<String, DailyEntry>>> watchAllProgress(String goalId) {
    return _progress(goalId).onValue.map((e) {
      final v = e.snapshot.value;
      final out = <String, Map<String, DailyEntry>>{};
      if (v is Map) {
        v.forEach((uid, days) {
          if (days is Map) {
            final m = <String, DailyEntry>{};
            days.forEach((k, val) {
              if (val is Map) m['$k'] = DailyEntry.fromMap('$k', val);
            });
            out['$uid'] = m;
          }
        });
      }
      return out;
    });
  }

  // --- Invitations --------------------------------------------------------

  Future<void> sendInvite({
    required Goal goal,
    required String fromUid,
    required String fromName,
    required AppUser toUser,
  }) async {
    final invite = Invite(
      id: '',
      goalId: goal.id,
      goalTitle: goal.title,
      fromUid: fromUid,
      fromName: fromName,
      toUid: toUser.uid,
      toEmail: toUser.email,
    );
    final ref = _invites.push();
    await ref.set({...invite.toMap(), 'createdAt': ServerValue.timestamp});
    await addNotification(
      toUser.uid,
      title: 'New challenge invite',
      message: '$fromName invited you to “${goal.title}”.',
      type: 'invite',
      inviteId: ref.key,
    );
  }

  Future<Invite?> getInvite(String id) async {
    final snap = await _invites.child(id).get();
    final v = snap.value;
    return v is Map ? Invite.fromMap(id, v) : null;
  }

  Stream<List<Invite>> watchIncomingInvites(String uid) {
    return _invites.orderByChild('toUid').equalTo(uid).onValue.map((e) {
      final v = e.snapshot.value;
      if (v is! Map) return <Invite>[];
      final list = v.entries
          .where((x) => x.value is Map)
          .map((x) => Invite.fromMap(x.key as String, x.value as Map))
          .where((i) => i.isPending)
          .toList();
      list.sort((a, b) => (b.createdAt ?? 0).compareTo(a.createdAt ?? 0));
      return list;
    });
  }

  Future<void> acceptInvite(Invite invite, AppUser me) async {
    await _invites.child(invite.id).update({'status': 'accepted'});
    await addMember(invite.goalId, me);
    await addNotification(
      invite.fromUid,
      title: 'Someone joined',
      message: '${me.displayName} joined “${invite.goalTitle}”.',
      type: 'joined',
    );
  }

  Future<void> declineInvite(String inviteId) =>
      _invites.child(inviteId).update({'status': 'declined'});

  // --- Notifications ------------------------------------------------------

  Future<void> addNotification(
    String uid, {
    required String title,
    required String message,
    String type = 'info',
    String? inviteId,
  }) async {
    await _notifs(uid).push().set({
      'title': title,
      'message': message,
      'read': false,
      'type': type,
      'inviteId': ?inviteId,
      'createdAt': ServerValue.timestamp,
    });
  }

  Stream<List<AppNotification>> watchNotifications(String uid) {
    return _notifs(uid).onValue.map((e) {
      final v = e.snapshot.value;
      if (v is! Map) return <AppNotification>[];
      final list = v.entries
          .where((x) => x.value is Map)
          .map((x) => AppNotification.fromMap(x.key as String, x.value as Map))
          .toList();
      list.sort((a, b) => (b.createdAt ?? 0).compareTo(a.createdAt ?? 0));
      return list;
    });
  }

  Future<void> markNotificationRead(String uid, String id) =>
      _notifs(uid).child(id).update({'read': true});

  // --- Forum --------------------------------------------------------------

  DatabaseReference get _posts => _root.child('forumPosts');
  DatabaseReference _comments(String postId) =>
      _root.child('forumComments/$postId');

  Future<String> createPost({
    required String authorUid,
    required String authorName,
    required String text,
    required PostVisibility visibility,
    Goal? goal,
  }) async {
    final ref = _posts.push();
    await ref.set({
      'authorUid': authorUid,
      'authorName': authorName,
      'text': text,
      'visibility': visibilityToString(visibility),
      if (goal != null) 'goalId': goal.id,
      if (goal != null) 'goalTitle': goal.title,
      if (goal != null) 'goalOwnerUid': goal.ownerId,
      'commentCount': 0,
      'createdAt': ServerValue.timestamp,
    });
    return ref.key!;
  }

  /// Streams all posts, newest first. Visibility filtering is applied by the UI
  /// (public posts are visible to all; "friends" posts to co-members).
  Stream<List<ForumPost>> watchPosts() {
    return _posts.onValue.map((e) {
      final v = e.snapshot.value;
      if (v is! Map) return <ForumPost>[];
      final list = v.entries
          .where((x) => x.value is Map)
          .map((x) => ForumPost.fromMap(x.key as String, x.value as Map))
          .toList();
      list.sort((a, b) => (b.createdAt ?? 0).compareTo(a.createdAt ?? 0));
      return list;
    });
  }

  Future<void> toggleLike(String postId, String uid, bool like) {
    final ref = _posts.child('$postId/likes/$uid');
    return like ? ref.set(true) : ref.remove();
  }

  Future<void> editPost(String postId, String text) =>
      _posts.child(postId).update({
        'text': text,
        'editedAt': ServerValue.timestamp,
      });

  Future<void> deletePost(String postId) async {
    await _posts.child(postId).remove();
    await _comments(postId).remove();
  }

  /// Records a report against a post (one per reporter) for moderation review.
  Future<void> reportPost(String postId, String reporterUid) =>
      _root.child('forumReports/$postId/$reporterUid').set({
        'createdAt': ServerValue.timestamp,
      });

  Future<void> addComment({
    required String postId,
    required String authorUid,
    required String authorName,
    required String text,
  }) async {
    await _comments(postId).push().set({
      'authorUid': authorUid,
      'authorName': authorName,
      'text': text,
      'createdAt': ServerValue.timestamp,
    });
    await _posts.child('$postId/commentCount').set(ServerValue.increment(1));
  }

  Stream<List<ForumComment>> watchComments(String postId) {
    return _comments(postId).onValue.map((e) {
      final v = e.snapshot.value;
      if (v is! Map) return <ForumComment>[];
      final list = v.entries
          .where((x) => x.value is Map)
          .map((x) => ForumComment.fromMap(x.key as String, x.value as Map))
          .toList();
      list.sort((a, b) => (a.createdAt ?? 0).compareTo(b.createdAt ?? 0));
      return list;
    });
  }

  /// Sends a "request to join" for a goal shared in a forum post: notifies the
  /// goal's owner so they can invite the requester.
  Future<void> requestToJoinGoal({
    required ForumPost post,
    required AppUser requester,
  }) async {
    final ownerUid = post.goalOwnerUid;
    if (ownerUid.isEmpty) return;
    await _root.child('joinRequests/${post.goalId}/${requester.uid}').set({
      'name': requester.displayName,
      'email': requester.email,
      'createdAt': ServerValue.timestamp,
    });
    await addNotification(
      ownerUid,
      title: 'Request to join',
      message: '${requester.displayName} asked to join “${post.goalTitle}”.',
      type: 'join_request',
    );
  }
}
