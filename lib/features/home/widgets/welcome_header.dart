import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../widgets/avatar_stack.dart';

/// "[avatar] Welcome {name}!" greeting used at the top of the home screens.
class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AvatarCircle(size: 44),
        const SizedBox(width: AppSpacing.gap12),
        Text('Welcome $name!', style: AppTextStyles.h2()),
      ],
    );
  }
}
