import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/calorie_stats.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/widgets/calorie_goal_dialog.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/reminder_tiles.dart';
import 'package:jim_bro/widgets/suggest_field.dart';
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrendHeader(
            title: 'Calories eaten',
            logTooltip: 'Log calories',
            goal: goal == null ? null : _format(goal),
            goalTooltip: 'Goal for eating',
            onLog: () => _showLogDialog(plan),
            onGoal: () => _showGoalDialog(plan),
          ),
          TrendValue(
            value: '$today',
            unit: 'kcal today',
            onTap: () => _showLogDialog(plan),
            actions: [
              reminderAction(context, ReminderKind.meal, reminders: widget.reminders, onChanged: widget.onChanged),
            ],
          ),
          if (goal != null) _buildProgress(eaten: today, goal: goal),
          if (goal == null || today < goal + plan.extraBurnedToday) ...[
            const SizedBox(height: 12),
            // the home page reads everything again when the user comes back
            OutlinedButton.icon(
              icon: const Icon(Icons.restaurant, size: 18),
              label: const Text('What to eat'),
              onPressed: () => Navigator.of(context).pushNamed('/meals'),
            ),
          ],
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: const [
              ButtonSegment(value: false, label: Text('Days')),
              ButtonSegment(value: true, label: Text('Weeks'), tooltip: 'Daily average of each week'),
            ],
            selected: {_weekly},
            onSelectionChanged: (selected) => setState(() => _weekly = selected.single),
          ),
          const SizedBox(height: 16),
          TrendChart(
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
    var day = DateTime.now();
    final addController = TextEditingController();
    final totalController = TextEditingController();
    String? addError;
    String? totalError;

    // the last amounts first
    final recent = {for (final entry in plan.entries.reversed.take(20)) '${entry.kcal}'}.toList();

    void showDay(DateTime value) {
      day = value;
      final total = plan.eatenOn(value);
      totalController.text = total == 0 ? '' : '$total';
    }

    showDay(day);
    await showGlassDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final hasTotal = plan.eatenOn(day) > 0;

          Future<void> save() async {
            final addText = addController.text.trim(), totalText = totalController.text.trim();
            final add = addText.isEmpty ? 0 : tryParseCalories(addText);
            final total = !hasTotal || totalText.isEmpty ? 0 : tryParseCalories(totalText);
            setDialogState(() {
              addError = add == null || (add == 0 && !hasTotal) ? 'Enter a valid number' : null;
              totalError = total == null ? 'Enter a valid number' : null;
            });
            if (addError != null || totalError != null) return;
            await StorageService.saveCalories(CalorieEntry(day, total! + add!));
            await Reminders.instance.update();
            await widget.onChanged();
            if (ctx.mounted) Navigator.of(ctx).pop();
          }

          return GlassDialog(
            title: const Text('Log Calories'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DayTile(day: day, onChanged: (value) => setDialogState(() => showDay(value))),
                SuggestField(
                  controller: addController,
                  options: recent,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: hasTotal ? 'Add (kcal)' : 'Calories eaten (kcal)', errorText: addError),
                ),
                if (hasTotal) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: totalController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: 'Eaten so far (kcal)', errorText: totalError),
                  ),
                ],
              ],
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

  Future<void> _showGoalDialog(CaloriePlan plan) async {
    if (await showCalorieGoalDialog(context, goal: plan.goal, recommended: plan.analysis.recommendedCalories)) await widget.onChanged();
  }
}
