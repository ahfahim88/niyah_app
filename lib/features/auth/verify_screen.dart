import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/otp_input.dart';
import '../../widgets/primary_button.dart';

/// OTP verification for either a phone number or an email address.
class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key, required this.byEmail});

  final bool byEmail;

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  static const _start = 29;
  int _seconds = _start;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _seconds = _start);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds == 0) {
        t.cancel();
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.byEmail ? 'ma******@gmail.com' : '+88014**********90';
    final canResend = _seconds == 0;

    return AuthScaffold(
      title: widget.byEmail ? 'Verify Your Email' : 'Verify Your Number',
      subtitle: 'Enter the verification code sent to your $target',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gap8),
            child: Text('Enter OTP', style: AppTextStyles.h3()),
          ),
          const SizedBox(height: AppSpacing.gap4),
          const OtpInput(length: 5),
          const SizedBox(height: AppSpacing.gap24),
          PrimaryButton(
            label: 'Verify',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.createPassword),
          ),
          const SizedBox(height: AppSpacing.gap16),
          Center(
            child: GestureDetector(
              onTap: canResend ? _startCountdown : null,
              child: Text.rich(
                TextSpan(
                  text: "Don't receive a code? ",
                  style: AppTextStyles.body(),
                  children: [
                    TextSpan(
                      text: canResend ? 'Resend' : 'Resend ($_seconds)',
                      style: AppTextStyles.body(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
