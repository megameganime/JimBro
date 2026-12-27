import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/weight_trend.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/trend_chart.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

/// The trend of the weight as a line and the logged weights as small points, placed by their date.
class WeightTrendChart extends StatelessWidget {
  /// Oldest first, in kg.
  final List<WeightEntry> entries;
  final WeightUnit unit;

  /// In kg.
  final double? goal;
  final double height;
  final void Function(WeightEntry entry)? onTap;

  const WeightTrendChart({super.key, required this.entries, required this.unit, this.goal, this.height = 200, this.onTap});

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;
    return HistoryChart(
      name: 'Weight',
      points: findTrend([for (final entry in entries) (day: entry.date, weight: entry.weight)]),
      convert: unit.fromKg,
      format: unit.format,
      goal: goal,
      height: height,
      onTap: onTap == null ? null : (point) => onTap(WeightEntry(point.day, point.weight)),
    );
  }
}

/// Values placed by their date, with a choice of how far back.
class HistoryChart extends StatefulWidget {
  /// Oldest first, as they are stored.
  final List<TrendPoint> points;

  /// From a stored value to the unit of the user.
  final double Function(double stored) convert;

  /// Writes a converted value with its unit.
  final String Function(double converted) format;

  /// Stored like the points.
  final double? goal;

  /// Whether the line shows the trend and not the values.
  final bool isSmoothed;
  final double height;
  final void Function(TrendPoint point)? onTap;

  /// What the line shows, for screen readers.
  final String name;

  const HistoryChart({
    super.key,
    required this.name,
    required this.points,
    required this.convert,
    required this.format,
    this.goal,
    this.isSmoothed = true,
    this.height = 200,
    this.onTap,
  });

  @override
  State<HistoryChart> createState() => _HistoryChartState();
}

class _HistoryChartState extends State<HistoryChart> {
  // more would only be a blur
  static const _maxPoints = 120;

  ChartRange? _range;

  @override
  Widget build(BuildContext context) {
    final all = widget.points;
    if (all.isEmpty) return const EmptyChart();
    final range = _range ?? ChartRange.fitting(all);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (daysBetween(all.first.day, all.last.day) > ChartRange.month.days!) ...[
          SegmentedButton<ChartRange>(
            showSelectedIcon: false,
            style: const ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4)),
            ),
            segments: [
              for (final range in ChartRange.values)
                ButtonSegment(value: range, label: Text(range.label), tooltip: range.description),
            ],
            selected: {range},
            onSelectionChanged: (selected) => setState(() => _range = selected.single),
          ),
          const SizedBox(height: 16),
        ],
        _buildDescribed(range.cut(all)),
      ],
    );
  }

  Widget _buildDescribed(List<TrendPoint> points) => ChartDescription(
        describeTrend(
          widget.name,
          [for (final point in points) (date: point.day, value: widget.convert(point.weight))],
          widget.format,
          goal: widget.goal == null ? null : widget.convert(widget.goal!),
        ),
        height: chartHeight(context, widget.height),
        child: _buildChart(points),
      );

  Widget _buildChart(List<TrendPoint> points) {
    final p = context.palette, convert = widget.convert, onTap = widget.onTap;
    final start = points.first.day, span = daysBetween(start, points.last.day);
    final showsDays = points.length <= _maxPoints;
    final shown = thinOut(points, _maxPoints);
    double xOf(TrendPoint point) => daysBetween(start, point.day).toDouble();
    TrendPoint pointAt(double x) => shown.firstWhere((point) => xOf(point) == x);

    final showsYear = span > 330;
    final labelStep = chartLabelStep(context, ((span + 1) * (showsYear ? 1.4 : 1)).ceil());
    final weights = [
      for (final point in shown) ...[convert(point.trend), if (showsDays) convert(point.weight)],
    ];
    final lowest = weights.reduce(min), highest = weights.reduce(max);
    final wanted = widget.goal == null ? null : convert(widget.goal!);
    // a goal far away would press the trend flat
    final room = max(convert(3), (highest - lowest) * 1.5);
    final goal = wanted == null || wanted < lowest - room || wanted > highest + room ? null : wanted;
    final values = [lowest, highest, ?goal];
    return LineChart(
      LineChartData(
        // a single day stands in the middle
        minX: span == 0 ? -1 : 0,
        maxX: span == 0 ? 1 : span.toDouble(),
        minY: max(0, values.reduce(min) - 1),
        maxY: values.reduce(max) + 1,
        extraLinesData: ExtraLinesData(horizontalLines: [if (goal != null) goalLine(context, goal, widget.format)]),
        gridData: chartGrid(context),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              minIncluded: false,
              maxIncluded: false,
              getTitlesWidget: (value, meta) => ChartLabel(Formats.decimal(value)),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: labelStep.toDouble(),
              maxIncluded: false,
              getTitlesWidget: (value, meta) {
                if (value < 0 || value > span) return const SizedBox.shrink();
                final day = DateTime(start.year, start.month, start.day + value.round());
                return SideTitleWidget(meta: meta, child: ChartLabel(showsYear ? Formats.month(day) : Formats.shortDate(day)));
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        lineTouchData: LineTouchData(
          touchCallback: onTap == null
              ? null
              : (event, response) {
                  final spot = response?.lineBarSpots?.firstOrNull;
                  if (spot == null || event is! FlTapUpEvent) return;
                  onTap(pointAt(spot.x));
                },
          touchTooltipData: LineTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (touched) => [
              for (final (i, spot) in touched.indexed)
                if (i > 0) null else _describe(pointAt(spot.x), showsYear),
            ],
          ),
        ),
        lineBarsData: [
          gradientChartLine(
            context,
            [for (final point in shown) FlSpot(xOf(point), convert(point.trend))],
            showDots: !widget.isSmoothed,
          ),
          if (showsDays && widget.isSmoothed)
            LineChartBarData(
              spots: [for (final point in shown) FlSpot(xOf(point), convert(point.weight))],
              barWidth: 0,
              color: Colors.transparent,
              dotData: FlDotData(
                getDotPainter: (_, _, _, _) =>
                    FlDotCirclePainter(radius: span == 0 ? 4 : 2.5, color: p.ink2, strokeWidth: 0, strokeColor: p.ink2),
              ),
            ),
        ],
      ),
    );
  }

  LineTooltipItem _describe(TrendPoint point, bool showsYear) => LineTooltipItem(
        '${showsYear ? Formats.date(point.day) : Formats.shortDate(point.day)}\n'
        '${widget.format(widget.convert(point.weight))}'
        '${widget.isSmoothed ? '\nTrend ${widget.format(widget.convert(point.trend))}' : ''}',
        const TextStyle(color: Colors.white),
      );
}
