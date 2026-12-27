import 'dart:math';

/// A logged weight and where the trend was on that day, both in kg.
typedef TrendPoint = ({DateTime day, double weight, double trend});

int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// Smooths [weights], oldest first. Each day the trend moves a tenth of the way to the new weight,
/// and after a gap as far as it would have by then. So water and food in the stomach hardly matter.
List<TrendPoint> findTrend(List<({DateTime day, double weight})> weights) {
  final points = <TrendPoint>[];
  for (final (:day, :weight) in weights) {
    final last = points.lastOrNull;
    final trend = last == null
        ? weight
        : last.trend + (weight - last.trend) * (1 - pow(0.9, max(1, daysBetween(last.day, day))));
    points.add((day: day, weight: weight, trend: trend));
  }
  return points;
}

/// How far back a chart goes from its latest entry.
enum ChartRange {
  month('1M', '1 month', 30),
  quarter('3M', '3 months', 91),
  year('1Y', '1 year', 365),
  all('All', 'Everything', null);

  final String label;
  final String description;
  final int? days;

  const ChartRange(this.label, this.description, this.days);

  /// The entries of [points] in this range.
  List<TrendPoint> cut(List<TrendPoint> points) {
    final days = this.days;
    return days == null ? points : points.where((point) => daysBetween(point.day, points.last.day) <= days).toList();
  }

  /// The shortest range with enough of [points] to see something.
  static ChartRange fitting(List<TrendPoint> points) =>
      values.firstWhere((range) => range.cut(points).length >= min(3, points.length));
}

/// At most about [count] of [points], always with the last one.
List<TrendPoint> thinOut(List<TrendPoint> points, int count) {
  final step = (points.length / count).ceil();
  return [
    for (final (i, point) in points.indexed)
      if ((points.length - 1 - i) % max(1, step) == 0) point,
  ];
}
