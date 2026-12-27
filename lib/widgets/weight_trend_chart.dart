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
class WeightTrendChart extends StatefulWidget {
  /// Oldest first, in kg.
  final List<WeightEntry> entries;
  final WeightUnit unit;

  /// In kg.
  final double? goal;
  final double height;
  final void Function(WeightEntry entry)? onTap;

  const WeightTrendChart({super.key, required this.entries, required this.unit, this.goal, this.height = 200, this.onTap});

  @override
  State<WeightTrendChart> createState() => _WeightTrendChartState();
}

class _WeightTrendChartState extends State<WeightTrendChart> {
  // more would only be a blur
  static const _maxPoints = 120;

  ChartRange? _range;

  @override
  Widget build(BuildContext context) {
    if (widget.entries.isEmpty) return const EmptyChart();
    final all = findTrend([for (final entry in widget.entries) (day: entry.date, weight: entry.weight)]);
    final range = _range ?? ChartRange.fitting(all);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (daysBetween(all.first.day, all.last.day) > ChartRange.month.days!) ...[
          SegmentedButton<ChartRange>(
            showSelectedIcon: false,
            style: const ButtonStyle(
              visualDensity: VisualDensity.compact,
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
        SizedBox(height: chartHeight(context, widget.height), child: _buildChart(range.cut(all))),
      ],
    );
  }

  Widget _buildChart(List<TrendPoint> points) {
    final p = context.palette, unit = widget.unit, onTap = widget.onTap;
    final start = points.first.day, span = daysBetween(start, points.last.day);
    final showsDays = points.length <= _maxPoints;
    final shown = thinOut(points, _maxPoints);
    double xOf(TrendPoint point) => daysBetween(start, point.day).toDouble();
    TrendPoint pointAt(double x) => shown.firstWhere((point) => xOf(point) == x);

    final showsYear = span > 330;
    final labelStep = chartLabelStep(context, ((span + 1) * (showsYear ? 1.4 : 1)).ceil());
    final weights = [
      for (final point in shown) ...[unit.fromKg(point.trend), if (showsDays) unit.fromKg(point.weight)],
    ];
    final lowest = weights.reduce(min), highest = weights.reduce(max);
    final wanted = widget.goal == null ? null : unit.fromKg(widget.goal!);
    // a goal far away would press the trend flat
    final room = max(unit.fromKg(3), (highest - lowest) * 1.5);
    final goal = wanted == null || wanted < lowest - room || wanted > highest + room ? null : wanted;
    final values = [lowest, highest, ?goal];
    return LineChart(
      LineChartData(
        // a single day stands in the middle
        minX: span == 0 ? -1 : 0,
        maxX: span == 0 ? 1 : span.toDouble(),
        minY: max(0, values.reduce(min) - 1),
        maxY: values.reduce(max) + 1,
        extraLinesData: ExtraLinesData(horizontalLines: [if (goal != null) goalLine(context, goal, unit.format)]),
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
                  final point = pointAt(spot.x);
                  onTap(WeightEntry(point.day, point.weight));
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
            [for (final point in shown) FlSpot(xOf(point), unit.fromKg(point.trend))],
            showDots: false,
          ),
          if (showsDays)
            LineChartBarData(
              spots: [for (final point in shown) FlSpot(xOf(point), unit.fromKg(point.weight))],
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
        '${widget.unit.formatKg(point.weight)}\nTrend ${widget.unit.formatKg(point.trend)}',
        const TextStyle(color: Colors.white),
      );
}
