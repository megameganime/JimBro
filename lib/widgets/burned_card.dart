import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/calorie_stats.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

/// Card with the calories burned so far today, compared with a goal for the day or the week.
class BurnedCard extends StatelessWidget {
  final CaloriePlan plan;

  /// Called after the goal was changed.
  final Future<void> Function() onChanged;

  const BurnedCard({super.key, required this.plan, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    // underweight people shouldn't be asked to burn more
    final hasGoals = plan.analysis.bmiCategory != 'Underweight';
    final goal = hasGoals ? plan.burnGoal : null;
    final needsWeight = plan.analysis.weightKg == null &&
        plan.activities.any((activity) => DateUtils.isSameDay(activity.day, plan.now) && activity.kcal == null);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrendHeader(
            title: 'Calories burned',
            goal: goal == null ? null : '${goal.kcal} kcal a ${goal.weekly ? 'week' : 'day'}',
            goalTooltip: 'Goal for burning',
            onGoal: hasGoals ? () => _editGoal(context) : null,
          ),
          TrendValue(value: '${plan.burnedToday}', unit: 'kcal today'),
          if (needsWeight) Text('Log your weight to see what you burned.', style: TextStyle(color: context.palette.ink2)),
          if (goal != null) _buildProgress(goal),
          const SizedBox(height: 12),
          // the home page reads everything again when the user comes back
          OutlinedButton.icon(
            icon: Icon(plan.toBurn.isEmpty ? Icons.directions_run : Icons.local_fire_department, size: 18),
            label: Text(plan.toBurn.isEmpty ? 'Activity' : 'Burn it off'),
            onPressed: () => Navigator.of(context).pushNamed('/activity'),
          ),
        ],
      ),
    );
  }

  Widget _buildProgress(BurnGoal goal) {
    final burned = goal.weekly ? plan.burnedThisWeek : plan.burnedToday;
    final left = goal.kcal - burned;
    return GoalProgress(
      value: burned / goal.kcal,
      semanticLabel: 'Calories burned ${goal.weekly ? 'this week' : 'today'} compared to the goal',
      start: goal.weekly ? '$burned kcal this week' : '${(burned / goal.kcal * 100).round()}% of goal',
      state: left > 0 ? '$left kcal left' : 'Goal reached',
      end: 'Goal ${goal.kcal} kcal',
    );
  }

  Future<void> _editGoal(BuildContext context) async {
    final goal = plan.burnGoal;
    final controller = TextEditingController(text: goal?.kcal.toString());
    var weekly = goal?.weekly ?? false;
    String? error;
    await showGlassDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          Future<void> save(BurnGoal? goal) async {
            await StorageService.saveBurnGoal(goal);
            await onChanged();
            if (ctx.mounted) Navigator.of(ctx).pop();
          }

          return GlassDialog(
            title: const Text('Calories to Burn'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: false, label: Text('Day')),
                    ButtonSegment(value: true, label: Text('Week')),
                  ],
                  selected: {weekly},
                  onSelectionChanged: (selected) => setDialogState(() => weekly = selected.single),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Per ${weekly ? 'week' : 'day'} (kcal)', errorText: error),
                ),
              ],
            ),
            actions: [
              if (goal != null) TextButton(onPressed: () => save(null), child: const Text('Remove goal')),
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  final kcal = tryParseCalories(controller.text) ?? 0;
                  if (kcal == 0) return setDialogState(() => error = 'Enter a valid number');
                  await save((kcal: kcal, weekly: weekly));
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }
}
