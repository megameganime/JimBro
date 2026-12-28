import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/logic/typing_mistakes.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/reminder_tiles.dart';
import 'package:jim_bro/widgets/suggest_field.dart';
import 'package:jim_bro/widgets/trend_chart.dart';
import 'package:jim_bro/widgets/typing_question.dart';
import 'package:jim_bro/widgets/weight_trend_chart.dart';

// Weight entry model
class WeightEntry {
  final DateTime date;
  final double weight;

  WeightEntry(this.date, this.weight);
}

/// All logged body weights in kg, to compare a new one with.
Future<List<({DateTime day, double weight})>> getLoggedWeights() async =>
    [for (final entry in await StorageService.getWeights()) (day: entry.date, weight: entry.weight)];

// WeightChart widget
class WeightChart extends StatefulWidget {
  final BodyAnalysis analysis;
  final ReminderSettings reminders;

  /// Called after a weight, the goal or a setting was changed.
  final Future<void> Function() onChanged;

  const WeightChart({super.key, required this.analysis, required this.reminders, required this.onChanged});

  @override
  State<WeightChart> createState() => WeightChartState();
}

// State for WeightChart
class WeightChartState extends State<WeightChart> {
  double? weightGoal; // in kg, null until one is set
  bool _loading = true;
  WeightUnit _unit = WeightUnit.kg; // display preference
  List<WeightEntry> weightData = []; // all weights in kg, oldest first

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final unit = await StorageService.getUnit();
    final goal = await StorageService.getWeightGoal();
    final weights = await StorageService.getWeights();
    if (!mounted) return;
    setState(() {
      _unit = unit;
      weightGoal = goal;
      weightData = weights;
      _loading = false;
    });
  }

  // Public refresh to be called by parent route observer
  Future<void> refresh() => _load();

  Future<void> _setUnit(WeightUnit unit) async {
    await StorageService.setUnit(unit);
    if (mounted) setState(() => _unit = unit);
    await widget.onChanged();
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
      padding: trendCardPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrendHeader(
            title: 'Weight',
            goal: goal == null ? null : _unit.formatKg(goal),
            goalTooltip: 'Log weight or change goal',
            onGoal: showLogDialog,
          ),
          if (weightData.isNotEmpty) _buildProgress(),
          const SizedBox(height: 20),
          WeightTrendChart(entries: weightData, unit: _unit, goal: goal),
          ..._buildPace(),
        ],
      ),
    );
  }

  /// The same numbers as on the stats page.
  List<Widget> _buildPace() {
    final trend = widget.analysis.weeklyTrendKg, weeks = widget.analysis.weeksToGoalAtTrend, goal = widget.analysis.goalKg;
    if (trend == null) return const [];
    final style = TextStyle(color: context.palette.ink2, fontSize: 13), now = widget.analysis.now;
    return [
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 16,
          children: [
            Text('${trend < 0 ? '-' : '+'}${_unit.formatKg(trend.abs())} per week', style: style),
            if (weeks != null && goal != null)
              Text(
                '${_unit.formatKg(goal)} around ${Formats.date(DateTime(now.year, now.month, now.day + (weeks * 7).round()))}',
                style: style,
              ),
          ],
        ),
      ),
    ];
  }

  // Current weight and how much of the way from the first logged weight to the goal is done
  Widget _buildProgress() {
    final current = weightData.last.weight;
    final start = weightData.first.weight;
    final goal = weightGoal;
    final distance = (goal ?? start) - start;
    final progress = distance == 0 ? 1.0 : ((current - start) / distance).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TrendValue(
          value: Formats.decimal(_unit.fromKg(current)),
          unit: _unit.label,
          onTap: showLogDialog,
          onUnit: () => _setUnit(_otherUnit),
          unitTooltip: 'Units: ${_unit.label} (tap to switch to ${_otherUnit.label})',
          actions: [
            CardAction(
              icon: Icons.history,
              tooltip: 'Edit logged weights',
              onTap: () => Navigator.of(context).pushNamed('/weight-edit'),
            ),
            reminderAction(context, ReminderKind.weighIn, reminders: widget.reminders, onChanged: widget.onChanged),
          ],
        ),
        if (goal != null)
          GoalProgress(
            value: progress,
            semanticLabel: 'Progress to weight goal',
            start: 'Start ${_unit.formatKg(start)}',
            state: '${(progress * 100).round()}% to goal',
            end: 'Goal ${_unit.formatKg(goal)}',
            onTap: showLogDialog,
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
              onPressed: showLogDialog,
            ),
          ],
        ),
      ),
    );
  }

  WeightUnit get _otherUnit => _unit == WeightUnit.kg ? WeightUnit.lb : WeightUnit.kg;

  /// Asks for the weight of today and the goal.
  void showLogDialog() {
    final isFirst = weightData.isEmpty;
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
          double? toKg(String text) => switch (_unit.tryParse(text)) { final typed? => _unit.toKg(typed), null => null };
          final weight = toKg(weightText), goal = toKg(goalText);
          setDialogState(() {
            // an empty goal keeps the current one, and the goal can be changed on its own
            final nothingEntered = weightText.isEmpty && goalText.isEmpty;
            weightError = nothingEntered
                ? 'Enter your weight'
                : (weightText.isEmpty ? null : findBodyWeightError(weight, _unit));
            goalError = goalText.isEmpty ? null : findBodyWeightError(goal, _unit);
          });
          if (weightError != null || goalError != null) return;

          if (weight != null) {
            final question = askAboutBodyWeight(weight, DateTime.now(), await getLoggedWeights(), _unit);
            if (!ctx.mounted || !await confirmTyped(ctx, [?question])) return;
            await StorageService.upsertDatedWeight(WeightEntry(DateTime.now(), weight));
          }
          if (goal != null) await StorageService.saveWeightGoal(goal);
          await Reminders.instance.update();
          await _load();
          await widget.onChanged();
          if (ctx.mounted) Navigator.of(ctx).pop();
        }

        return GlassDialog(
          title: Text(currentGoal == null ? 'Enter Weight & Goal' : 'Log Weight'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // later the unit can be changed on the card
              if (isFirst) ...[
                SegmentedButton<WeightUnit>(
                  showSelectedIcon: false,
                  segments: [for (final unit in WeightUnit.values) ButtonSegment(value: unit, label: Text(unit.label))],
                  selected: {_unit},
                  onSelectionChanged: (selected) async {
                    await _setUnit(selected.single);
                    if (ctx.mounted) setDialogState(() {});
                  },
                ),
                const SizedBox(height: 12),
              ],
              SuggestField(
                controller: weightController,
                options: {for (final entry in weightData.reversed.take(7)) Formats.decimal(_unit.fromKg(entry.weight))},
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Current Weight (${_unit.label})', errorText: weightError),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: goalController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Weight Goal (${_unit.label})',
                  helperText: currentGoal == null ? 'Optional, you can set it later.' : null,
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
