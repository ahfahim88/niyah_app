import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/routing/app_routes.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/or_divider.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/social_button.dart';
import 'create_password_screen.dart';

/// Register with full name + email; the password is set on the next step.
class CreateAccountEmailScreen extends StatefulWidget {
  const CreateAccountEmailScreen({super.key});

  @override
  State<CreateAccountEmailScreen> createState() =>
      _CreateAccountEmailScreenState();
}

class _CreateAccountEmailScreenState extends State<CreateAccountEmailScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _next() {
    final name = _name.text.trim();
    final email = _email.text.trim();
    if (name.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Please enter your name and email.')),
        );
      return;
    }
    Navigator.pushNamed(
      context,
      AppRoutes.createPassword,
      arguments: RegistrationArgs(fullName: name, email: email),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Create Account',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Full Name',
            hint: 'Enter full name',
            controller: _name,
          ),
          const SizedBox(height: AppSpacing.gap12),
          AppTextField(
            label: 'Enter Email',
            hint: 'Enter email',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSpacing.gap24),
          PrimaryButton(label: 'Next', onPressed: _next),
          const SizedBox(height: AppSpacing.gap32),
          const OrDivider(),
          const SizedBox(height: AppSpacing.gap32),
          SocialButton(
            iconAsset: 'assets/icons/ic_phone.svg',
            label: 'Continue with phone',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.createAccount),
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
