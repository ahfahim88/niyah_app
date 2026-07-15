import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/app_user.dart';
import '../../core/models/goal.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/avatar_stack.dart';

/// Share a goal: search by email + a live friend list, each with a working
/// "Send Invite" that writes a real invitation to the database.
class InvitePeopleScreen extends StatefulWidget {
  const InvitePeopleScreen({super.key, required this.goal});

  final Goal? goal;

  @override
  State<InvitePeopleScreen> createState() => _InvitePeopleScreenState();
}

class _InvitePeopleScreenState extends State<InvitePeopleScreen> {
  final _email = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  String get _link => 'https://niyyah.app/goal/${widget.goal?.id ?? ''}';

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendToEmail() async {
    final email = _email.text.trim();
    if (email.isEmpty) return _snack('Enter an email or username.');
    setState(() => _sending = true);
    final user = await DatabaseService.instance.findUserByEmail(email);
    if (user == null) {
      if (mounted) setState(() => _sending = false);
      return _snack('No registered user found with “$email”.');
    }
    await _invite(user);
    _email.clear();
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _invite(AppUser user) async {
    final goal = widget.goal;
    final me = AuthService.instance.currentUser;
    if (goal == null || me == null) {
      return _snack('Open a goal first to invite people to it.');
    }
    if (user.uid == me.uid) {
      // Self-invite is allowed (handy for trying the flow) but note it.
    }
    final fromName = (me.email != null && me.email!.contains('@'))
        ? me.email!.split('@').first
        : 'Someone';
    try {
      await DatabaseService.instance.sendInvite(
        goal: goal,
        fromUid: me.uid,
        fromName: fromName,
        toUser: user,
      );
      _snack('Invitation sent to ${user.email} ✅');
    } catch (_) {
      _snack('Could not send the invite. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUid = AuthService.instance.currentUser?.uid ?? '';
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
              child: AppTopBar(title: 'Invite People'),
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
                  Text(
                    'You can add one or multiple peole',
                    style: AppTextStyles.h1().copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: AppSpacing.gap8),
                  Text(
                    'Once they register using your link and complete their '
                    'account they can join the goal with you.',
                    style: AppTextStyles.body(color: AppColors.muted),
                  ),
                  const SizedBox(height: AppSpacing.gap24),
                  _SearchInviteField(
                    controller: _email,
                    sending: _sending,
                    onSend: _sendToEmail,
                  ),
                  const SizedBox(height: AppSpacing.gap24),
                  _FriendsList(myUid: myUid, onInvite: _invite),
                  const SizedBox(height: AppSpacing.gap8),
                  const Divider(color: AppColors.divider),
                  const SizedBox(height: AppSpacing.gap24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _DarkPill(
                        icon: Icons.link,
                        label: 'Copy link',
                        onTap: () async {
                          await Clipboard.setData(ClipboardData(text: _link));
                          _snack('Link copied to clipboard');
                        },
                      ),
                      const SizedBox(width: AppSpacing.gap16),
                      _DarkPill(
                        icon: Icons.ios_share,
                        label: 'Share',
                        onTap: () async {
                          await Clipboard.setData(ClipboardData(text: _link));
                          _snack('Link ready to share: $_link');
                        },
                      ),
                    ],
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

class _FriendsList extends StatelessWidget {
  const _FriendsList({required this.myUid, required this.onInvite});

  final String myUid;
  final ValueChanged<AppUser> onInvite;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AppUser>>(
      stream: DatabaseService.instance.watchUsers(myUid),
      builder: (context, snapshot) {
        final users = snapshot.data ?? const [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(child: Divider(color: AppColors.divider)),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gap12,
                  ),
                  child: Text(
                    'Invite friends (${users.length})',
                    style: AppTextStyles.body(color: AppColors.muted),
                  ),
                ),
                const Expanded(child: Divider(color: AppColors.divider)),
              ],
            ),
            const SizedBox(height: AppSpacing.gap16),
            if (users.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No other registered users yet.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body(color: AppColors.muted),
                ),
              ),
            ...users.map(
              (u) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.gap16),
                child: _FriendRow(user: u, onInvite: () => onInvite(u)),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SearchInviteField extends StatelessWidget {
  const _SearchInviteField({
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
      height: 60,
      padding: const EdgeInsets.only(left: 17, right: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              style: AppTextStyles.body(),
              cursorColor: AppColors.primary,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Email or username',
                hintStyle: AppTextStyles.body(color: AppColors.muted),
              ),
            ),
          ),
          _SendInviteButton(dark: true, loading: sending, onTap: onSend),
        ],
      ),
    );
  }
}

class _FriendRow extends StatelessWidget {
  const _FriendRow({required this.user, required this.onInvite});

  final AppUser user;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final name = user.displayName;
    return Row(
      children: [
        const AvatarCircle(size: 44),
        const SizedBox(width: AppSpacing.gap12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AppTextStyles.h3().copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                user.email,
                style: AppTextStyles.body(color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.gap8),
        _SendInviteButton(dark: false, loading: false, onTap: onInvite),
      ],
    );
  }
}

class _SendInviteButton extends StatelessWidget {
  const _SendInviteButton({
    required this.dark,
    required this.loading,
    this.onTap,
  });

  final bool dark;
  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: dark ? AppColors.ink : const Color(0xFFE5E5E5),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: loading ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                )
              : Text(
                  'Send Invite',
                  style: AppTextStyles.h3(
                    color: dark ? AppColors.white : AppColors.black,
                  ),
                ),
        ),
      ),
    );
  }
}

class _DarkPill extends StatelessWidget {
  const _DarkPill({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ink,
      borderRadius: BorderRadius.circular(40),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.white, size: 18),
              const SizedBox(width: AppSpacing.gap8),
              Text(label, style: AppTextStyles.h3(color: AppColors.white)),
            ],
          ),
        ),
      ),
    );
  }
}
