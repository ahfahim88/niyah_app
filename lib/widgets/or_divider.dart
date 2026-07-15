import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

/// A centered "or" separator flanked by two short hairlines.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(width: 75, child: Divider(color: AppColors.divider)),
        const SizedBox(width: AppSpacing.gap24),
        Text('or', style: AppTextStyles.body(color: AppColors.muted)),
        const SizedBox(width: AppSpacing.gap24),
        const SizedBox(width: 75, child: Divider(color: AppColors.divider)),
      ],
    );
  }
}
