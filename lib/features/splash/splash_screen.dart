import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';

/// Entry screen: the glowing brand mark with Login / Register actions.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageH,
            0,
            AppSpacing.pageH,
            AppSpacing.gap32,
          ),
          child: Column(
            children: [
              const Expanded(child: Center(child: BrandLogo(size: 262))),
              PrimaryButton(
                label: 'Login',
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.loginEmail),
              ),
              const SizedBox(height: AppSpacing.gap12),
              SecondaryButton(
                label: 'Register',
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.createAccountEmail),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
