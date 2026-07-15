import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

/// Solid orange action button (e.g. "Login", "Continue").
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.enabled = true,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final active = enabled && !loading && onPressed != null;
    return SizedBox(
      width: double.infinity,
      height: AppSpacing.buttonHeight,
      child: Material(
        color: active
            ? AppColors.primary
            : AppColors.primary.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: active ? onPressed : null,
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.white,
                    ),
                  )
                : Text(
                    label,
                    style: AppTextStyles.h2(color: AppColors.white),
                  ),
          ),
        ),
      ),
    );
  }
}
