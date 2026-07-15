import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/app_user.dart';
import '../../core/routing/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/primary_button.dart';
import 'success_screen.dart';

/// Carries the name/email collected on the previous registration step.
class RegistrationArgs {
  const RegistrationArgs({required this.fullName, required this.email});
  final String fullName;
  final String email;
}

/// Set a new password. When [args] is present (registration flow), this creates
/// the Firebase account and writes the user's profile to Realtime Database.
class CreatePasswordScreen extends StatefulWidget {
  const CreatePasswordScreen({super.key, this.args});

  final RegistrationArgs? args;

  @override
  State<CreatePasswordScreen> createState() => _CreatePasswordScreenState();
}

class _CreatePasswordScreenState extends State<CreatePasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _showMismatch = false;
  bool _loading = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final mismatch =
        _confirm.text.isNotEmpty && _confirm.text != _password.text;
    setState(() => _showMismatch = mismatch);
    if (mismatch) return;

    if (_password.text.length < 8) {
      _snack('Password must contain at least 8 characters.');
      return;
    }

    final args = widget.args;
    // Reset flow (no registration args) isn't wired to a backend yet.
    if (args == null) {
      _goSuccess('Your password has been changed successfully.');
      return;
    }

    setState(() => _loading = true);
    try {
      final cred = await AuthService.instance.register(
        args.email,
        _password.text,
      );
      final uid = cred.user!.uid;
      await DatabaseService.instance.saveProfile(
        AppUser(uid: uid, name: args.fullName, email: args.email),
      );
      if (!mounted) return;
      _goSuccess('Your account has been created successfully.');
    } catch (e) {
      if (mounted) _snack(authErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _goSuccess(String message) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.success,
      (route) => false,
      arguments: SuccessArgs(title: 'You’re All Set!', message: message),
    );
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Create New Password',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Password',
            hint: 'Create password',
            controller: _password,
            isPassword: true,
          ),
          const SizedBox(height: AppSpacing.gap12),
          AppTextField(
            label: 'Confirm Password',
            hint: 'Confirm password',
            controller: _confirm,
            isPassword: true,
            hasError: _showMismatch,
            errorText: _showMismatch ? 'Password not matched' : null,
            helperText: 'Password must contain at least 8 characters.',
            onChanged: (_) {
              if (_showMismatch) setState(() => _showMismatch = false);
            },
          ),
          const SizedBox(height: AppSpacing.gap24),
          PrimaryButton(label: 'Next', loading: _loading, onPressed: _submit),
        ],
      ),
    );
  }
}
