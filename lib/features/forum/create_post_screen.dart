import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/goal.dart';
import '../../core/models/forum_post.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/primary_button.dart';

/// Compose a new community post: share progress, pick visibility, and
/// optionally attach one of your goals so others can request to join it.
class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _text = TextEditingController();
  PostVisibility _visibility = PostVisibility.public;
  Goal? _goal;
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    final user = AuthService.instance.currentUser;
    if (user == null) return _snack('You need to be signed in.');
    if (_text.text.trim().isEmpty) return _snack('Write something to share.');
    setState(() => _saving = true);
    try {
      final profile = await DatabaseService.instance.getUser(user.uid);
      final name = profile?.displayName ??
          ((user.email?.contains('@') ?? false)
              ? user.email!.split('@').first
              : 'Member');
      await DatabaseService.instance.createPost(
        authorUid: user.uid,
        authorName: name,
        text: _text.text.trim(),
        visibility: _visibility,
        goal: _goal,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Posted to the community 🎉')),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        _snack('Could not post. Please try again.');
      }
    }
  }

  void _snack(String m) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.currentUser?.uid;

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
              child: AppTopBar(title: 'New Post'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageH,
                  AppSpacing.gap24,
                  AppSpacing.pageH,
                  AppSpacing.gap24,
                ),
                children: [
                  AppTextField(
                    label: 'Share your progress',
                    hint: 'What have you achieved today?',
                    controller: _text,
                    maxLines: 5,
                    textInputAction: TextInputAction.newline,
                  ),
                  const SizedBox(height: AppSpacing.gap16),
                  Text('Who can see this?', style: AppTextStyles.h3()),
                  const SizedBox(height: AppSpacing.gap8),
                  Row(
                    children: [
                      _VisibilityChip(
                        label: 'Public',
                        selected: _visibility == PostVisibility.public,
                        onTap: () => setState(
                            () => _visibility = PostVisibility.public),
                      ),
                      const SizedBox(width: AppSpacing.gap12),
                      _VisibilityChip(
                        label: 'Friends',
                        selected: _visibility == PostVisibility.friends,
                        onTap: () => setState(
                            () => _visibility = PostVisibility.friends),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.gap16),
                  Text('Attach a goal (optional)',
                      style: AppTextStyles.h3()),
                  const SizedBox(height: AppSpacing.gap8),
                  if (uid != null)
                    StreamBuilder<List<Goal>>(
                      stream: DatabaseService.instance.watchUserGoals(uid),
                      builder: (context, snapshot) {
                        final goals = snapshot.data ?? const <Goal>[];
                        return _GoalPicker(
                          goals: goals,
                          selected: _goal,
                          onChanged: (g) => setState(() => _goal = g),
                        );
                      },
                    ),
                  const SizedBox(height: AppSpacing.gap32),
                  PrimaryButton(
                    label: 'Post',
                    loading: _saving,
                    onPressed: _post,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisibilityChip extends StatelessWidget {
  const _VisibilityChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(40),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                label == 'Public' ? Icons.public : Icons.group_outlined,
                size: 18,
                color: selected ? AppColors.white : AppColors.black,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.body(
                  color: selected ? AppColors.white : AppColors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalPicker extends StatelessWidget {
  const _GoalPicker({
    required this.goals,
    required this.selected,
    required this.onChanged,
  });
  final List<Goal> goals;
  final Goal? selected;
  final ValueChanged<Goal?> onChanged;

  @override
  Widget build(BuildContext context) {
    if (goals.isEmpty) {
      return Text('You have no goals to attach yet.',
          style: AppTextStyles.body(color: AppColors.muted));
    }
    // Keep the selected value valid against the live list.
    final value =
        goals.any((g) => g.id == selected?.id) ? selected : null;
    return Container(
      height: AppSpacing.fieldHeight,
      padding: const EdgeInsets.symmetric(horizontal: 17),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Goal?>(
          value: value,
          isExpanded: true,
          hint: Text('None', style: AppTextStyles.body(color: AppColors.muted)),
          icon: const Icon(Icons.keyboard_arrow_down),
          style: AppTextStyles.body(),
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          items: [
            DropdownMenuItem<Goal?>(
              value: null,
              child: Text('None',
                  style: AppTextStyles.body(color: AppColors.muted)),
            ),
            ...goals.map(
              (g) => DropdownMenuItem<Goal?>(
                value: g,
                child: Text(g.title,
                    style: AppTextStyles.body(), overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
