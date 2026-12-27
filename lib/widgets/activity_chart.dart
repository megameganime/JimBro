import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/activity_stats.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

/// Calories burned per day or week, with weight lifting and cardio in their own colors.
class ActivityChart extends StatefulWidget {
  final List<ActivityEntry> activities;
  final DateTime now;

  const ActivityChart({super.key, required this.activities, required this.now});

  @override
  State<ActivityChart> createState() => _ActivityChartState();
}

class _ActivityChartState extends State<ActivityChart> {
  bool _weekly = false;

  @override
  Widget build(BuildContext context) {
    final periods = groupActivities(widget.activities, widget.now, weekly: _weekly);
    final shown = [for (final period in periods) ...period.entries];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          segments: const [
            ButtonSegment(value: false, label: Text('Days')),
            ButtonSegment(value: true, label: Text('Weeks')),
          ],
          selected: {_weekly},
          onSelectionChanged: (selected) => setState(() => _weekly = selected.single),
        ),
        const SizedBox(height: 16),
        if (shown.every((entry) => entry.countedKcal == 0)) const EmptyChart() else _buildBars(periods),
        if (shown.isNotEmpty) ...[
          const SizedBox(height: 12),
          for (final kind in ActivityKind.values) _buildTotal(kind, shown),
        ],
      ],
    );
  }

  Color _colorOf(ActivityKind kind) =>
      switch (kind) { ActivityKind.lifting => context.palette.lifting, ActivityKind.cardio => context.palette.cardio };

  /// Doubles as the legend.
  Widget _buildTotal(ActivityKind kind, List<ActivityEntry> entries) {
    final p = context.palette;
    final (:minutes, :kcal) = totalOf(entries, kind);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: _colorOf(kind), borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 16,
              children: [
                Text(kind.label, style: TextStyle(color: p.ink2)),
                Text('$kcal kcal in ${formatDuration(minutes)}', style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBars(List<ActivityPeriod> periods) {
    final p = context.palette;
    int kcalOf(ActivityPeriod period, ActivityKind kind) => totalOf(period.entries, kind).kcal;
    int totalKcal(ActivityPeriod period) => ActivityKind.values.fold(0, (sum, kind) => sum + kcalOf(period, kind));

    final height = chartHeight(context, 200);
    final maxY = periods.map(totalKcal).reduce(max) * 1.1;
    final gap = 2 * maxY / height; // two pixels
    final labelStep = chartLabelStep(context, periods.length);
    final barWidth = min(24.0, (MediaQuery.sizeOf(context).width - 112) / periods.length * 0.6);

    BarChartRodData bar(ActivityPeriod period) {
      final parts = <BarChartRodStackItem>[];
      var from = 0.0;
      for (final kind in ActivityKind.values) {
        final kcal = kcalOf(period, kind);
        if (kcal == 0) continue;
        parts.add(BarChartRodStackItem(from == 0 ? 0 : from + gap, from + kcal, _colorOf(kind)));
        from += kcal;
      }
      return BarChartRodData(
        toY: from,
        width: barWidth,
        color: p.surface, // shows between the parts
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        rodStackItems: parts,
      );
    }

    return Semantics(
      container: true,
      label: 'Calories burned per ${_weekly ? 'week' : 'day'}',
      value: [for (final period in periods) '${TrendChart.dateLabel(period.start)}: ${totalKcal(period)}'].join(', '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: BarChart(
            BarChartData(
              minY: 0,
              maxY: maxY,
              barGroups: [
                for (final (i, period) in periods.indexed) BarChartGroupData(x: i, barRods: [bar(period)]),
              ],
              gridData: chartGrid(context),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    maxIncluded: false,
                    getTitlesWidget: (value, meta) => ChartLabel('${value.round()}'),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) => value.round() % labelStep != 0
                        ? const SizedBox.shrink()
                        : SideTitleWidget(meta: meta, child: ChartLabel(TrendChart.dateLabel(periods[value.round()].start))),
                  ),
                ),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipItem: (group, _, _, _) {
                    final period = periods[group.x];
                    if (totalKcal(period) == 0) return null;
                    return BarTooltipItem(
                      [
                        TrendChart.dateLabel(period.start),
                        for (final kind in ActivityKind.values)
                          if (kcalOf(period, kind) case final kcal when kcal > 0) '${kind.label}: $kcal kcal',
                      ].join('\n'),
                      const TextStyle(color: Colors.white),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
