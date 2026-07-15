import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/routing/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/or_divider.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/social_button.dart';

/// Login with email + password (wired to Firebase Auth).
class LoginEmailScreen extends StatefulWidget {
  const LoginEmailScreen({super.key});

  @override
  State<LoginEmailScreen> createState() => _LoginEmailScreenState();
}

class _LoginEmailScreenState extends State<LoginEmailScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      _snack('Please enter your email and password.');
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthService.instance.signIn(_email.text, _password.text);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.home,
        (route) => false,
      );
    } catch (e) {
      if (mounted) _snack(authErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Login to Niyyah',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Email',
            hint: 'Enter your email',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSpacing.gap12),
          AppTextField(
            label: 'Password',
            hint: 'Enter password',
            controller: _password,
            isPassword: true,
          ),
          const SizedBox(height: AppSpacing.gap8),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.forgotPasswordEmail,
              ),
              child: Text('Forgot Password?', style: AppTextStyles.body()),
            ),
          ),
          const SizedBox(height: AppSpacing.gap24),
          PrimaryButton(label: 'Login', loading: _loading, onPressed: _login),
          const SizedBox(height: AppSpacing.gap32),
          const OrDivider(),
          const SizedBox(height: AppSpacing.gap32),
          SocialButton(
            iconAsset: 'assets/icons/ic_phone.svg',
            label: 'Continue with phone',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.loginPhone),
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
