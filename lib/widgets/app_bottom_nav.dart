import 'package:flutter/material.dart';

import '../core/routing/app_routes.dart';
import '../core/theme/app_colors.dart';

/// The primary destinations shown in the bottom navigation bar.
enum NavTab { home, forum, notifications, profile }

/// White bottom navigation bar with home / notifications / profile.
/// The active tab is tinted orange; tapping navigates to that destination.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.current});

  final NavTab current;

  void _go(BuildContext context, String route) {
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.home_outlined,
              active: current == NavTab.home,
              onTap: () => _go(context, AppRoutes.home),
            ),
            _NavItem(
              icon: Icons.forum_outlined,
              active: current == NavTab.forum,
              onTap: () => _go(context, AppRoutes.forum),
            ),
            _NavItem(
              icon: Icons.notifications_none_rounded,
              active: current == NavTab.notifications,
              onTap: () => _go(context, AppRoutes.notification),
            ),
            _NavItem(
              icon: Icons.account_circle_outlined,
              active: current == NavTab.profile,
              onTap: () => _go(context, AppRoutes.profile),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 28,
      child: Icon(
        icon,
        size: 30,
        color: active ? AppColors.primary : AppColors.black,
      ),
    );
  }
}
