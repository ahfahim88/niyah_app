import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/forum_post.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/avatar_stack.dart';
import 'forum_time.dart';

/// Full-thread view for a single post with a live comment list and composer.
class PostCommentsScreen extends StatefulWidget {
  const PostCommentsScreen({super.key, required this.post});
  final ForumPost? post;

  @override
  State<PostCommentsScreen> createState() => _PostCommentsScreenState();
}

class _PostCommentsScreenState extends State<PostCommentsScreen> {
  final _input = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final post = widget.post;
    final user = AuthService.instance.currentUser;
    final text = _input.text.trim();
    if (post == null || user == null || text.isEmpty) return;
    setState(() => _sending = true);
    try {
      final profile = await DatabaseService.instance.getUser(user.uid);
      final name = profile?.displayName ??
          ((user.email?.contains('@') ?? false)
              ? user.email!.split('@').first
              : 'Member');
      await DatabaseService.instance.addComment(
        postId: post.id,
        authorUid: user.uid,
        authorName: name,
        text: text,
      );
      _input.clear();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageH,
                AppSpacing.gap16,
                AppSpacing.pageH,
                0,
              ),
              child: AppTopBar(title: 'Comments'),
            ),
            Expanded(
              child: post == null
                  ? Center(
                      child: Text('This post is no longer available.',
                          style: AppTextStyles.body(color: AppColors.muted)),
                    )
                  : StreamBuilder<List<ForumComment>>(
                      stream:
                          DatabaseService.instance.watchComments(post.id),
                      builder: (context, snapshot) {
                        final comments =
                            snapshot.data ?? const <ForumComment>[];
                        return ListView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.pageH,
                            AppSpacing.gap16,
                            AppSpacing.pageH,
                            AppSpacing.gap16,
                          ),
                          children: [
                            _PostSummary(post: post),
                            const SizedBox(height: AppSpacing.gap16),
                            Text('${comments.length} '
                                'comment${comments.length == 1 ? '' : 's'}',
                                style: AppTextStyles.h3()),
                            const SizedBox(height: AppSpacing.gap8),
                            if (comments.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.gap16),
                                child: Text('Be the first to comment.',
                                    style: AppTextStyles.body(
                                        color: AppColors.muted)),
                              ),
                            ...comments.map((c) => _CommentTile(comment: c)),
                          ],
                        );
                      },
                    ),
            ),
            if (post != null) _Composer(
              controller: _input,
              sending: _sending,
              onSend: _send,
            ),
          ],
        ),
      ),
    );
  }
}

class _PostSummary extends StatelessWidget {
  const _PostSummary({required this.post});
  final ForumPost post;

  @override
  Widget build(BuildContext context) {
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
              const AvatarCircle(size: 36),
              const SizedBox(width: AppSpacing.gap8),
              Expanded(
                child: Text(post.authorDisplay,
                    style: AppTextStyles.h3()),
              ),
              Text(relativeTime(post.createdAt),
                  style: AppTextStyles.body(color: AppColors.muted)),
            ],
          ),
          const SizedBox(height: AppSpacing.gap8),
          Text(post.text, style: AppTextStyles.body()),
        ],
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment});
  final ForumComment comment;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AvatarCircle(size: 32),
          const SizedBox(width: AppSpacing.gap8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(comment.authorDisplay,
                        style: AppTextStyles.h3().copyWith(
                            fontWeight: FontWeight.w600)),
                    const SizedBox(width: AppSpacing.gap8),
                    Text(relativeTime(comment.createdAt),
                        style: AppTextStyles.body(color: AppColors.muted)
                            .copyWith(fontSize: 13)),
                  ],
                ),
                Text(comment.text, style: AppTextStyles.body()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.sending,
    required this.onSend,
  });
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageH,
        AppSpacing.gap8,
        AppSpacing.pageH,
        AppSpacing.gap8 + MediaQuery.of(context).viewInsets.bottom,
      ),
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                cursorColor: AppColors.primary,
                style: AppTextStyles.body(),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.background,
                  hintText: 'Add a comment…',
                  hintStyle: AppTextStyles.body(color: AppColors.muted),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.gap8),
            Material(
              color: AppColors.primary,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: sending ? null : onSend,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: sending
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.white),
                        )
                      : const Icon(Icons.send, color: AppColors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
