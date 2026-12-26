import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

/// Line chart with one point per date and an optional dashed goal line, used for all values
/// the user tracks over time.
class TrendChart extends StatelessWidget {
  final List<({DateTime date, double value})> points;
  final double? goal;

  /// The goal of each point, when it isn't always the same.
  final List<double>? goals;

  /// Free space above and below the line, in the unit of the values.
  final double margin;
  final int axisDecimals;

  /// Writes a value with its unit, for the goal line and the tooltips.
  final String Function(double value) format;

  const TrendChart({
    super.key,
    required this.points,
    required this.goal,
    this.goals,
    required this.margin,
    required this.axisDecimals,
    required this.format,
  });

  static String dateLabel(DateTime date) => '${date.month}/${date.day}';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (points.isEmpty) return const EmptyChart();
    final goals = this.goals?.toSet().length == 1 ? null : this.goals;
    final goal = goals == null ? this.goals?.first ?? this.goal : null;
    final values = [for (final point in points) point.value, ?goal, ...?goals];
    final labelStep = chartLabelStep(context, points.length);

    return SizedBox(
      height: chartHeight(context, 200),
      child: LineChart(
        LineChartData(
          minY: max(0, values.reduce(min) - margin),
          maxY: values.reduce(max) + margin,
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (goal != null)
                HorizontalLine(
                  y: goal,
                  color: p.green,
                  strokeWidth: 2,
                  dashArray: [8, 4],
                  label: HorizontalLineLabel(
                    show: true,
                    alignment: Alignment.topRight,
                    style: TextStyle(color: p.green, fontSize: 12, fontWeight: FontWeight.w600),
                    labelResolver: (_) => format(goal),
                  ),
                ),
            ],
          ),
          gridData: chartGrid(context),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                minIncluded: false,
                maxIncluded: false,
                getTitlesWidget: (value, meta) => ChartLabel(value.toStringAsFixed(axisDecimals)),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1, // one label per point
                getTitlesWidget: (value, meta) {
                  final index = value.round();
                  final isPoint = (value - index).abs() < 0.001 && index >= 0 && index < points.length;
                  if (!isPoint || index % labelStep != 0) return const SizedBox.shrink();
                  return SideTitleWidget(meta: meta, child: ChartLabel(dateLabel(points[index].date)));
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            // only the values, not the goal
            getTouchedSpotIndicator: (bar, spots) => bar.isStepLineChart
                ? [for (final _ in spots) null]
                : defaultTouchedIndicators(bar, spots),
            touchTooltipData: LineTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItems: (touched) => [
                for (final spot in touched)
                  if (spot.bar.isStepLineChart)
                    null
                  else
                    LineTooltipItem(
                      [
                        dateLabel(points[spot.x.round()].date),
                        format(spot.y),
                        if (goals != null) 'Goal ${format(goals[spot.x.round()])}',
                      ].join('\n'),
                      const TextStyle(color: Colors.white),
                    ),
              ],
            ),
          ),
          lineBarsData: [
            if (goals != null)
              LineChartBarData(
                spots: [for (final (i, goal) in goals.indexed) FlSpot(i.toDouble(), goal)],
                isStepLineChart: true,
                lineChartStepData: const LineChartStepData(stepDirection: LineChartStepData.stepDirectionMiddle),
                color: p.green,
                dashArray: [8, 4],
                dotData: const FlDotData(show: false),
              ),
            gradientChartLine(context, [for (final (i, point) in points.indexed) FlSpot(i.toDouble(), point.value)]),
          ],
        ),
      ),
    );
  }
}

/// Title of a card with a [TrendChart], with a button to log a value and one for the goal.
class TrendHeader extends StatelessWidget {
  final String title;
  final String? goal;
  final String? goalTooltip;
  final VoidCallback onGoal;

  /// Shows a button to log a value. Null when that is done with the goal button.
  final VoidCallback? onLog;
  final String? logTooltip;

  const TrendHeader({
    super.key,
    required this.title,
    required this.goal,
    this.goalTooltip,
    required this.onGoal,
    this.onLog,
    this.logTooltip,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          SectionTitle(title),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (onLog case final onLog?)
                _Pill(icon: Icons.add, label: 'Log', color: context.palette.ink, tooltip: logTooltip, onTap: onLog),
              _Pill(icon: Icons.flag, label: goal ?? 'Set goal', color: context.palette.green, tooltip: goalTooltip, onTap: onGoal),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final String? tooltip;
  final VoidCallback onTap;

  const _Pill({required this.icon, required this.label, required this.color, this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pill = Material(
      color: color.withValues(alpha: 0.14),
      shape: StadiumBorder(side: BorderSide(color: color.withValues(alpha: 0.35))),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
    return tooltip == null ? pill : Tooltip(message: tooltip, child: pill);
  }
}

/// Big current value of a card with a [TrendChart].
class TrendValue extends StatelessWidget {
  final String value;
  final String unit;

  const TrendValue({super.key, required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GradientText(value, fontSize: 52),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(unit, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF7A5CFF))),
          ),
        ],
      ),
    );
  }
}

/// Progress bar towards a goal with labels for its start, its state and its end.
class GoalProgress extends StatelessWidget {
  final double value;
  final String semanticLabel;
  final String start;
  final String state;
  final String end;

  const GoalProgress({
    super.key,
    required this.value,
    required this.semanticLabel,
    required this.start,
    required this.state,
    required this.end,
  });

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(fontSize: 12, color: context.palette.muted);
    return Column(
      children: [
        const SizedBox(height: 10),
        GradientBar(value: value, height: 18, segments: 5, semanticLabel: semanticLabel),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 2,
            children: [
              Text(start, style: muted),
              Text(state, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: context.palette.ink)),
              Text(end, style: muted),
            ],
          ),
        ),
      ],
    );
  }
}
