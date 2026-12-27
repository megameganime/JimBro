import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

/// Line chart with one point per date and an optional dashed goal line, used for all values
/// the user tracks over time.
class TrendChart extends StatelessWidget {
  final List<({DateTime date, double value})> points;
  final double? goal;

  /// Free space above and below the line, in the unit of the values.
  final double margin;
  final int axisDecimals;

  /// Writes a value with its unit, for the goal line and the tooltips.
  final String Function(double value) format;

  /// What the line shows, for screen readers.
  final String name;

  const TrendChart({
    super.key,
    required this.name,
    required this.points,
    required this.goal,
    required this.margin,
    required this.axisDecimals,
    required this.format,
  });

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const EmptyChart();
    final goal = this.goal;
    final values = [for (final point in points) point.value, ?goal];
    final labelStep = chartLabelStep(context, points.length);

    return ChartDescription(
      describeTrend(name, points, format, goal: goal),
      height: chartHeight(context, 200),
      child: LineChart(
        LineChartData(
          minY: max(0, values.reduce(min) - margin),
          maxY: values.reduce(max) + margin,
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (goal != null)
                goalLine(context, goal, format),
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
                getTitlesWidget: (value, meta) => ChartLabel(Formats.decimal(value, axisDecimals)),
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
                  return SideTitleWidget(meta: meta, child: ChartLabel(Formats.shortDate(points[index].date)));
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItems: (touched) => [
                for (final spot in touched)
                  LineTooltipItem(
                    '${Formats.shortDate(points[spot.x.round()].date)}\n${format(spot.y)}',
                    const TextStyle(color: Colors.white),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            gradientChartLine(context, [for (final (i, point) in points.indexed) FlSpot(i.toDouble(), point.value)]),
          ],
        ),
      ),
    );
  }
}

/// The [points] of a chart in one sentence.
String describeTrend(String name, List<({DateTime date, double value})> points, String Function(double value) format, {double? goal}) {
  final first = points.first, last = points.last;
  final values = points.length == 1
      ? '${format(first.value)} on ${Formats.date(first.date)}'
      : 'last ${points.length} entries: from ${format(first.value)} on ${Formats.date(first.date)} '
          'to ${format(last.value)} on ${Formats.date(last.date)}';
  return '$name, $values${goal == null ? '' : ', goal ${format(goal)}'}';
}

/// A chart, which screen readers read as one [description] instead of the numbers at its sides.
class ChartDescription extends StatelessWidget {
  final String description;
  final double height;
  final Widget child;

  const ChartDescription(this.description, {super.key, required this.height, required this.child});

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        label: description,
        child: ExcludeSemantics(child: SizedBox(height: height, child: child)),
      );
}

/// The dashed line for a [goal] in a chart.
HorizontalLine goalLine(BuildContext context, double goal, String Function(double value) format) {
  final p = context.palette;
  return HorizontalLine(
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
  );
}

/// Room around a card that starts with a [TrendHeader], whose buttons take more than what is seen of them.
EdgeInsets trendCardPadding(BuildContext context) =>
    EdgeInsets.fromLTRB(20, context.buttonSize > 40 ? 11 : 20, 20, 20);

/// Title of a card with a [TrendChart], with a button to log a value and one for the goal.
class TrendHeader extends StatelessWidget {
  final String title;
  final String? goal;
  final String? goalTooltip;

  /// Null when there can't be a goal.
  final VoidCallback? onGoal;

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
            children: [
              if (onLog case final onLog?)
                _Pill(icon: Icons.add, label: 'Log', color: context.palette.ink, tooltip: logTooltip, onTap: onLog),
              if (onGoal case final onGoal?)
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
    // looks smaller than the area that reacts to a finger
    final pill = TextButton(
      style: TextButton.styleFrom(
        foregroundColor: color,
        backgroundColor: color.withValues(alpha: 0.14),
        side: BorderSide(color: color.withValues(alpha: 0.35)),
        minimumSize: const Size(48, 29),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        visualDensity: VisualDensity.standard,
      ),
      onPressed: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Flexible(child: Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold))),
        ],
      ),
    );
    return tooltip == null ? pill : Tooltip(message: tooltip, child: pill);
  }
}

/// Big current value of a card.
class TrendValue extends StatelessWidget {
  final String value;
  final String unit;

  /// Changes the value.
  final VoidCallback? onTap;

  /// Switches to another unit, when there is one.
  final VoidCallback? onUnit;
  final String? unitTooltip;

  /// Buttons for the settings that belong to the card.
  final List<CardAction> actions;

  const TrendValue({
    super.key,
    required this.value,
    required this.unit,
    this.onTap,
    this.onUnit,
    this.unitTooltip,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF7A5CFF);
    final label = Text(unit, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color));
    return Row(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  excludeFromSemantics: true, // the same as the button of the card
                  onTap: onTap,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GradientText(value, fontSize: 52),
                      if (onUnit == null) Padding(padding: const EdgeInsets.only(left: 4, top: 8), child: label),
                    ],
                  ),
                ),
                if (onUnit != null)
                  Tooltip(
                    message: unitTooltip ?? '',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: onUnit,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 8, 8, 12),
                        child: Row(children: [label, const Icon(Icons.swap_vert, size: 18, color: color)]),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        for (final action in actions) action,
      ],
    );
  }
}

/// Small button of a card for a setting that belongs to it, which stands out when that is on.
class CardAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool isOn;
  final VoidCallback onTap;

  const CardAction({super.key, required this.icon, required this.tooltip, this.isOn = false, required this.onTap});

  @override
  Widget build(BuildContext context) => IconButton(
        icon: Icon(icon, size: 22),
        color: isOn ? context.palette.green : context.palette.muted,
        tooltip: tooltip,
        onPressed: onTap,
      );
}

/// Progress bar towards a goal with labels for its start, its state and its end.
class GoalProgress extends StatelessWidget {
  final double value;
  final String semanticLabel;
  final String start;
  final String state;
  final String end;

  /// Changes the goal.
  final VoidCallback? onTap;

  const GoalProgress({
    super.key,
    required this.value,
    required this.semanticLabel,
    required this.start,
    required this.state,
    required this.end,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(fontSize: 12, color: context.palette.muted);
    final progress = Column(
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
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      excludeFromSemantics: true, // the same as the goal button of the card
      onTap: onTap,
      child: progress,
    );
  }
}
