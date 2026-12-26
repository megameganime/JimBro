import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/activity_stats.dart';
import 'package:jim_bro/models/activity_entry.dart';

void main() {
  ActivityEntry entry(DateTime day, {Activity activity = running, int minutes = 30, int? kcal = 300}) =>
      ActivityEntry(day: day, activity: activity, minutes: minutes, kcal: kcal);

  test('days without activity are shown too', () {
    final days = groupActivities(
      [entry(DateTime(2026, 12, 19)), entry(DateTime(2026, 12, 20)), entry(DateTime(2026, 12, 26)), entry(DateTime(2026, 12, 26))],
      DateTime(2026, 12, 26, 15),
      weekly: false,
    );
    expect(days.map((day) => day.start.day), [20, 21, 22, 23, 24, 25, 26]);
    expect(days.map((day) => day.entries.length), [1, 0, 0, 0, 0, 0, 2]);
  });

  test('weeks start on Monday, also when the clock changes', () {
    final weeks = groupActivities(
      [entry(DateTime(2026, 3, 22)), entry(DateTime(2026, 3, 23)), entry(DateTime(2026, 3, 29)), entry(DateTime(2026, 3, 30))],
      DateTime(2026, 3, 31, 9),
      weekly: true,
    );
    expect(weeks.map((week) => (week.start.month, week.start.day)), [(2, 16), (2, 23), (3, 2), (3, 9), (3, 16), (3, 23), (3, 30)]);
    expect(weeks.map((week) => week.entries.length), [0, 0, 0, 0, 1, 2, 1]);
  });

  test('lifting and cardio are counted apart', () {
    final day = DateTime(2026, 12, 26);
    final entries = [
      entry(day, activity: weightLifting, minutes: 60, kcal: 200),
      entry(day, activity: running, minutes: 30, kcal: 300),
      entry(day, activity: walking, minutes: 20, kcal: null),
    ];
    expect(totalOf(entries, ActivityKind.lifting), (minutes: 60, kcal: 200));
    expect(totalOf(entries, ActivityKind.cardio), (minutes: 50, kcal: 300));
  });

  test('long times are in hours', () {
    expect([0, 45, 60, 95].map(formatDuration), ['0 min', '45 min', '1 h', '1 h 35 min']);
  });
}
