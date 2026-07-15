import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/constants/app_spacing.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

/// White "Continue with …" button: a 24pt leading icon and label, centered
/// together as a group (matching the Figma layout).
class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.iconAsset,
    required this.label,
    this.onPressed,
  });

  final String iconAsset;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSpacing.socialHeight,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(iconAsset, width: 24, height: 24),
              const SizedBox(width: AppSpacing.gap12),
              Text(label, style: AppTextStyles.h3()),
            ],
          ),
        ),
      ),
    );
  }
}
