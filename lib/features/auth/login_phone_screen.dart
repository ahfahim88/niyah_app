import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/or_divider.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/social_button.dart';

/// Login with phone number + password, plus social sign-in options.
class LoginPhoneScreen extends StatelessWidget {
  const LoginPhoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Login to Niyyah',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppTextField(
            label: 'Phone Number',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: AppSpacing.gap12),
          const AppTextField(
            label: 'Password',
            hint: 'Enter password',
            isPassword: true,
          ),
          const SizedBox(height: AppSpacing.gap8),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.forgotPasswordPhone,
              ),
              child: Text('Forgot Password?', style: AppTextStyles.body()),
            ),
          ),
          const SizedBox(height: AppSpacing.gap24),
          PrimaryButton(
            label: 'Login',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.homeEmpty),
          ),
          const SizedBox(height: AppSpacing.gap32),
          const OrDivider(),
          const SizedBox(height: AppSpacing.gap32),
          SocialButton(
            iconAsset: 'assets/icons/ic_email.svg',
            label: 'Continue with email',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.loginEmail),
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
