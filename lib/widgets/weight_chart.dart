import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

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

  // Convert internal WeightEntry list to FlSpot using displayed units.
  List<FlSpot> get chartWeights {
    // ensure we have 7 days (or available), map index -> weight (converted if needed)
    final list = weightData;
    return List.generate(list.length, (i) {
      return FlSpot(i.toDouble(), _unit.fromKg(list[i].weight));
    });
  }

  // Helper to format axis labels in display units
  String _formatAxisLabel(double value) {
    // value is already in display units (because chartWeights converted)
    return value.toStringAsFixed(1);
  }

  double _weightChartMinY(double? wg) {
    final dataValues = chartWeights.map((spot) => spot.y).toList();
    final minDataValue = dataValues.reduce((a, b) => a < b ? a : b);
    final minValue = [
      minDataValue,
      wg ?? minDataValue,
    ].reduce((a, b) => a < b ? a : b);
    return minValue - 1.0; // Add some padding
  }

  double _weightChartMaxY(double? wg) {
    final dataValues = chartWeights.map((spot) => spot.y).toList();
    final maxDataValue = dataValues.reduce((a, b) => a > b ? a : b);
    final maxValue = [
      maxDataValue,
      wg ?? maxDataValue,
    ].reduce((a, b) => a > b ? a : b);
    return maxValue + 1.0; // Add some padding
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }
    if (weightGoal == null && weightData.isEmpty) {
      return _buildWeightGoalPrompt();
    }

    // Convert goal to display units (chartWeights are already in display units)
    final goal = weightGoal;
    final double? goalDisplay = goal == null ? null : _unit.fromKg(goal);

    final labelStep = chartLabelStep(context, weightData.length);
    final minY = chartWeights.isNotEmpty ? _weightChartMinY(goalDisplay) : 0.0;
    final maxY = chartWeights.isNotEmpty ? _weightChartMaxY(goalDisplay) : 10.0;

    return GlassCard(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  const SectionTitle('Weight'),
                  _buildGoalPill(),
                ],
              ),
            ),
            if (weightData.isNotEmpty) _buildProgress(),

            SizedBox(height: 20),

            SizedBox(
              height: chartHeight(context, 200),
              child: LineChart(
                LineChartData(
                  minY: minY,
                  maxY: maxY,
                  // draw a dashed green horizontal line at the goal if set
                  extraLinesData: ExtraLinesData(
                    horizontalLines: goalDisplay != null
                        ? [
                            HorizontalLine(
                              y: goalDisplay,
                              color: context.palette.green,
                              strokeWidth: 2,
                              dashArray: [8, 4],
                              label: HorizontalLineLabel(
                                show: true,
                                alignment: Alignment.topRight,
                                style: TextStyle(
                                  color: context.palette.green,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                                // show formatted goal using current unit preference
                                labelResolver: (hl) => _unit.format(goalDisplay),
                              ),
                            ),
                          ]
                        : [],
                  ),
                  gridData: chartGrid(context),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return ChartLabel(_formatAxisLabel(value));
                        },
                        reservedSize: 40,
                        minIncluded: false,
                        maxIncluded: false,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1, // ask fl_chart to place labels at integer steps
                        getTitlesWidget: (value, meta) {
                          // Only show a label for exact integer indices -> avoids duplicate labels
                          final rounded = value.roundToDouble();
                          if ((value - rounded).abs() > 0.001) return const SizedBox.shrink();

                          final idx = rounded.toInt();
                          if (idx >= 0 && idx < weightData.length && idx % labelStep == 0) {
                            final date = weightData[idx].date;
                            return SideTitleWidget(
                              meta: meta,
                              child: ChartLabel('${date.month}/${date.day}'),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    gradientChartLine(context, chartWeights),
                  ],
                ),
              ),
            ),
          ],
      ),
    );
  }

  Widget _buildGoalPill() {
    final goal = weightGoal;
    final green = context.palette.green;
    return Material(
      color: green.withValues(alpha: 0.14),
      shape: StadiumBorder(side: BorderSide(color: green.withValues(alpha: 0.35))),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showWeightGoalInputDialog(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.flag, color: green, size: 14),
              const SizedBox(width: 6),
              Text(
                goal == null ? 'Set goal' : _unit.formatKg(goal),
                style: TextStyle(fontSize: 12, color: green, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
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
    final labelStyle = TextStyle(fontSize: 12, color: context.palette.muted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GradientText(_unit.fromKg(current).toStringAsFixed(1), fontSize: 52),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _unit.label,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF7A5CFF)),
                ),
              ),
            ],
          ),
        ),
        if (goal != null) ...[
          const SizedBox(height: 10),
          GradientBar(value: progress, height: 18, segments: 5, semanticLabel: 'Progress to weight goal'),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 2,
              children: [
                Text('Start ${_unit.formatKg(start)}', style: labelStyle),
                Text(
                  '${(progress * 100).round()}% to goal',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: context.palette.ink),
                ),
                Text('Goal ${_unit.formatKg(goal)}', style: labelStyle),
              ],
            ),
          ),
        ],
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
          await _load();
          if (ctx.mounted) Navigator.of(ctx).pop();
        }

        return GlassDialog(
          title: Text(currentGoal == null ? 'Enter Weight & Goal' : 'Log Weight'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: weightController,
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
