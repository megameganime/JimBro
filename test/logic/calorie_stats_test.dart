import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/calorie_stats.dart';
import 'package:jim_bro/models/calorie_entry.dart';

void main() {
  test('days are limited to the latest ones', () {
    final entries = [for (var day = 1; day <= 10; day++) CalorieEntry(DateTime(2026, 12, day), 2000 + day)];
    expect(lastDays(entries).map((entry) => entry.date.day), [4, 5, 6, 7, 8, 9, 10]);
    expect(lastDays(entries.take(2).toList()), hasLength(2));
  });

  test('weeks run from Monday to Sunday and average the logged days', () {
    final weeks = weeklyAverages([
      CalorieEntry(DateTime(2026, 12, 20), 1000), // Sunday
      CalorieEntry(DateTime(2026, 12, 21), 2000), // Monday
      CalorieEntry(DateTime(2026, 12, 23), 2500),
      CalorieEntry(DateTime(2026, 12, 27), 2101), // Sunday
    ]);
    expect(weeks.map((week) => week.date), [DateTime(2026, 12, 14), DateTime(2026, 12, 21)]);
    expect(weeks.map((week) => week.kcal), [1000, 2200]);
  });

  test('a week can span a new year and a clock change', () {
    expect(weeklyAverages([CalorieEntry(DateTime(2027, 1, 1), 2000)]).single.date, DateTime(2026, 12, 28));
    expect(weeklyAverages([CalorieEntry(DateTime(2026, 3, 29), 2000)]).single.date, DateTime(2026, 3, 23));
  });

  test('typed calories have to make sense', () {
    expect(tryParseCalories(' 2100 '), 2100);
    for (final invalid in ['', '21.5', '-100', '99999', 'abc']) {
      expect(tryParseCalories(invalid), isNull, reason: invalid);
    }
  });
}
