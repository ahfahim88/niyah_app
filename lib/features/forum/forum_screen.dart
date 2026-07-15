import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/app_user.dart';
import '../../core/models/forum_post.dart';
import '../../core/models/goal.dart';
import '../../core/routing/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/avatar_stack.dart';
import '../../widgets/main_scaffold.dart';
import 'forum_time.dart';

/// Community forum: a live feed of posts with likes, comments, goal-sharing
/// and a create-post action. Visibility rules are applied on the client.
class ForumScreen extends StatelessWidget {
  const ForumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.currentUser?.uid;

    return MainScaffold(
      currentTab: NavTab.forum,
      gradientHeight: 180,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.forumCreate),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.edit_outlined, color: AppColors.white),
        label: Text('Post', style: AppTextStyles.h3(color: AppColors.white)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageH,
              AppSpacing.gap16,
              AppSpacing.pageH,
              AppSpacing.gap8,
            ),
            child: Row(
              children: [
                Text('Community', style: AppTextStyles.h1()),
                const Spacer(),
                const Icon(Icons.forum_outlined, color: AppColors.primary),
              ],
            ),
          ),
          Expanded(
            child: uid == null
                ? _empty('Sign in to see the community feed.')
                : _Feed(uid: uid),
          ),
        ],
      ),
    );
  }

  static Widget _empty(String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gap24),
          child: Text(message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body(color: AppColors.muted)),
        ),
      );
}

class _Feed extends StatelessWidget {
  const _Feed({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context) {
    // My goals drive both the "friends" visibility filter and whether the
    // "Request to Join" action should appear for a shared goal.
    return StreamBuilder<List<Goal>>(
      stream: DatabaseService.instance.watchUserGoals(uid),
      builder: (context, goalSnap) {
        final myGoals = goalSnap.data ?? const <Goal>[];
        final myGoalIds = myGoals.map((g) => g.id).toSet();
        final friendUids = <String>{};
        for (final g in myGoals) {
          for (final m in g.members) {
            if (m.uid != uid) friendUids.add(m.uid);
          }
        }

        return StreamBuilder<List<ForumPost>>(
          stream: DatabaseService.instance.watchPosts(),
          builder: (context, postSnap) {
            if (postSnap.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }
            final posts = (postSnap.data ?? const <ForumPost>[]).where((p) {
              if (p.visibility == PostVisibility.public) return true;
              if (p.authorUid == uid) return true;
              return friendUids.contains(p.authorUid); // friends-only
            }).toList();

            if (posts.isEmpty) {
              return ForumScreen._empty(
                'No posts yet.\nBe the first to share your progress!',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageH,
                AppSpacing.gap8,
                AppSpacing.pageH,
                AppSpacing.gap32 + 56,
              ),
              itemCount: posts.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.gap16),
              itemBuilder: (_, i) => _PostCard(
                post: posts[i],
                uid: uid,
                isGoalMember: myGoalIds.contains(posts[i].goalId),
              ),
            );
          },
        );
      },
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    required this.post,
    required this.uid,
    required this.isGoalMember,
  });

  final ForumPost post;
  final String uid;
  final bool isGoalMember;

  bool get _isMine => post.authorUid == uid;

  void _snack(BuildContext context, String m) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _onMenu(BuildContext context, String action) async {
    switch (action) {
      case 'edit':
        await _editPost(context);
        break;
      case 'delete':
        await _deletePost(context);
        break;
      case 'report':
        await _reportPost(context);
        break;
    }
  }

