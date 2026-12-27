import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/muscle_sets.dart' show mondayOf;
import 'package:jim_bro/logic/training_weeks.dart';
import 'package:jim_bro/models/activity_entry.dart';

void main() {
  final now = DateTime(2026, 12, 24, 18); // a Thursday
  DateTime week(int ago) => mondayOf(now, weeksAgo: ago);

  TrainingEntry plan(Activity activity, int times, int minutes) =>
      TrainingEntry(id: 1, activity: activity, effort: activity.usual!, timesPerWeek: times, minutes: minutes);

  /// Entries on different days of the week [ago] weeks before.
  List<ActivityEntry> did(Activity activity, int ago, List<int> minutes) => [
        for (final (i, minutes) in minutes.indexed)
          ActivityEntry(day: DateTime(week(ago).year, week(ago).month, week(ago).day + i), activity: activity, effort: activity.usual, minutes: minutes),
      ];

  TrainingWeeks weeks(
    List<TrainingEntry> training,
    List<ActivityEntry> activities, {
    Map<int, List<TrainingEntry>>? planned,
    Set<int> off = const {},
  }) =>
      TrainingWeeks(
        goals: {
          for (final MapEntry(key: ago, value: entries) in (planned ?? {8: training}).entries)
            week(ago): [for (final entry in entries) (activity: entry.activity, timesPerWeek: entry.timesPerWeek, minutes: entry.minutes)],
        },
        weeksOff: {for (final ago in off) week(ago)},
        training: training,
        activities: activities,
        now: now,
      );

  test('workouts are counted, everything else is measured in minutes', () {
    final result = weeks([plan(weightLifting, 4, 60), plan(running, 3, 30)], [
      ...did(weightLifting, 0, [50, 70]),
      ...did(running, 0, [35]),
      ...did(running, 1, [90]),
      ...did(cycling, 0, [90]),
      StepsEntry(day: week(0), total: 9000, walked: 9000, minutes: 90, kcal: 200, extraKcal: 0),
    ]);
    expect([for (final progress in result.progressIn(week(0))) progress.text], ['2 of 4 workouts', '35 of 90 min']);
    expect([for (final progress in result.progressIn(week(1))) progress.isReached], [false, true]);
  });

  test('the same activity in two ways has one goal', () {
    final result = weeks([plan(running, 2, 30), plan(running, 1, 60)], did(running, 0, [60, 60]));
    expect(result.progressIn(week(0)).single.text, '120 of 120 min');
  });

  test('changes later on leave earlier weeks as they were', () {
    final now = [plan(weightLifting, 4, 60)], before = [plan(weightLifting, 2, 60)];
    final result = weeks(now, did(weightLifting, 1, [60, 60]), planned: {5: before, 0: now});
    expect([for (final ago in [0, 1, 5]) result.progressIn(week(ago)).single.goal], [4, 2, 2]);
    expect(result.progressIn(week(6)), isEmpty);
    expect(result.streak, 1);
    expect(weeks(const [], const [], planned: {5: before, 2: const []}).progressIn(week(1)), isEmpty);
  });

  test('weeks in a row', () {
    final training = [plan(weightLifting, 2, 60)];
    List<ActivityEntry> done(List<int> weeksAgo) => [for (final ago in weeksAgo) ...did(weightLifting, ago, [60, 60])];
    expect(weeks(training, done([1, 2, 3])).streak, 3, reason: 'this week is not over');
    expect(weeks(training, done([0, 1, 2, 3])).streak, 4);
    expect(weeks(training, done([1, 3, 4])).streak, 1);
    expect(weeks(training, done([1, 3, 4]), off: {2}).streak, 3);
    expect(weeks(training, done([2, 3])).streak, 0);
    expect(weeks(training, done([for (var ago = 0; ago < 20; ago++) ago])).streak, 9, reason: 'only since it is planned');
    expect(weeks(training, const [], off: {for (var ago = 0; ago < 9; ago++) ago}).streak, 0);
  });

  test('offers what was really done after four weeks', () {
    final lifting = [plan(weightLifting, 4, 60)];
    List<ActivityEntry> each(Activity activity, List<int> minutes, {int count = 4}) =>
        [for (var ago = 1; ago <= count; ago++) ...did(activity, ago, minutes)];
    final less = weeks(lifting, each(weightLifting, [50, 48])).differences.single.done!;
    expect([less.timesPerWeek, less.minutes, less.id], [2, 50, 1]);
    expect(weeks(lifting, each(weightLifting, [60, 60, 60, 60])).differences, isEmpty);
    expect(weeks(lifting, [...each(weightLifting, [60, 60, 60, 60], count: 3), ...did(weightLifting, 4, [60])]).differences, isEmpty);
    expect(weeks(lifting, const []).differences.single.done, isNull);
    expect(weeks(lifting, const [], planned: {3: lifting}).differences, isEmpty, reason: 'planned for three weeks');
    expect(weeks(lifting, const [], planned: {8: lifting}, off: {1, 2, 3, 4, 5}).differences, isEmpty);
    final running2 = [plan(running, 2, 30)];
    expect(weeks(running2, each(running, [28, 28])).differences, isEmpty);
    final more = weeks(running2, each(running, [40, 40, 40])).differences.single.done!;
    expect([more.timesPerWeek, more.minutes], [3, 40]);
  });

  test('vigorous minutes count twice for the WHO, and strength by day', () {
    ActivityEntry entry(Activity activity, Effort? effort, int minutes, [int day = 0]) =>
        ActivityEntry(day: DateTime(week(0).year, week(0).month, week(0).day + day), activity: activity, effort: effort, minutes: minutes);
    final result = weeks(const [], [
      entry(running, running.efforts.last, 20),
      entry(walking, const Effort(3.5, 'brisk'), 30),
      entry(walking, const Effort(2, 'slow'), 30),
      entry(weightLifting, weightLifting.usual, 60),
      entry(weightLifting, weightLifting.usual, 60),
      entry(findActivity('body_weight'), findActivity('body_weight').usual, 20, 2),
    ]);
    expect([result.moderateMinutesIn(week(0)), result.strengthDaysIn(week(0)), result.minutesIn(week(0))], [70, 2, 220]);
  });
}
