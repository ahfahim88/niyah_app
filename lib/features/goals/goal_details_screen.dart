import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/models/daily_entry.dart';
import '../../core/models/goal.dart';
import '../../core/routing/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/services/progress_logic.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/avatar_stack.dart';
import '../../widgets/primary_button.dart';

String _durationLabel(int days) {
  if (days % 7 == 0) {
    final w = days ~/ 7;
    return '$w Week${w > 1 ? 's' : ''}';
  }
  return '$days days';
}

/// Live detail view for a shared goal: meta, daily check-in, progress and a
/// real cross-member leaderboard.
class GoalDetailsScreen extends StatefulWidget {
  const GoalDetailsScreen({super.key, required this.goalId});
  final String? goalId;

  @override
  State<GoalDetailsScreen> createState() => _GoalDetailsScreenState();
}

class _GoalDetailsScreenState extends State<GoalDetailsScreen> {
  bool _expanded = false;

  void _snack(String m) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  /// Handles a menu selection, enforcing creator-only access.
  void _onMenu(String action, Goal goal, bool isOwner) {
    if (!isOwner) {
      _snack(
        action == 'edit'
            ? 'You are not allowed to edit this goal.'
            : 'You are not allowed to announce the winner of this goal.',
      );
      return;
    }
    if (action == 'edit') {
      _showEditSheet(goal);
    } else if (action == 'announce') {
      _announceWinner(goal);
    }
  }

  Future<void> _announceWinner(Goal goal) async {
    // Read the current standings once to determine the leader.
    final all =
        await DatabaseService.instance.watchAllProgress(goal.id).first;
    final board = computeLeaderboard(goal, all);
    final leader = board.isNotEmpty ? board.first : null;
    if (leader == null || leader.points <= 0) {
      _snack('No progress yet — a winner can’t be determined.');
      return;
    }
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Announce winner?'),
        content: Text(
          '${leader.name} is leading with ${leader.points} '
          'point${leader.points == 1 ? '' : 's'}. '
          'Announce them as the winner of “${goal.title}”?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Announce'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await DatabaseService.instance.announceWinner(
      goal,
      winnerUid: leader.uid,
      winnerName: leader.name,
      points: leader.points,
    );
    if (mounted) _snack('Winner announced 🏆');
  }

  Future<void> _showEditSheet(Goal goal) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _EditGoalSheet(goal: goal),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.currentUser?.uid;
    final goalId = widget.goalId;

    if (uid == null || goalId == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: const SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.pageH,
                  AppSpacing.gap16,
                  AppSpacing.pageH,
                  0,
                ),
                child: AppTopBar(title: 'Goal Details'),
              ),
              Expanded(child: _Center(message: 'Goal not found.')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<Goal?>(
          stream: DatabaseService.instance.watchGoal(goalId),
          builder: (context, snapshot) {
            final loading =
                snapshot.connectionState == ConnectionState.waiting;
            final goal = snapshot.data;
            final isMember = goal != null && goal.isMember(uid);
            final isOwner = goal != null && goal.ownerId == uid;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageH,
                    AppSpacing.gap16,
                    AppSpacing.pageH,
                    0,
                  ),
                  child: AppTopBar(
                    title: 'Goal Details',
                    trailing: (goal != null && isMember)
                        ? _GoalMenu(
                            onSelected: (a) => _onMenu(a, goal, isOwner),
                          )
                        : null,
                  ),
                ),
                Expanded(
                  child: loading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        )
                      : (!isMember)
                          ? const _Center(
                              message: 'This goal is no longer available.',
                            )
                          : _Body(
                              goal: goal,
                              uid: uid,
                              expanded: _expanded,
                              onToggle: () =>
                                  setState(() => _expanded = !_expanded),
                            ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The 3-dot overflow menu shown on the goal details top bar.
class _GoalMenu extends StatelessWidget {
  const _GoalMenu({required this.onSelected});
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: AppColors.black),
      onSelected: onSelected,
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'edit', child: Text('Edit Goal')),
        PopupMenuItem(value: 'announce', child: Text('Announce Winner')),
      ],
    );
  }
}

