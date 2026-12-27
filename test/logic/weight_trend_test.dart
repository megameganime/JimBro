import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/weight_trend.dart';

void main() {
  final start = DateTime(2026, 3, 1);
  List<TrendPoint> trend(Map<int, double> weights) => findTrend([
        for (final MapEntry(key: day, value: weight) in weights.entries)
          (day: DateTime(start.year, start.month, start.day + day), weight: weight),
      ]);

  test('moves a tenth of the way each day, also over gaps', () {
    expect([for (final point in trend({0: 80, 1: 90, 2: 81})) point.trend], [80, 81, 81]);
    final daily = trend({0: 80, 1: 82, 2: 82, 3: 82}).last.trend;
    expect(trend({0: 80, 3: 82}).last.trend, closeTo(daily, 1e-9));
    expect(trend({0: 80}).single.trend, 80);
    expect(findTrend([]), isEmpty);
  });

  test('one entry that is far too high hardly matters', () {
    final normal = trend({for (var day = 0; day < 30; day++) day: 80});
    final typo = trend({for (var day = 0; day < 30; day++) day: day == 15 ? 88 : 80});
    for (var i = 0; i < 30; i++) {
      expect(typo[i].trend, closeTo(normal[i].trend, 0.81));
    }
  });

  test('days are counted by date, also when the clocks change', () {
    expect(daysBetween(DateTime(2026, 3, 28, 23), DateTime(2026, 3, 30, 1)), 2);
    expect(daysBetween(DateTime(2026, 10, 24), DateTime(2026, 11, 7)), 14);
  });

  test('ranges start with one that shows something', () {
    final daily = trend({for (var day = 0; day < 1500; day++) day: 80});
    expect(ChartRange.fitting(daily), ChartRange.month);
    expect([for (final range in ChartRange.values) range.cut(daily).length], [31, 92, 366, 1500]);
    expect(ChartRange.fitting(trend({0: 80, 50: 81})), ChartRange.quarter);
    expect(ChartRange.fitting(trend({0: 80, 700: 81, 1400: 82})), ChartRange.all);
    expect(ChartRange.fitting(trend({0: 80})), ChartRange.month);
  });

  test('long ranges are thinned out', () {
    final daily = trend({for (var day = 0; day < 1500; day++) day: 80});
    final thin = thinOut(daily, 120);
    expect(thin.length, inInclusiveRange(100, 121));
    expect(thin.last, daily.last);
    expect(thinOut(daily.sublist(0, 5), 120), hasLength(5));
  });
}
