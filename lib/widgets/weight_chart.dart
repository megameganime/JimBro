import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/weigh_in_reminder.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/suggest_field.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

// Weight entry model
class WeightEntry {
  final DateTime date;
  final double weight;

  WeightEntry(this.date, this.weight);
}

// WeightChart widget
class WeightChart extends StatefulWidget {
  const WeightChart({super.key});

  @override
  State<WeightChart> createState() => WeightChartState();
}

// State for WeightChart
class WeightChartState extends State<WeightChart> {
  double? weightGoal; // in kg, null until one is set
  double? _startWeight; // oldest logged weight in kg
  bool _loading = true;
  WeightUnit _unit = WeightUnit.kg; // display preference
  List<WeightEntry> weightData = []; // the last 7 weights in kg

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final unit = await StorageService.getUnit();
    final goal = await StorageService.getWeightGoal();
    final weights = await StorageService.getWeeklyWeight();
    final startWeight = await StorageService.getStartWeight();
    if (!mounted) return;
    setState(() {
      _unit = unit;
      weightGoal = goal;
      weightData = weights;
      _startWeight = startWeight;
      _loading = false;
    });
  }

  // Public refresh to be called by parent route observer
  Future<void> refresh() async {
    setState(() => _loading = true);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }
    if (weightGoal == null && weightData.isEmpty) {
      return _buildWeightGoalPrompt();
    }

    final goal = weightGoal;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrendHeader(
            title: 'Weight',
            logTooltip: 'Log weight',
            goal: goal == null ? null : _unit.formatKg(goal),
            onLog: () => _showWeightGoalInputDialog(context),
            onGoal: () => _showWeightGoalInputDialog(context),
          ),
          if (weightData.isNotEmpty) _buildProgress(),
          const SizedBox(height: 20),
          TrendChart(
            points: [for (final entry in weightData) (date: entry.date, value: _unit.fromKg(entry.weight))],
            goal: goal == null ? null : _unit.fromKg(goal),
            margin: 1,
            axisDecimals: 1,
            format: _unit.format,
          ),
        ],
      ),
    );
  }

  // Current weight and how much of the way from the first logged weight to the goal is done
  Widget _buildProgress() {
    final current = weightData.last.weight;
    final start = _startWeight ?? current;
    final goal = weightGoal;
    final distance = (goal ?? start) - start;
    final progress = distance == 0 ? 1.0 : ((current - start) / distance).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TrendValue(value: _unit.fromKg(current).toStringAsFixed(1), unit: _unit.label),
        if (goal != null)
          GoalProgress(
            value: progress,
            semanticLabel: 'Progress to weight goal',
            start: 'Start ${_unit.formatKg(start)}',
            state: '${(progress * 100).round()}% to goal',
            end: 'Goal ${_unit.formatKg(goal)}',
          ),
      ],
    );
  }

  // First card you see when no weights are set at all, gives button to input today's weight and goal
  Widget _buildWeightGoalPrompt() {
    return GlassCard(
      padding: const EdgeInsets.all(28),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            const GradientMask(child: Icon(Icons.flag, color: Colors.white, size: 44)),
            const SizedBox(height: 12),
            const SectionTitle('Set Your Weight Goal'),
            const SizedBox(height: 10),
            Text(
              'Enter your current weight and desired goal to see your progress chart.',
              style: TextStyle(fontSize: 16, color: context.palette.ink2, height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.edit),
              label: const Text('Input Weight & Goal'),
              onPressed: () => _showWeightGoalInputDialog(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showWeightGoalInputDialog(BuildContext context) {
    final weightController = TextEditingController();
    final goalController = TextEditingController();
    final currentGoal = weightGoal;
    String? weightError;
    String? goalError;

    showGlassDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setDialogState) {
        Future<void> save() async {
          final weightText = weightController.text.trim();
          final goalText = goalController.text.trim();
          final weight = _unit.tryParse(weightText);
          final goal = _unit.tryParse(goalText);
          setDialogState(() {
            // an empty goal keeps the current one, and the goal can be changed on its own
            final nothingEntered = weightText.isEmpty && goalText.isEmpty;
            weightError = nothingEntered
                ? 'Enter your weight'
                : (weightText.isNotEmpty && (weight ?? 0) == 0 ? 'Enter a valid weight' : null);
            goalError = goalText.isNotEmpty && (goal ?? 0) == 0 ? 'Enter a valid weight' : null;
          });
          if (weightError != null || goalError != null) return;

          if (weight != null) await StorageService.upsertDatedWeight(WeightEntry(DateTime.now(), _unit.toKg(weight)));
          if (goal != null) await StorageService.saveWeightGoal(_unit.toKg(goal));
          await WeighInReminder.instance.update();
          await _load();
          if (ctx.mounted) Navigator.of(ctx).pop();
        }

        return GlassDialog(
          title: Text(currentGoal == null ? 'Enter Weight & Goal' : 'Log Weight'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SuggestField(
                controller: weightController,
                options: {for (final entry in weightData.reversed) _unit.fromKg(entry.weight).toStringAsFixed(1)},
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Current Weight (${_unit.label})', errorText: weightError),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: goalController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Weight Goal (${_unit.label})',
                  helperText: currentGoal == null
                      ? 'Optional, you can set it later.'
                      : 'Leave empty to keep ${_unit.formatKg(currentGoal)}.',
                  helperMaxLines: 2,
                  errorText: goalError,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(onPressed: save, child: const Text('Save')),
          ],
        );
      }),
    );
  }
}
