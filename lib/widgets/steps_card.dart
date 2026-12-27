import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

/// The steps of each of the last 30 days, with the user's goal.
class StepsCard extends StatelessWidget {
  final CaloriePlan plan;

  /// Steps per day, if the user set one.
  final int? goal;
  final Future<void> Function() onChanged;

  const StepsCard({super.key, required this.plan, required this.goal, required this.onChanged});

  /// Oldest first.
  static List<StepsEntry> _stepsOf(CaloriePlan plan) {
    final now = plan.now, first = DateTime(now.year, now.month, now.day - 29);
    return [for (final entry in plan.activities.whereType<StepsEntry>()) if (!entry.day.isBefore(first)) entry];
  }

  static bool isUseful(CaloriePlan plan) => _stepsOf(plan).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final steps = _stepsOf(plan), goal = this.goal;
    final today = steps.where((entry) => DateUtils.isSameDay(entry.day, plan.now)).firstOrNull?.total ?? 0;
    return GlassCard(
      padding: trendCardPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrendHeader(
            title: 'Steps',
            goal: goal == null ? null : '$goal a day',
            goalTooltip: 'Goal for steps',
            onGoal: () => _editGoal(context),
          ),
          TrendValue(value: '$today', unit: 'today'),
          if (goal != null)
            GoalProgress(
              value: today / goal,
              semanticLabel: 'Steps today compared to the goal',
              start: '${(today / goal * 100).round()}% of goal',
              state: today < goal ? '${goal - today} left' : 'Goal reached',
              end: 'Goal $goal',
              onTap: () => _editGoal(context),
            ),
          if (steps.length > 1) ...[
            const SizedBox(height: 16),
            TrendChart(
              name: 'Steps per day',
              points: [for (final entry in steps) (date: entry.day, value: entry.total.toDouble())],
              goal: goal?.toDouble(),
              margin: 1000,
              axisDecimals: 0,
              format: (value) => '${value.round()}',
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _editGoal(BuildContext context) async {
    final controller = TextEditingController(text: goal?.toString());
    String? error;
    await showGlassDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          Future<void> save() async {
            final text = controller.text.trim(), steps = int.tryParse(text);
            if (text.isNotEmpty && (steps == null || steps < 1 || steps > 100000)) {
              setDialogState(() => error = 'Enter a valid number');
              return;
            }
            await StorageService.saveStepGoal(steps);
            await onChanged();
            if (ctx.mounted) Navigator.of(ctx).pop();
          }

          return GlassDialog(
            title: const Text('Steps'),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Goal per day', errorText: error),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
              ElevatedButton(onPressed: save, child: const Text('Save')),
            ],
          );
        },
      ),
    );
  }
}
