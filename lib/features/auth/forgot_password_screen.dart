import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/routing/app_routes.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/primary_button.dart';

/// Reset password — request an OTP via email or phone.
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key, required this.byEmail});

  final bool byEmail;

  @override
  Widget build(BuildContext context) {
    final masked = byEmail ? 'ma******@gmail.com' : '+880******90';
    return AuthScaffold(
      title: 'Reset Password',
      subtitle: 'Enter your $masked\nfor reset your password',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: byEmail ? 'Email' : 'Phone Number',
            hint: byEmail ? 'Enter your email' : 'Enter your phone number',
            keyboardType:
                byEmail ? TextInputType.emailAddress : TextInputType.phone,
          ),
          const SizedBox(height: AppSpacing.gap24),
          PrimaryButton(
            label: 'Next',
            onPressed: () => Navigator.pushNamed(
              context,
              byEmail ? AppRoutes.verifyEmail : AppRoutes.verifyNumber,
            ),
          ),
        ],
      ),
    );
  }
}
