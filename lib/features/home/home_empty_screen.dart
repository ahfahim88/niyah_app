import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/routing/app_routes.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/main_scaffold.dart';
import 'widgets/empty_goals_view.dart';
import 'widgets/welcome_header.dart';

/// Home shown to a brand-new user with no goals yet.
class HomeEmptyScreen extends StatelessWidget {
  const HomeEmptyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      currentTab: NavTab.home,
      floatingActionButton: AddFab(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addGoals),
      ),
      body: Column(
        children: const [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pageH,
              AppSpacing.gap16,
              AppSpacing.pageH,
              0,
            ),
            child: WelcomeHeader(name: 'Amir'),
          ),
          Expanded(child: EmptyGoalsView()),
        ],
      ),
    );
  }
}
