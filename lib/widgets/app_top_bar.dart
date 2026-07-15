import 'package:flutter/material.dart';

import '../core/theme/app_text_styles.dart';
import 'app_back_button.dart';

/// A plain top bar: a back button on the left with a centered title.
/// Used by the form / detail screens (Add Goal, Goal Details, Invite…).
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  final String title;
  final VoidCallback? onBack;

  /// Optional action shown at the right edge (e.g. a 3-dot menu).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: AppBackButton(onTap: onBack),
          ),
          Text(title, style: AppTextStyles.h2()),
          if (trailing != null)
            Align(alignment: Alignment.centerRight, child: trailing),
        ],
      ),
    );
  }
}
