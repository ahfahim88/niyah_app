import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../widgets/avatar_stack.dart';

/// A home-screen goal card: a titled header with member avatars over a tinted
/// inner panel ([body]) that carries the per-goal state.
class GoalCard extends StatelessWidget {
  const GoalCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.onTap,
    this.memberCount = 1,
  });

  final IconData icon;
  final String title;
  final Widget body;
  final VoidCallback? onTap;
  final int memberCount;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gap16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: AppColors.primary, size: 24),
                  const SizedBox(width: AppSpacing.gap8),
                  Expanded(child: Text(title, style: AppTextStyles.h3())),
                  AvatarStack(
                    count: memberCount.clamp(1, 3),
                    size: 30,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gap16),
              body,
            ],
          ),
        ),
      ),
    );
  }
}

/// Tinted inner panel asking the user to confirm today's task.
class TaskPromptPanel extends StatelessWidget {
  const TaskPromptPanel({super.key, this.onNo, this.onYes});

  final VoidCallback? onNo;
  final VoidCallback? onYes;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Did you complete your task today?', style: AppTextStyles.body()),
          const SizedBox(height: AppSpacing.gap12),
          Row(
            children: [
              Expanded(
                child: _PillButton(
                  label: 'No',
                  color: const Color(0xFFBDBDBD),
                  onTap: onNo,
                ),
              ),
              const SizedBox(width: AppSpacing.gap12),
              Expanded(
                child: _PillButton(
                  label: 'Yes',
                  color: AppColors.primary,
                  onTap: onYes,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tinted inner panel showing a status icon + message (done / winner).
class StatusPanel extends StatelessWidget {
  const StatusPanel({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: AppSpacing.gap8),
          Expanded(child: Text(message, style: AppTextStyles.body())),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.gap16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, required this.color, this.onTap});

  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Center(
            child: Text(label, style: AppTextStyles.h3(color: AppColors.white)),
          ),
        ),
      ),
    );
  }
}