class _Center extends StatelessWidget {
  const _Center({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Center(
    child: Text(message, style: AppTextStyles.body(color: AppColors.muted)),
  );
}

class _Body extends StatelessWidget {
  const _Body({
    required this.goal,
    required this.uid,
    required this.expanded,
    required this.onToggle,
  });

  final Goal goal;
  final String uid;
  final bool expanded;
  final VoidCallback onToggle;

  void _snack(BuildContext context, String m) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _setToday(BuildContext context, bool done) async {
    final key = dateKey(dateOnly(DateTime.now()));
    await DatabaseService.instance.setDaily(goal.id, uid, key, done);
    if (context.mounted) {
      _snack(context, done ? 'Marked as completed 🎉' : 'Marked as not done.');
    }
  }

  Future<void> _leave(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave challenge?'),
        content: Text(
          'Are you sure you want to leave “${goal.title}”?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await DatabaseService.instance.leaveGoal(goal.id, uid);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, DailyEntry>>(
      stream: DatabaseService.instance.watchMyEntries(goal.id, uid),
      builder: (context, snapshot) {
        final entries = snapshot.data ?? const <String, DailyEntry>{};
        final rows = buildDayRows(goal, entries);
        final visible = expanded ? rows : rows.take(10).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageH,
            AppSpacing.gap24,
            AppSpacing.pageH,
            AppSpacing.gap24,
          ),
          children: [
            if (goal.isFinished || goal.hasAnnouncedWinner) ...[
              _WinnerBanner(goal: goal, uid: uid),
              const SizedBox(height: AppSpacing.gap24),
            ],
            Row(
              children: [
                const Icon(Icons.flag_outlined,
                    color: AppColors.primary, size: 24),
                const SizedBox(width: AppSpacing.gap8),
                Expanded(child: Text(goal.title, style: AppTextStyles.h3())),
              ],
            ),
            const SizedBox(height: AppSpacing.gap12),
            Text(
              goal.description.isNotEmpty
                  ? goal.description
                  : 'No description added.',
              style: AppTextStyles.body(color: AppColors.muted),
            ),
            const SizedBox(height: AppSpacing.gap16),
            Text(
              'Duration: ${_durationLabel(goal.durationDays)} '
              '(${goal.remainingDays} days left)',
              style: AppTextStyles.body(),
            ),
            const SizedBox(height: AppSpacing.gap12),
            Text(
              goal.reward.isNotEmpty
                  ? 'Reward: ${goal.reward}'
                  : 'Reward: Not set',
              style: AppTextStyles.body(),
            ),
            const SizedBox(height: AppSpacing.gap16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AvatarStack(count: goal.members.length.clamp(1, 3), size: 36),
                _InvitePill(
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.invitePeople,
                    arguments: goal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.gap24),
            _CheckinCard(
              goal: goal,
              entries: entries,
              onNo: () => _setToday(context, false),
              onYes: () => _setToday(context, true),
            ),
            const SizedBox(height: AppSpacing.gap24),
            Text('Your Daily Progress', style: AppTextStyles.h2()),
            const SizedBox(height: AppSpacing.gap12),
            _DailyProgressCard(
              rows: visible,
              hasMore: rows.length > 10,
              expanded: expanded,
              onToggle: onToggle,
            ),
            const SizedBox(height: AppSpacing.gap24),
            Text('Leaderboard', style: AppTextStyles.h2()),
            const SizedBox(height: AppSpacing.gap12),
            _Leaderboard(goal: goal, uid: uid),
            const SizedBox(height: AppSpacing.gap24),
            _LeaveGoalButton(onTap: () => _leave(context)),
          ],
        );
      },
    );
  }
}

class _InvitePill extends StatelessWidget {
  const _InvitePill({this.onTap});
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ink,
      borderRadius: BorderRadius.circular(40),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add, color: AppColors.white, size: 18),
              const SizedBox(width: 6),
              Text('Invite people',
                  style: AppTextStyles.body(color: AppColors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckinCard extends StatelessWidget {
  const _CheckinCard({
    required this.goal,
    required this.entries,
    required this.onNo,
    required this.onYes,
  });

  final Goal goal;
  final Map<String, DailyEntry> entries;
  final VoidCallback onNo;
  final VoidCallback onYes;

  @override
  Widget build(BuildContext context) {
    final today = todayEntry(entries);
    final canCheckIn = canCheckInToday(goal, entries);

    String message;
    if (goal.isFinished) {
      message = 'This challenge has finished.';
    } else if (today != null) {
      message = today.isCompleted
          ? "Today's task is completed ✅"
          : 'Task marked as incomplete today.';
    } else if (!canCheckIn) {
      message = 'This challenge hasn’t started yet.';
    } else {
      message = 'Did you complete your task today?';
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.gap16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: AppTextStyles.body()),
          if (canCheckIn) ...[
            const SizedBox(height: AppSpacing.gap12),
            Row(
              children: [
                Expanded(
                  child: _AnswerButton(
                    label: 'No',
                    color: const Color(0xFFBDBDBD),
                    onTap: onNo,
                  ),
                ),
                const SizedBox(width: AppSpacing.gap12),
                Expanded(
                  child: _AnswerButton(
                    label: 'Yes',
                    color: AppColors.primary,
                    onTap: onYes,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.label,
    required this.color,
    required this.onTap,
  });
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Center(
            child: Text(label, style: AppTextStyles.h3(color: AppColors.white)),
          ),
        ),
      ),
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.rows,
    required this.hasMore,
    required this.expanded,
    required this.onToggle,
  });

  final List<DayProgress> rows;
  final bool hasMore;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gap16,
        vertical: AppSpacing.gap8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          ...rows.map((d) => _DayTile(entry: d)),
          if (hasMore) ...[
            const SizedBox(height: AppSpacing.gap8),
            GestureDetector(
              onTap: onToggle,
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(expanded ? 'See less' : 'See more',
                      style: AppTextStyles.body()),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 20,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.gap4),
          ],
        ],
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({required this.entry});
  final DayProgress entry;

  @override
  Widget build(BuildContext context) {
    final red = Theme.of(context).colorScheme.error;
    final faded = entry.status == DayStatus.upcoming ||
        entry.status == DayStatus.todayPending;

    final (IconData icon, Color iconColor, Color textColor) = switch (
      entry.status
    ) {
      DayStatus.completed => (Icons.check, AppColors.primary, AppColors.black),
      DayStatus.failed => (Icons.close, red, red),
      DayStatus.todayPending => (
        Icons.check,
        AppColors.muted.withValues(alpha: 0.4),
        AppColors.black,
      ),
      DayStatus.upcoming => (
        Icons.check,
        AppColors.muted.withValues(alpha: 0.3),
        AppColors.muted.withValues(alpha: 0.4),
      ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: AppSpacing.gap12),
          Expanded(
            child: Text('Day ${entry.dayNumber}',
                style: AppTextStyles.body(color: textColor)),
          ),
          Text(
            formatDate(entry.date),
            style: AppTextStyles.body(
              color: faded
                  ? AppColors.muted.withValues(alpha: 0.4)
                  : AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _Leaderboard extends StatelessWidget {
  const _Leaderboard({required this.goal, required this.uid});
  final Goal goal;
  final String uid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, Map<String, DailyEntry>>>(
      stream: DatabaseService.instance.watchAllProgress(goal.id),
      builder: (context, snapshot) {
        final board = computeLeaderboard(goal, snapshot.data ?? const {});
        final maxPoints = board.isEmpty
            ? 1
            : board.map((e) => e.points).reduce((a, b) => a > b ? a : b);
        return Container(
          padding: const EdgeInsets.all(AppSpacing.gap16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              for (var i = 0; i < board.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.gap12),
                _LeaderRow(
                  entry: board[i],
                  isMe: board[i].uid == uid,
                  fraction: maxPoints <= 0
                      ? 0.12
                      : (board[i].points / maxPoints).clamp(0.12, 1.0),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _LeaderRow extends StatelessWidget {
  const _LeaderRow({
    required this.entry,
    required this.isMe,
    required this.fraction,
  });
  final LeaderEntry entry;
  final bool isMe;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(40),
          ),
          child: Row(
            children: [
              const AvatarCircle(size: 28),
              const SizedBox(width: AppSpacing.gap8),
              Text(isMe ? 'You' : entry.name, style: AppTextStyles.body()),
              const SizedBox(width: AppSpacing.gap12),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.gap8),
        Expanded(
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              FractionallySizedBox(
                widthFactor: fraction,
                child: Container(
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(40),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text('${entry.points} points',
                      style: AppTextStyles.body()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Celebratory banner shown once a challenge finishes or a winner is announced.
/// The winner is the announced one, or (auto) the current leaderboard leader.
class _WinnerBanner extends StatelessWidget {
  const _WinnerBanner({required this.goal, required this.uid});
  final Goal goal;
  final String uid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, Map<String, DailyEntry>>>(
      stream: DatabaseService.instance.watchAllProgress(goal.id),
      builder: (context, snapshot) {
        final board = computeLeaderboard(goal, snapshot.data ?? const {});
        LeaderEntry? winner;
        if (goal.hasAnnouncedWinner) {
          winner = board.cast<LeaderEntry?>().firstWhere(
                (e) => e!.uid == goal.winnerUid,
                orElse: () => LeaderEntry(
                  uid: goal.winnerUid,
                  name: goal.winnerName,
                  points: 0,
                ),
              );
        } else if (board.isNotEmpty && board.first.points > 0) {
          winner = board.first;
        }

        if (winner == null) {
          // Finished with nobody scoring — show a neutral closing card.
          return _bannerShell(
            child: Row(
              children: [
                const Icon(Icons.flag_circle_outlined,
                    color: AppColors.white, size: 40),
                const SizedBox(width: AppSpacing.gap12),
                Expanded(
                  child: Text(
                    'This challenge has finished.',
                    style: AppTextStyles.h3(color: AppColors.white),
                  ),
                ),
              ],
            ),
          );
        }

        final isMe = winner.uid == uid;
        return _bannerShell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events, color: AppColors.white, size: 48),
              const SizedBox(height: AppSpacing.gap8),
              Text('🏆 Winner',
                  style: AppTextStyles.h3(color: AppColors.white)),
              const SizedBox(height: AppSpacing.gap8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const AvatarCircle(size: 40),
                  const SizedBox(width: AppSpacing.gap8),
                  Flexible(
                    child: Text(
                      isMe ? 'You' : winner.name,
                      style: AppTextStyles.h2(color: AppColors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gap8),
              Text(
                '${winner.points} point${winner.points == 1 ? '' : 's'}',
                style: AppTextStyles.body(color: AppColors.white),
              ),
              const SizedBox(height: AppSpacing.gap4),
              Text(
                isMe
                    ? 'Congratulations! You won this challenge 🎉'
                    : 'Congratulations to the winner 🎉',
                textAlign: TextAlign.center,
                style: AppTextStyles.body(color: AppColors.white),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _bannerShell({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFCA45A), AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

/// Bottom-sheet form to edit an existing goal (creator only).
class _EditGoalSheet extends StatefulWidget {
  const _EditGoalSheet({required this.goal});
  final Goal goal;

  @override
  State<_EditGoalSheet> createState() => _EditGoalSheetState();
}

class _EditGoalSheetState extends State<_EditGoalSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.goal.title);
  late final TextEditingController _description =
      TextEditingController(text: widget.goal.description);
  late final TextEditingController _reward =
      TextEditingController(text: widget.goal.reward);
  late int _durationDays = _normalizeDuration(widget.goal.durationDays);
  bool _saving = false;

  static const _durations = <int, String>{
    7: '1 Week',
    14: '2 Weeks',
    21: '3 Weeks',
    28: '4 Weeks',
  };

  int _normalizeDuration(int d) => _durations.containsKey(d) ? d : 7;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _reward.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      _snack('Please enter a goal name.');
      return;
    }
    setState(() => _saving = true);
    try {
      await DatabaseService.instance.updateGoal(
        widget.goal.id,
        title: _name.text.trim(),
        description: _description.text.trim(),
        reward: _reward.text.trim(),
        durationDays: _durationDays,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Goal updated')),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        _snack('Could not update the goal. Please try again.');
      }
    }
  }

  void _snack(String m) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit Goal', style: AppTextStyles.h2()),
            const SizedBox(height: AppSpacing.gap16),
            AppTextField(label: 'Goal Name', controller: _name),
            const SizedBox(height: AppSpacing.gap12),
            AppTextField(
              label: 'Description',
              controller: _description,
              maxLines: 3,
              textInputAction: TextInputAction.newline,
            ),
            const SizedBox(height: AppSpacing.gap12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gap8),
              child: Text('Duration', style: AppTextStyles.h3()),
            ),
            const SizedBox(height: AppSpacing.gap4),
            Container(
              height: AppSpacing.fieldHeight,
              padding: const EdgeInsets.symmetric(horizontal: 17),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppSpacing.radius),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _durationDays,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  style: AppTextStyles.body(),
                  borderRadius: BorderRadius.circular(AppSpacing.radius),
                  items: _durations.entries
                      .map((e) => DropdownMenuItem(
                            value: e.key,
                            child:
                                Text(e.value, style: AppTextStyles.body()),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _durationDays = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.gap12),
            AppTextField(label: 'Challenge Reward', controller: _reward),
            const SizedBox(height: AppSpacing.gap24),
            PrimaryButton(
              label: 'Save changes',
              loading: _saving,
              onPressed: _save,
            ),
            const SizedBox(height: AppSpacing.gap8),
          ],
        ),
      ),
    );
  }
}

class _LeaveGoalButton extends StatelessWidget {
  const _LeaveGoalButton({this.onTap});
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFF94144);
    return Material(
      color: red,
      borderRadius: BorderRadius.circular(AppSpacing.radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout, color: AppColors.white, size: 22),
              const SizedBox(width: AppSpacing.gap8),
              Text('Leave Goal',
                  style: AppTextStyles.h2(color: AppColors.white)),
            ],
          ),
        ),
      ),
    );
  }
}
