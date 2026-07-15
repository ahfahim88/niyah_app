import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/app_notification.dart';
import '../../core/routing/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/main_scaffold.dart';

/// The notifications feed — driven by live records under /notifications/{uid}.
class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.currentUser?.uid;

    return MainScaffold(
      currentTab: NavTab.notifications,
      gradientHeight: 200,
      body: Column(
        children: [
          const SizedBox(height: AppSpacing.gap16),
          Text('Notifications', style: AppTextStyles.h2(color: AppColors.white)),
          const SizedBox(height: AppSpacing.gap24),
          Expanded(
            child: uid == null
                ? const _Empty()
                : StreamBuilder<List<AppNotification>>(
                    stream: DatabaseService.instance.watchNotifications(uid),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        );
                      }
                      final items = snapshot.data ?? const [];
                      if (items.isEmpty) return const _Empty();
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.pageH,
                          0,
                          AppSpacing.pageH,
                          AppSpacing.gap24,
                        ),
                        itemCount: items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.gap16),
                        itemBuilder: (_, i) =>
                            _NotificationCard(uid: uid, item: items[i]),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();
  @override
  Widget build(BuildContext context) => Center(
    child: Text('No notifications yet.',
        style: AppTextStyles.body(color: AppColors.muted)),
  );
}

IconData _iconFor(String type) {
  switch (type) {
    case 'invite':
      return Icons.group_add_outlined;
    case 'joined':
      return Icons.person_add_alt_1_outlined;
    case 'goal_created':
      return Icons.flag_outlined;
    case 'finished':
      return Icons.emoji_events_outlined;
    default:
      return Icons.notifications_none_rounded;
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.uid, required this.item});
  final String uid;
  final AppNotification item;

  @override
  Widget build(BuildContext context) {
    final isInvite = item.type == 'invite' && item.inviteId != null;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          DatabaseService.instance.markNotificationRead(uid, item.id);
          if (isInvite) {
            Navigator.pushNamed(
              context,
              AppRoutes.inviteDetails,
              arguments: item.inviteId,
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gap16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(_iconFor(item.type),
                    color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: AppSpacing.gap12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: AppTextStyles.h3()),
                    const SizedBox(height: 2),
                    Text(item.message,
                        style: AppTextStyles.body(color: AppColors.muted)),
                  ],
                ),
              ),
              if (isInvite)
                const Icon(Icons.chevron_right,
                    color: AppColors.muted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
