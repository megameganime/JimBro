import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/calorie_stats.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/calorie_goal_dialog.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/suggest_field.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

/// Card with the calories eaten per day or week, compared with the daily goal and what was burned.
class CaloriesChart extends StatefulWidget {
  const CaloriesChart({super.key});

  @override
  State<CaloriesChart> createState() => CaloriesChartState();
}

class CaloriesChartState extends State<CaloriesChart> {
  CaloriePlan? _plan;
  bool _weekly = false;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    final plan = await StorageService.getCaloriePlan();
    if (mounted) setState(() => _plan = plan);
  }

  static String _format(num kcal) => '${kcal.round()} kcal';

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    if (plan == null) return const Center(child: CircularProgressIndicator());
    final today = plan.eatenToday, burnedToday = plan.burnedToday;
    final goal = plan.goal;
    List<CalorieEntry> summarize(Iterable<CalorieEntry> days) =>
        _weekly ? weeklyAverages(days.toList()) : lastDays(days.toList());
    final eaten = summarize(plan.entries);
    final burned = summarize(plan.entries.map((entry) => CalorieEntry(entry.date, plan.burnedOn(entry.date))));

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrendHeader(
            title: 'Calories',
            logTooltip: 'Log calories',
            goal: goal == null ? null : _format(goal),
            onLog: () => _showLogDialog(plan),
            onGoal: () => _showGoalDialog(plan),
          ),
          TrendValue(value: '$today', unit: 'kcal today'),
          if (goal != null)
            _buildProgress(eaten: today, goal: goal, burned: burnedToday)
          else if (burnedToday > 0)
            Text('Burned ${_format(burnedToday)}', style: TextStyle(color: context.palette.ink2)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if (goal == null || today < goal + burnedToday) _buildLink(Icons.restaurant, 'What to eat', '/meals'),
              if (plan.toBurn.isEmpty)
                _buildLink(Icons.directions_run, 'Activity', '/activity')
              else
                _buildLink(Icons.local_fire_department, 'Burn it off', '/activity'),
            ],
          ),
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
            goals: goal == null ? null : [for (final entry in burned) (goal + entry.kcal).toDouble()],
            margin: 200,
            axisDecimals: 0,
            format: _format,
          ),
        ],
      ),
    );
  }

  Widget _buildProgress({required int eaten, required int goal, required int burned}) {
    final left = goal + burned - eaten;
    return GoalProgress(
      value: eaten / (goal + burned),
      semanticLabel: 'Calories eaten today compared to the goal',
      start: '${(eaten / (goal + burned) * 100).round()}% of goal',
      state: left >= 0 ? '${_format(left)} left' : '${_format(-left)} over',
      end: burned == 0 ? 'Goal ${_format(goal)}' : 'Goal $goal + $burned burned',
    );
  }

  // the home page refreshes this card when the user comes back
  Widget _buildLink(IconData icon, String label, String route) => OutlinedButton.icon(
        icon: Icon(icon, size: 18),
        label: Text(label),
        onPressed: () => Navigator.of(context).pushNamed(route),
      );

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
            await refresh();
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
    if (await showCalorieGoalDialog(context, goal: plan.goal, recommended: plan.analysis.recommendedCalories)) await refresh();
  }
}
