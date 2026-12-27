import 'package:flutter/material.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/calorie_stats.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/widgets/calorie_goal_dialog.dart';
import 'package:jim_bro/widgets/food_form.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/protein_row.dart';
import 'package:jim_bro/widgets/reminder_tiles.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

/// Card with the calories eaten per day or week, compared with the daily goal.
class CaloriesChart extends StatefulWidget {
  final CaloriePlan plan;
  final ReminderSettings reminders;

  /// Called after something was logged, or the goal or a setting was changed.
  final Future<void> Function() onChanged;

  const CaloriesChart({super.key, required this.plan, required this.reminders, required this.onChanged});

  @override
  State<CaloriesChart> createState() => _CaloriesChartState();
}

class _CaloriesChartState extends State<CaloriesChart> {
  bool _weekly = false;

  static String _format(num kcal) => '${kcal.round()} kcal';

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan, today = plan.eatenToday, goal = plan.goal;
    final eaten = _weekly ? weeklyAverages(plan.entries) : lastDays(plan.entries);

    return GlassCard(
      padding: trendCardPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrendHeader(
            title: 'Calories eaten',
            logTooltip: 'Log food',
            goal: goal == null ? null : _format(goal),
            goalTooltip: 'Goal for eating',
            onLog: () => _showLogDialog(plan),
            onGoal: () => _showGoalDialog(plan),
          ),
          TrendValue(
            value: '$today',
            unit: 'kcal today',
            onTap: _openFoods,
            actions: [
              CardAction(icon: Icons.history, tooltip: 'Everything eaten', onTap: _openFoods),
              reminderAction(context, ReminderKind.meal, reminders: widget.reminders, onChanged: widget.onChanged),
            ],
          ),
          if (goal != null) _buildProgress(eaten: today, goal: goal),
          ProteinRow(plan: plan, day: plan.now, onChanged: widget.onChanged),
          if (goal == null || today < goal + plan.extraBurnedToday) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.restaurant, size: 18),
              label: const Text('What to eat'),
              onPressed: () => Navigator.of(context).pushNamed('/meals'),
            ),
          ],
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Days')),
              ButtonSegment(value: true, label: Text('Weeks'), tooltip: 'Daily average of each week'),
            ],
            selected: {_weekly},
            onSelectionChanged: (selected) => setState(() => _weekly = selected.single),
          ),
          const SizedBox(height: 16),
          TrendChart(
            name: _weekly ? 'Calories eaten per day, average of each week' : 'Calories eaten',
            points: [for (final entry in eaten) (date: entry.date, value: entry.kcal.toDouble())],
            goal: goal?.toDouble(),
            margin: 200,
            axisDecimals: 0,
            format: _format,
          ),
        ],
      ),
    );
  }

  // the home page reads everything again when the user comes back
  void _openFoods() => Navigator.of(context).pushNamed('/food');

  Widget _buildProgress({required int eaten, required int goal}) {
    final left = goal - eaten;
    return GoalProgress(
      value: eaten / goal,
      semanticLabel: 'Calories eaten today compared to the goal',
      start: '${(eaten / goal * 100).round()}% of goal',
      state: left >= 0 ? '${_format(left)} left' : '${_format(-left)} over',
      end: 'Goal ${_format(goal)}',
      onTap: () => _showGoalDialog(widget.plan),
    );
  }

  Future<void> _showLogDialog(CaloriePlan plan) async {
    if (await showFoodForm(context, plan)) await widget.onChanged();
  }

  Future<void> _showGoalDialog(CaloriePlan plan) async {
    if (await showCalorieGoalDialog(context, goal: plan.goal, recommended: plan.analysis.recommendedCalories)) await widget.onChanged();
  }
}
