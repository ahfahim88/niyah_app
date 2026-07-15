import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/database_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/primary_button.dart';

/// Form for creating a new goal, persisted to the shared `/goals` collection.
class AddGoalsScreen extends StatefulWidget {
  const AddGoalsScreen({super.key});

  @override
  State<AddGoalsScreen> createState() => _AddGoalsScreenState();
}

class _AddGoalsScreenState extends State<AddGoalsScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _reward = TextEditingController();
  int _durationDays = 7;
  bool _loading = false;

  static const _durations = <int, String>{
    7: '1 Week',
    14: '2 Weeks',
    21: '3 Weeks',
    28: '4 Weeks',
  };

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _reward.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = AuthService.instance.currentUser;
    if (user == null) return _snack('You need to be signed in.');
    if (_name.text.trim().isEmpty) return _snack('Please enter a goal name.');
    if (_description.text.trim().isEmpty) {
      return _snack('Please add a description.');
    }
    setState(() => _loading = true);
    try {
      final email = user.email ?? '';
      final ownerName = email.contains('@') ? email.split('@').first : 'Owner';
      await DatabaseService.instance.createGoal(
        title: _name.text.trim(),
        description: _description.text.trim(),
        reward: _reward.text.trim(),
        durationDays: _durationDays,
        ownerId: user.uid,
        ownerName: ownerName,
      );
      if (!mounted) return;
      _snack('Goal created successfully.');
      Navigator.pop(context);
    } catch (_) {
      if (mounted) _snack('Could not create the goal. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageH,
                AppSpacing.gap16,
                AppSpacing.pageH,
                0,
              ),
              child: AppTopBar(title: 'Add Goal'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageH,
                  AppSpacing.gap32,
                  AppSpacing.pageH,
                  AppSpacing.gap24,
                ),
                children: [
                  AppTextField(
                    label: 'Goal Name',
                    hint: 'Example: Walk 30 minutes daily',
                    controller: _name,
                  ),
                  const SizedBox(height: AppSpacing.gap16),
                  AppTextField(
                    label: 'Description',
                    hint: 'Write some details about the goal',
                    controller: _description,
                    maxLines: 4,
                    textInputAction: TextInputAction.newline,
                  ),
                  const SizedBox(height: AppSpacing.gap16),
                  _DurationDropdown(
                    value: _durationDays,
                    options: _durations,
                    onChanged: (v) => setState(() => _durationDays = v),
                  ),
                  const SizedBox(height: AppSpacing.gap16),
                  AppTextField(
                    label: 'Challenge Reward',
                    hint: 'Example: Winner gets free dinner',
                    controller: _reward,
                  ),
                  const SizedBox(height: AppSpacing.gap32),
                  PrimaryButton(
                    label: 'Next',
                    loading: _loading,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationDropdown extends StatelessWidget {
  const _DurationDropdown({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final int value;
  final Map<int, String> options;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gap8),
          child: Text('Duration', style: AppTextStyles.h3()),
        ),
        const SizedBox(height: AppSpacing.gap4),
        Container(
          height: AppSpacing.fieldHeight,
          padding: const EdgeInsets.symmetric(horizontal: 17),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radius),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down),
              style: AppTextStyles.body(),
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              items: options.entries
                  .map(
                    (e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value, style: AppTextStyles.body()),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ),
      ],
    );
  }
}
