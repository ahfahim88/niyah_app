import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/app_user.dart';
import '../../core/routing/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/main_scaffold.dart';
import '../../widgets/primary_button.dart';

/// User profile with personal information, edit and log-out actions.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await AuthService.instance.signOut();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.splash,
      (route) => false,
    );
  }

  Future<void> _edit(BuildContext context, AppUser current) async {
    final nameC = TextEditingController(text: current.name);
    final phoneC = TextEditingController(text: current.phone);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit Profile', style: AppTextStyles.h2()),
            const SizedBox(height: AppSpacing.gap16),
            _SheetField(label: 'Full Name', controller: nameC),
            const SizedBox(height: AppSpacing.gap12),
            _SheetField(
              label: 'Mobile Number',
              controller: phoneC,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: AppSpacing.gap24),
            PrimaryButton(
              label: 'Save changes',
              onPressed: () => Navigator.pop(ctx, true),
            ),
            const SizedBox(height: AppSpacing.gap8),
          ],
        ),
      ),
    );
    if (saved == true) {
      await DatabaseService.instance.saveProfile(
        current.copyWith(name: nameC.text.trim(), phone: phoneC.text.trim()),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated')),
        );
      }
    }
    nameC.dispose();
    phoneC.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authUser = AuthService.instance.currentUser;
    final uid = authUser?.uid;
    final authEmail = authUser?.email ?? '';

    return MainScaffold(
      currentTab: NavTab.profile,
      gradientHeight: 320,
      body: StreamBuilder<AppUser?>(
        stream: uid == null
            ? const Stream.empty()
            : DatabaseService.instance.watchProfile(uid),
        builder: (context, snapshot) {
          final profile = snapshot.data ??
              AppUser(uid: uid ?? '', email: authEmail);
          final email = profile.email.isNotEmpty ? profile.email : authEmail;
          final name = profile.displayName;
          final phone = profile.phone.trim().isNotEmpty
              ? profile.phone
              : 'Not added';

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageH,
              AppSpacing.gap16,
              AppSpacing.pageH,
              AppSpacing.gap24,
            ),
            children: [
              Center(
                child: Text('Profile',
                    style: AppTextStyles.h2(color: AppColors.white)),
              ),
              const SizedBox(height: AppSpacing.gap24),
              const Center(child: _ProfileAvatar()),
              const SizedBox(height: AppSpacing.gap16),
              Center(child: Text(name, style: AppTextStyles.h1())),
              const SizedBox(height: AppSpacing.gap32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Personal Information', style: AppTextStyles.h2()),
                  TextButton.icon(
                    onPressed: () => _edit(context, profile),
                    icon: const Icon(Icons.edit_outlined,
                        size: 18, color: AppColors.primary),
                    label: Text('Edit',
                        style: AppTextStyles.h3(color: AppColors.primary)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gap8),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(label: 'Mobile Number', value: phone),
                    const Divider(height: 28, color: AppColors.divider),
                    _InfoRow(label: 'Email Address', value: email),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.gap32),
              _LogOutButton(onTap: () => _logout(context)),
            ],
          );
        },
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  const _SheetField({
    required this.label,
    required this.controller,
    this.keyboardType,
  });
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gap8),
          child: Text(label, style: AppTextStyles.h3()),
        ),
        const SizedBox(height: AppSpacing.gap4),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          cursorColor: AppColors.primary,
          style: AppTextStyles.body(),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.background,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      height: 130,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 3),
      ),
      clipBehavior: Clip.antiAlias,
      child: Icon(Icons.person,
          size: 96, color: AppColors.primary.withValues(alpha: 0.85)),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.body(color: AppColors.muted)),
        const SizedBox(height: AppSpacing.gap4),
        Text(value,
            style: AppTextStyles.h3().copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _LogOutButton extends StatelessWidget {
  const _LogOutButton({this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final red = Theme.of(context).colorScheme.error;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.logout, color: red, size: 22),
              const SizedBox(width: AppSpacing.gap8),
              Text('Log Out', style: AppTextStyles.h3(color: red)),
            ],
          ),
        ),
      ),
    );
  }
}
