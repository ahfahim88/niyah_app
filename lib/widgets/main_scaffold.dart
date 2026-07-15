import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'app_bottom_nav.dart';

/// Scaffold for the primary tabs: an orange gradient that bleeds from the top
/// down into the background, the bottom navigation bar and an optional FAB.
class MainScaffold extends StatelessWidget {
  const MainScaffold({
    super.key,
    required this.currentTab,
    required this.body,
    this.floatingActionButton,
    this.gradientHeight = 380,
  });

  final NavTab currentTab;
  final Widget body;
  final Widget? floatingActionButton;
  final double gradientHeight;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: AppBottomNav(current: currentTab),
      body: Stack(
        children: [
          // Orange wash fading into the page background.
          Container(
            height: gradientHeight,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFCA45A), AppColors.background],
                stops: [0.0, 1.0],
              ),
            ),
          ),
          SafeArea(child: body),
        ],
      ),
    );
  }
}

/// The orange circular "add goal" floating action button.
class AddFab extends StatelessWidget {
  const AddFab({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: FloatingActionButton(
        onPressed: onPressed,
        backgroundColor: AppColors.primary,
        elevation: 2,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: AppColors.white, size: 32),
      ),
    );
  }
}
