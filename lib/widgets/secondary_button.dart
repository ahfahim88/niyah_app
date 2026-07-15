import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

/// Outlined dark-ink button (e.g. "Register").
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSpacing.buttonHeight,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Ink(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.ink),
              borderRadius: BorderRadius.circular(AppSpacing.radius),
            ),
            child: Center(
              child: Text(label, style: AppTextStyles.h2(color: AppColors.ink)),
            ),
          ),
        ),
      ),
    );
  }
}