  Future<void> _editPost(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _EditPostSheet(post: post),
    );
  }

  Future<void> _deletePost(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete post?'),
        content: const Text('This will permanently remove your post.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await DatabaseService.instance.deletePost(post.id);
    if (context.mounted) _snack(context, 'Post deleted.');
  }

  Future<void> _reportPost(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report post?'),
        content: const Text(
            'Report this post for review by the moderators?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Report')),
        ],
      ),
    );
    if (ok != true) return;
    await DatabaseService.instance.reportPost(post.id, uid);
    if (context.mounted) {
      _snack(context, 'Reported. Thanks for flagging.');
    }
  }

  Future<void> _requestJoin(BuildContext context) async {
    final me = await DatabaseService.instance.getUser(uid) ??
        AppUser(uid: uid);
    await DatabaseService.instance
        .requestToJoinGoal(post: post, requester: me);
    if (context.mounted) {
      _snack(context, 'Request sent to the goal owner.');
    }
  }

  void _openComments(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.forumComments, arguments: post);
  }

  @override
  Widget build(BuildContext context) {
    final liked = post.likedBy(uid);
    final showRequest = post.hasGoal && !_isMine && !isGoalMember;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.gap16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AvatarCircle(size: 40),
              const SizedBox(width: AppSpacing.gap8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.authorDisplay,
                        style: AppTextStyles.h3()
                            .copyWith(fontWeight: FontWeight.w600)),
                    Row(
                      children: [
                        Text(relativeTime(post.createdAt),
                            style: AppTextStyles.body(color: AppColors.muted)
                                .copyWith(fontSize: 13)),
                        if (post.isEdited)
                          Text(' · edited',
                              style: AppTextStyles.body(color: AppColors.muted)
                                  .copyWith(fontSize: 13)),
                        const SizedBox(width: 6),
                        _VisibilityTag(visibility: post.visibility),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: AppColors.black),
                onSelected: (a) => _onMenu(context, a),
                itemBuilder: (context) => _isMine
                    ? const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(
                            value: 'delete', child: Text('Delete (Manage)')),
                      ]
                    : const [
                        PopupMenuItem(value: 'report', child: Text('Report')),
                      ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gap8),
          Text(post.text, style: AppTextStyles.body()),
          if (post.hasGoal) ...[
            const SizedBox(height: AppSpacing.gap12),
            _GoalChip(title: post.goalTitle),
          ],
          if (showRequest) ...[
            const SizedBox(height: AppSpacing.gap12),
            _RequestJoinButton(onTap: () => _requestJoin(context)),
          ],
          const Divider(height: AppSpacing.gap24, color: AppColors.divider),
          Row(
            children: [
              _ActionIcon(
                icon: liked ? Icons.favorite : Icons.favorite_border,
                color: liked ? const Color(0xFFF94144) : AppColors.black,
                label: '${post.likeCount}',
                onTap: () => DatabaseService.instance
                    .toggleLike(post.id, uid, !liked),
              ),
              const SizedBox(width: AppSpacing.gap24),
              _ActionIcon(
                icon: Icons.mode_comment_outlined,
                color: AppColors.black,
                label: '${post.commentCount}',
                onTap: () => _openComments(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VisibilityTag extends StatelessWidget {
  const _VisibilityTag({required this.visibility});
  final PostVisibility visibility;

  @override
  Widget build(BuildContext context) {
    final isPublic = visibility == PostVisibility.public;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isPublic ? Icons.public : Icons.group_outlined,
              size: 12, color: AppColors.muted),
          const SizedBox(width: 3),
          Text(visibilityLabel(visibility),
              style: AppTextStyles.body(color: AppColors.muted)
                  .copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}

class _GoalChip extends StatelessWidget {
  const _GoalChip({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.flag_outlined, size: 18, color: AppColors.primary),
          const SizedBox(width: AppSpacing.gap8),
          Expanded(
            child: Text(title,
                style: AppTextStyles.body(), overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class _RequestJoinButton extends StatelessWidget {
  const _RequestJoinButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ink,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.group_add_outlined,
                    color: AppColors.white, size: 18),
                const SizedBox(width: AppSpacing.gap8),
                Text('Request to Join Goal',
                    style: AppTextStyles.h3(color: AppColors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 24,
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 6),
          Text(label, style: AppTextStyles.body()),
        ],
      ),
    );
  }
}

/// Bottom-sheet editor for the author's own post.
class _EditPostSheet extends StatefulWidget {
  const _EditPostSheet({required this.post});
  final ForumPost post;

  @override
  State<_EditPostSheet> createState() => _EditPostSheetState();
}

class _EditPostSheetState extends State<_EditPostSheet> {
  late final TextEditingController _text =
      TextEditingController(text: widget.post.text);
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    setState(() => _saving = true);
    try {
      await DatabaseService.instance.editPost(widget.post.id, text);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Edit Post', style: AppTextStyles.h2()),
          const SizedBox(height: AppSpacing.gap16),
          TextField(
            controller: _text,
            minLines: 3,
            maxLines: 6,
            autofocus: true,
            cursorColor: AppColors.primary,
            style: AppTextStyles.body(),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.background,
              contentPadding: const EdgeInsets.all(16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radius),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.gap16),
          SizedBox(
            width: double.infinity,
            child: Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _saving ? null : _save,
                child: SizedBox(
                  height: 52,
                  child: Center(
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: AppColors.white),
                          )
                        : Text('Save changes',
                            style: AppTextStyles.h3(color: AppColors.white)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.gap8),
        ],
      ),
    );
  }
}
