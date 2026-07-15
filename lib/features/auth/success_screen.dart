import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Arguments controlling the success screen's copy.
class SuccessArgs {
  const SuccessArgs({required this.title, required this.message});

  final String title;
  final String message;
}

/// Full-screen confirmation: an orange check, a headline and a dark CTA pill.
class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key, this.args});

  final SuccessArgs? args;

  @override
  Widget build(BuildContext context) {
    final data =
        args ??
        const SuccessArgs(
          title: 'You’re All Set!',
          message: 'Your account has been created successfully.',
        );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageH),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _SuccessCheck(),
                const SizedBox(height: AppSpacing.gap24),
                Text(data.title, style: AppTextStyles.h1()),
                const SizedBox(height: AppSpacing.gap8),
                Text(
                  data.message,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body(color: AppColors.muted),
                ),
                const SizedBox(height: AppSpacing.gap24),
                _DarkPillButton(
                  label: 'Explore Home Page',
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.homeEmpty,
                    (route) => false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SuccessCheck extends StatelessWidget {
  const _SuccessCheck();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 96,
      child: CustomPaint(painter: _CheckRingPainter()),
    );
  }
}

/// An almost-closed orange ring with a check mark, mirroring the Figma mark.
class _CheckRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 3;
    // Ring with a small gap near the top-right (where the check exits).
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -0.6, // start angle
      5.9, // sweep (leaves a gap)
      false,
      paint,
    );

    // Check mark.
    final path = Path()
      ..moveTo(size.width * 0.30, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.66)
      ..lineTo(size.width * 0.72, size.height * 0.34);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DarkPillButton extends StatelessWidget {
  const _DarkPillButton({required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ink,
      borderRadius: BorderRadius.circular(40),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
          child: Text(label, style: AppTextStyles.h3(color: AppColors.white)),
        ),
      ),
    );
  }
}
