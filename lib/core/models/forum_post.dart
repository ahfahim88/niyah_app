/// Post visibility for the community forum.
enum PostVisibility { public, friends }

PostVisibility visibilityFromString(String? v) =>
    v == 'friends' ? PostVisibility.friends : PostVisibility.public;

String visibilityToString(PostVisibility v) =>
    v == PostVisibility.friends ? 'friends' : 'public';

String visibilityLabel(PostVisibility v) =>
    v == PostVisibility.friends ? 'Friends' : 'Public';

/// A community forum post stored under `/forumPosts/{postId}`.
///
/// A post may optionally reference a goal the author is sharing, which powers
/// the "Request to Join Goal" action for other members.
class ForumPost {
  const ForumPost({
    required this.id,
    required this.authorUid,
    this.authorName = '',
    this.text = '',
    this.visibility = PostVisibility.public,
    this.goalId = '',
    this.goalTitle = '',
    this.goalOwnerUid = '',
    this.createdAt,
    this.editedAt,
    this.likes = const {},
    this.commentCount = 0,
  });

  final String id;
  final String authorUid;
  final String authorName;
  final String text;
  final PostVisibility visibility;

  /// Optional goal this post is sharing.
  final String goalId;
  final String goalTitle;
  final String goalOwnerUid;

  final int? createdAt;
  final int? editedAt;

  /// uid -> true for each user who liked the post.
  final Map<String, bool> likes;
  final int commentCount;

  int get likeCount => likes.length;
  bool likedBy(String uid) => likes[uid] == true;
  bool get hasGoal => goalId.isNotEmpty;
  bool get isEdited => editedAt != null;

  String get authorDisplay =>
      authorName.trim().isNotEmpty ? authorName.trim() : 'Member';

  factory ForumPost.fromMap(String id, Map<dynamic, dynamic> m) {
    final rawLikes = m['likes'];
    final likes = <String, bool>{};
    if (rawLikes is Map) {
      rawLikes.forEach((k, v) {
        if (v == true) likes['$k'] = true;
      });
    }
    return ForumPost(
      id: id,
      authorUid: (m['authorUid'] ?? '') as String,
      authorName: (m['authorName'] ?? '') as String,
      text: (m['text'] ?? '') as String,
      visibility: visibilityFromString(m['visibility'] as String?),
      goalId: (m['goalId'] ?? '') as String,
      goalTitle: (m['goalTitle'] ?? '') as String,
      goalOwnerUid: (m['goalOwnerUid'] ?? '') as String,
      createdAt: (m['createdAt'] as num?)?.toInt(),
      editedAt: (m['editedAt'] as num?)?.toInt(),
      likes: likes,
      commentCount: (m['commentCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// A comment on a forum post, stored under `/forumComments/{postId}/{id}`.
class ForumComment {
  const ForumComment({
    required this.id,
    required this.authorUid,
    this.authorName = '',
    this.text = '',
    this.createdAt,
  });

  final String id;
  final String authorUid;
  final String authorName;
  final String text;
  final int? createdAt;

  String get authorDisplay =>
      authorName.trim().isNotEmpty ? authorName.trim() : 'Member';

  factory ForumComment.fromMap(String id, Map<dynamic, dynamic> m) {
    return ForumComment(
      id: id,
      authorUid: (m['authorUid'] ?? '') as String,
      authorName: (m['authorName'] ?? '') as String,
      text: (m['text'] ?? '') as String,
      createdAt: (m['createdAt'] as num?)?.toInt(),
    );
  }
}
