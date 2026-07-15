import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/app_user.dart';
import '../../core/models/invite.dart';
import '../../core/routing/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/avatar_stack.dart';

/// Incoming goal invitation (loaded by id) with a working accept / decline.
class InviteDetailsScreen extends StatefulWidget {
  const InviteDetailsScreen({super.key, required this.inviteId});
  final String? inviteId;

  @override
  State<InviteDetailsScreen> createState() => _InviteDetailsScreenState();
}

class _InviteDetailsScreenState extends State<InviteDetailsScreen> {
  Invite? _invite;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.inviteId == null) {
      setState(() => _loading = false);
      return;
    }
    final invite = await DatabaseService.instance.getInvite(widget.inviteId!);
    if (mounted) {
      setState(() {
        _invite = invite;
        _loading = false;
      });
    }
  }

  Future<void> _join() async {
    final invite = _invite;
    final user = AuthService.instance.currentUser;
    if (invite == null || user == null) return;
    setState(() => _busy = true);
    try {
      final me = await DatabaseService.instance.getUser(user.uid) ??
          AppUser(uid: user.uid, email: user.email ?? '');
      await DatabaseService.instance.acceptInvite(invite, me);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('You joined “${invite.goalTitle}” 🎉')),
      );
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.home,
        (route) => false,
      );
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not join. Try again.')),
        );
      }
    }
  }

  Future<void> _cancel() async {
    final invite = _invite;
    if (invite != null) {
      await DatabaseService.instance.declineInvite(invite.id);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final invite = _invite;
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
              child: AppTopBar(title: 'Goal Invite'),
            ),
            Expanded(
              child: _loading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary),
                    )
                  : invite == null || !invite.isPending
                      ? Center(
                          child: Text(
                            'This invitation is no longer available.',
                            style: AppTextStyles.body(color: AppColors.muted),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.pageH,
                            AppSpacing.gap24,
                            AppSpacing.pageH,
                            AppSpacing.gap24,
                          ),
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.flag_outlined,
                                    color: AppColors.primary, size: 24),
                                const SizedBox(width: AppSpacing.gap8),
                                Expanded(
                                  child: Text(invite.goalTitle,
                                      style: AppTextStyles.h3()),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.gap16),
                            Text('Invited by:', style: AppTextStyles.h3()),
                            const SizedBox(height: AppSpacing.gap12),
                            Row(
                              children: [
                                const AvatarCircle(size: 32),
                                const SizedBox(width: AppSpacing.gap12),
                                Text(
                                  invite.fromName,
                                  style:
                                      AppTextStyles.body(color: AppColors.muted),
                                ),
                              ],
                            ),
                          ],
                        ),
            ),
            if (!_loading && invite != null && invite.isPending)
              _InviteActionCard(
                inviter: invite.fromName,
                busy: _busy,
                onCancel: _cancel,
                onJoin: _join,
              ),
          ],
        ),
      ),
    );
  }
}

class _InviteActionCard extends StatelessWidget {
  const _InviteActionCard({
    required this.inviter,
    required this.busy,
    this.onCancel,
    this.onJoin,
  });

  final String inviter;
  final bool busy;
  final VoidCallback? onCancel;
  final VoidCallback? onJoin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                style: AppTextStyles.h3(),
                children: [
                  TextSpan(
                    text: inviter,
                    style:
                        AppTextStyles.h3().copyWith(fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(
                    text: ' invited you to join this goal. Want to join?',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.gap16),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    label: 'Cancel',
                    color: const Color(0xFFBDBDBD),
                    onTap: busy ? null : onCancel,
                  ),
                ),
                const SizedBox(width: AppSpacing.gap12),
                Expanded(
                  child: _ActionButton(
                    label: 'Join',
                    color: AppColors.primary,
                    loading: busy,
                    onTap: busy ? null : onJoin,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.color,
    this.onTap,
    this.loading = false,
  });
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                : Text(label, style: AppTextStyles.h3(color: AppColors.white)),
          ),
        ),
      ),
    );
  }
}
