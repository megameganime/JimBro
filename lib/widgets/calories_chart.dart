import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_stats.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/suggest_field.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

/// Card with the calories eaten per day or week, and the daily goal.
class CaloriesChart extends StatefulWidget {
  const CaloriesChart({super.key});

  @override
  State<CaloriesChart> createState() => CaloriesChartState();
}

class CaloriesChartState extends State<CaloriesChart> {
  List<CalorieEntry> _entries = []; // all logged days, oldest first
  int? _goal;
  bool _weekly = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    final entries = await StorageService.getCalories();
    final goal = await StorageService.getCalorieGoal();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _goal = goal;
      _loading = false;
    });
  }

  int _totalOn(DateTime day) => _entries.where((entry) => DateUtils.isSameDay(entry.date, day)).firstOrNull?.kcal ?? 0;

  static String _format(num kcal) => '${kcal.round()} kcal';

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final today = _totalOn(DateTime.now());
    final goal = _goal;
    final shown = _weekly ? weeklyAverages(_entries) : lastDays(_entries);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrendHeader(
            title: 'Calories',
            logTooltip: 'Log calories',
            goal: goal == null ? null : _format(goal),
            onLog: _showLogDialog,
            onGoal: _showGoalDialog,
          ),
          TrendValue(value: '$today', unit: 'kcal today'),
          if (goal != null)
            GoalProgress(
              value: today / goal,
              semanticLabel: 'Calories eaten today compared to the goal',
              start: '${(today / goal * 100).round()}% of goal',
              state: today <= goal ? '${_format(goal - today)} left' : '${_format(today - goal)} over',
              end: 'Goal ${_format(goal)}',
            ),
          const SizedBox(height: 16),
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
            points: [for (final entry in shown) (date: entry.date, value: entry.kcal.toDouble())],
            goal: goal?.toDouble(),
            margin: 200,
            axisDecimals: 0,
            format: _format,
          ),
        ],
      ),
    );
  }

  Future<void> _showLogDialog() async {
    var day = DateTime.now();
    final addController = TextEditingController();
    final totalController = TextEditingController();
    String? addError;
    String? totalError;

    // the last amounts first
    final recent = {for (final entry in _entries.reversed.take(20)) '${entry.kcal}'}.toList();

    void showDay(DateTime value) {
      day = value;
      final total = _totalOn(value);
      totalController.text = total == 0 ? '' : '$total';
    }

    showDay(day);
    await showGlassDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final hasTotal = _totalOn(day) > 0;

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

  Future<void> _showGoalDialog() async {
    final controller = TextEditingController(text: _goal?.toString());
    String? error;
    await showGlassDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => GlassDialog(
          title: const Text('Calorie Goal'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'Per day (kcal)', errorText: error),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final goal = tryParseCalories(controller.text) ?? 0;
                if (goal == 0) return setDialogState(() => error = 'Enter a valid number');
                await StorageService.saveCalorieGoal(goal);
                await refresh();
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
