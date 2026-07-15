import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/or_divider.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/social_button.dart';

/// Register with full name + mobile number.
class CreateAccountScreen extends StatelessWidget {
  const CreateAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Create Account',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppTextField(label: 'Full Name', hint: 'Enter full name'),
          const SizedBox(height: AppSpacing.gap12),
          _MobileNumberField(),
          const SizedBox(height: AppSpacing.gap24),
          PrimaryButton(
            label: 'Next',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.verifyNumber),
          ),
          const SizedBox(height: AppSpacing.gap32),
          const OrDivider(),
          const SizedBox(height: AppSpacing.gap32),
          SocialButton(
            iconAsset: 'assets/icons/ic_email.svg',
            label: 'Continue with email',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.createAccountEmail),
          ),
          const SizedBox(height: AppSpacing.gap12),
          SocialButton(
            iconAsset: 'assets/icons/ic_google.svg',
            label: 'Continue with Google',
            onPressed: () {},
          ),
          const SizedBox(height: AppSpacing.gap12),
          SocialButton(
            iconAsset: 'assets/icons/ic_facebook.svg',
            label: 'Continue with Facebook',
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

/// "Mobile Number" label over a [country-code box | number input] row.
class _MobileNumberField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.radius);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gap8),
          child: Text('Mobile Number', style: AppTextStyles.h3()),
        ),
        const SizedBox(height: AppSpacing.gap4),
        Row(
          children: [
            Container(
              height: AppSpacing.fieldHeight,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: radius,
              ),
              child: Row(
                children: [
                  Text('+880', style: AppTextStyles.body()),
                  const Icon(Icons.keyboard_arrow_down, size: 20),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.gap12),
            Expanded(
              child: SizedBox(
                height: AppSpacing.fieldHeight,
                child: TextField(
                  keyboardType: TextInputType.phone,
                  style: AppTextStyles.body(),
                  cursorColor: AppColors.primary,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.surface,
                    hintText: 'Enter Mobile Number',
                    hintStyle: AppTextStyles.body(color: AppColors.muted),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 17),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: radius,
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: radius,
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 2,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: radius,
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
