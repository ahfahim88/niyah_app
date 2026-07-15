import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import 'app_back_button.dart';
import 'brand_logo.dart';

/// Shared chrome for the authentication screens: a back button, the centered
/// brand badge, a title and optional subtitle, followed by [child] content.
///
/// The whole body scrolls so the keyboard never overflows the form.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.showBack = true,
    this.bottom,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool showBack;

  /// Optional pinned footer (e.g. social sign-in block).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageH,
                  20,
                  AppSpacing.pageH,
                  AppSpacing.gap24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 80,
                      child: Stack(
                        children: [
                          if (showBack)
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: AppBackButton(),
                            ),
                          const Align(
                            alignment: Alignment.center,
                            child: BrandBadge(size: 80),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gap32),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h1(),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.gap8),
                      Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body(color: AppColors.muted),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.gap32),
                    child,
                  ],
                ),
              ),
            ),
            if (bottom != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageH,
                  0,
                  AppSpacing.pageH,
                  AppSpacing.gap24,
                ),
                child: bottom,
              ),
          ],
        ),
      ),
    );
  }
}
