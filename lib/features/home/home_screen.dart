import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/daily_entry.dart';
import '../../core/models/goal.dart';
import '../../core/routing/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/services/progress_logic.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/main_scaffold.dart';
import 'widgets/empty_goals_view.dart';
import 'widgets/goal_card.dart';
import 'widgets/welcome_header.dart';

/// Home: a live list of the user's goals, each card reflecting today's state.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.currentUser?.uid;

    return MainScaffold(
      currentTab: NavTab.home,
      floatingActionButton: AddFab(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addGoals),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageH,
              AppSpacing.gap16,
              AppSpacing.pageH,
              0,
            ),
            child: _WelcomeName(uid: uid),
          ),
          Expanded(
            child: uid == null
                ? const EmptyGoalsView()
                : _GoalsList(uid: uid),
          ),
        ],
      ),
    );
  }
}

class _WelcomeName extends StatelessWidget {
  const _WelcomeName({required this.uid});
  final String? uid;

  @override
  Widget build(BuildContext context) {
    final email = AuthService.instance.currentUser?.email;
    final fallback = (email != null && email.contains('@'))
        ? email.split('@').first
        : 'there';
    if (uid == null) return WelcomeHeader(name: fallback);
    return StreamBuilder(
      stream: DatabaseService.instance.watchProfile(uid!),
      builder: (context, snapshot) {
        final name = snapshot.data?.displayName;
        return WelcomeHeader(name: (name?.isNotEmpty ?? false) ? name! : fallback);
      },
    );
  }
}

class _GoalsList extends StatelessWidget {
  const _GoalsList({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Goal>>(
      stream: DatabaseService.instance.watchUserGoals(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        final goals = snapshot.data ?? const [];
        if (goals.isEmpty) return const EmptyGoalsView();
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageH,
            AppSpacing.gap24,
            AppSpacing.pageH,
            AppSpacing.gap24,
          ),
          itemCount: goals.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.gap16),
          itemBuilder: (_, i) => HomeGoalCard(goal: goals[i], uid: uid),
        );
      },
    );
  }
}

/// A home goal card whose body reflects the user's live daily/finish state.
class HomeGoalCard extends StatelessWidget {
  const HomeGoalCard({super.key, required this.goal, required this.uid});

  final Goal goal;
  final String uid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, DailyEntry>>(
      stream: DatabaseService.instance.watchMyEntries(goal.id, uid),
      builder: (context, snapshot) {
        final entries = snapshot.data ?? const <String, DailyEntry>{};
        return GoalCard(
          icon: Icons.flag_outlined,
          title: goal.title,
          memberCount: goal.members.length,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.goalDetails,
            arguments: goal.id,
          ),
          body: _body(context, entries),
        );
      },
    );
  }

  Widget _body(BuildContext context, Map<String, DailyEntry> entries) {
    if (goal.isFinished) {
      return _FinishedBody(goal: goal, uid: uid);
    }
    final today = todayEntry(entries);
    if (today == null) {
      return TaskPromptPanel(
        onNo: () => _answer(false),
        onYes: () => _answer(true),
      );
    }
    if (today.isCompleted) {
      return const StatusPanel(
        icon: Icons.check_circle_outline,
        message: "Well done! today's task completed",
      );
    }
    return const StatusPanel(
      icon: Icons.cancel_outlined,
      message: 'Task marked as incomplete',
    );
  }

  void _answer(bool completed) {
    DatabaseService.instance.setDaily(goal.id, uid, dateKey(dateOnly(DateTime.now())), completed);
  }
}

/// Shows the finish state — winner badge if the user topped the leaderboard.
class _FinishedBody extends StatelessWidget {
  const _FinishedBody({required this.goal, required this.uid});
  final Goal goal;
  final String uid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: DatabaseService.instance.watchAllProgress(goal.id),
      builder: (context, snapshot) {
        final all = snapshot.data ?? const {};
        final board = computeLeaderboard(goal, all);
        final iWon = board.isNotEmpty &&
            board.first.uid == uid &&
            board.first.points > 0;
        if (iWon) {
          return const StatusPanel(
            icon: Icons.emoji_events_outlined,
            message: 'Congratulations! You won this challenge',
          );
        }
        return const StatusPanel(
          icon: Icons.flag_circle_outlined,
          message: 'Challenge finished',
        );
      },
    );
  }
}
