import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// 48×48 white rounded square with a chevron — the auth screens' back affordance.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap ?? () => Navigator.of(context).maybePop(),
        child: const SizedBox(
          width: 48,
          height: 48,
          child: Icon(Icons.chevron_left, color: AppColors.black, size: 28),
        ),
      ),
    );
  }
}
