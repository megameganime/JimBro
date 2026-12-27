import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/workout_models.dart';

final _wednesday = DateTime(2026, 12, 23, 12);

List<PlannedReminder> _planned(
  ReminderSettings settings, {
  DateTime? now,
  Map<int, int> eaten = const {}, // by day of the month
  Map<int, int> burned = const {},
  int? goal = 2000,
  double? weightKg = 80,
  bool weighedToday = false,
  int days = 7,
  bool weekly = true,
  PlanOfTheDay? training,
  DateTime? lastMeasured,
}) =>
    planReminders(
      settings: settings,
      plan: CaloriePlan(
        analysis: BodyAnalysis(profile: const BodyProfile(), weightKg: weightKg, now: now ?? _wednesday),
        goal: goal,
        entries: [for (final MapEntry(key: day, value: kcal) in eaten.entries) CalorieEntry(DateTime(2026, 12, day), kcal)],
        activities: [
          for (final MapEntry(key: day, value: kcal) in burned.entries)
            ActivityEntry(day: DateTime(2026, 12, day), activity: running, minutes: 30, kcal: kcal),
        ],
        now: now ?? _wednesday,
      ),
      weighedToday: weighedToday,
      training: training,
      lastMeasured: lastMeasured,
      days: days,
      weekly: weekly,
    );

/// When a phone shows [reminders] during the [days] after [now]. It ignores the start date of
/// reminders that repeat.
List<DateTime> _shownOnPhone(List<PlannedReminder> reminders, {DateTime? now, required int days}) {
  now ??= _wednesday;
  final end = DateTime(now.year, now.month, now.day + days);
  return [
    for (final reminder in reminders)
      if (!reminder.repeats)
        reminder.time
      else
        for (var day = 0; day <= days; day++)
          if (DateTime(now.year, now.month, now.day + day, reminder.time.hour, reminder.time.minute) case final time
              when time.weekday == reminder.time.weekday && time.isAfter(now))
            time,
  ].where((time) => time.isBefore(end)).toList()
    ..sort();
}

void main() {
  group('weigh-in', () {
    const evening = ReminderSettings(weighIn: 20 * 60), morning = ReminderSettings(weighIn: 7 * 60 + 30);

    test('comes once a day on a phone, for two weeks without opening the app', () {
      for (final settings in [morning, evening]) {
        final shown = _shownOnPhone(_planned(settings), days: 14);
        expect(shown.map((time) => time.day).toSet(), hasLength(shown.length));
        expect(shown, hasLength(settings == morning ? 13 : 14));
      }
    });

    test('skips a day that already has a weight, also on a phone', () {
      final shown = _shownOnPhone(_planned(evening, weighedToday: true), days: 14);
      expect(shown.first, DateTime(2026, 12, 24, 20));
      expect(shown, hasLength(13));
    });

    test('keeps coming for as long as the app is not opened', () {
      expect(_shownOnPhone(_planned(morning), days: 60), hasLength(59));
    });

    test('is planned day by day where nothing can repeat', () {
      final planned = _planned(morning, days: 30, weekly: false);
      expect(planned, hasLength(30));
      expect(planned.any((reminder) => reminder.repeats), isFalse);
    });

    test('keeps its time when the clock changes', () {
      final planned = _planned(morning, now: DateTime(2026, 3, 28, 12), weekly: false);
      expect(planned.map((reminder) => (reminder.time.hour, reminder.time.minute)).toSet(), {(7, 30)});
    });
  });

  group('meals', () {
    const meals = ReminderSettings(meals: true);
    List<PlannedReminder> on(List<PlannedReminder> planned, int day) =>
        planned.where((reminder) => reminder.time.day == day).toList();

    test('say how much to eat, with a different dish on other days', () {
      final planned = _planned(meals, eaten: {23: 500});
      final lunches = planned.where((reminder) => reminder.title == 'Time for lunch').toList();
      expect(lunches, hasLength(8));
      for (final lunch in lunches) {
        expect(lunch.body, matches(r'^About 700 kcal, for example .+\.$'));
      }
      expect(lunches.map((lunch) => lunch.body).toSet().length, greaterThan(3));
    });

    test('take into account what was eaten today', () {
      final today = on(_planned(meals, eaten: {23: 1700}), 23);
      expect(today.map((reminder) => reminder.title), ['Time for a snack', 'Time for dinner']);
      expect(today.last.body, startsWith('About 230 kcal'));
      expect(on(_planned(meals, eaten: {23: 2500}), 23), isEmpty);
      expect(on(_planned(meals, eaten: {23: 2500}), 24), hasLength(4));
    });

    test('come without a goal too', () {
      final planned = _planned(meals, goal: null);
      expect(on(planned, 23), hasLength(3));
      expect(planned.map((reminder) => reminder.body).toSet(), {'Set a calorie goal to see how much to eat.'});
    });
  });

  group('burning calories', () {
    const burn = ReminderSettings(burn: 10 * 60);

    test('comes the day after going over the goal, once', () {
      final reminder = _planned(burn, eaten: {23: 2400}).single;
      expect(reminder.time, DateTime(2026, 12, 24, 10));
      expect(reminder.title, '400 kcal over your goal yesterday');
      expect(reminder.repeats, isFalse);
      // 400 kcal / (7.5 x 80 kg) and 400 kcal / (3.8 x 80 kg) hours
      expect(reminder.body, '40 min of jogging or 2 × 40 min of brisk walking burns that.');
    });

    test('is still planned the next morning, but not after its time', () {
      expect(_planned(burn, now: DateTime(2026, 12, 24, 8), eaten: {23: 2400}).single.time, DateTime(2026, 12, 24, 10));
      expect(_planned(burn, now: DateTime(2026, 12, 24, 11), eaten: {23: 2400}), isEmpty);
    });

    test('is about the whole week on Mondays', () {
      final sunday = DateTime(2026, 12, 27, 20);
      expect(_planned(burn, now: sunday, eaten: {21: 2500, 22: 2500, 27: 1900}).single.title,
          '900 kcal over your goal last week');
      expect(_planned(burn, now: sunday, eaten: {21: 1000, 27: 2300}).single.title, '300 kcal over your goal yesterday');
      expect(_planned(burn, now: sunday, eaten: {21: 2100, 27: 1500}), isEmpty);
    });

    test('is not needed for what was already burned', () {
      expect(_planned(burn, eaten: {23: 2400}, burned: {23: 300}).single.title, '100 kcal over your goal yesterday');
      expect(_planned(burn, eaten: {23: 2400}, burned: {23: 400}), isEmpty);
      // before breakfast on the next day
      final morning = DateTime(2026, 12, 24, 8);
      expect(_planned(burn, now: morning, eaten: {23: 2400}, burned: {24: 150}).single.title, '250 kcal over your goal yesterday');
      expect(_planned(burn, now: morning, eaten: {23: 2400}, burned: {24: 400}), isEmpty);
    });

    test('asks for the weight when it is missing', () {
      expect(_planned(burn, eaten: {23: 2400}, weightKg: null).single.body, contains('Log your weight'));
    });

    test('does not come without going over the goal', () => expect(_planned(burn, eaten: {23: 1900}), isEmpty));
  });

  group('training', () {
    const evening = ReminderSettings(training: 17 * 60);
    final push = WorkoutTemplate(id: 'push', name: 'Push', exerciseNames: []);
    final pull = WorkoutTemplate(id: 'pull', name: 'Pull', exerciseNames: []);
    WorkoutInstance done(WorkoutTemplate template) =>
        WorkoutInstance(id: 'w', templateId: template.id, date: _wednesday, exercises: [], finished: true);

    test('comes on the planned weekdays, every week', () {
      final plan = TrainingPlan(week: [push, null, pull, null, null, null, null]);
      final reminders = _planned(evening, training: PlanOfTheDay(plan, _wednesday));
      expect([for (final reminder in reminders) '${reminder.time.day} ${reminder.body}'], ['23 Pull', '28 Push', '30 Pull']);
      expect(_shownOnPhone(reminders, days: 14).map((time) => time.day), [23, 28, 30, 4]);
      final after = _planned(evening, training: PlanOfTheDay(plan, _wednesday, workouts: [done(pull)]));
      expect(after.map((reminder) => reminder.time.day), [28, 30]);
    });

    test('names the next workout when they take turns', () {
      final plan = TrainingPlan(rotates: true, rotation: [push, pull]);
      expect({for (final reminder in _planned(evening, training: PlanOfTheDay(plan, _wednesday))) reminder.body}, {'Push'});
      final after = _planned(evening, training: PlanOfTheDay(plan, _wednesday, done: ['push'], workouts: [done(push)]));
      expect([after.first.time.day, after.first.body], [24, 'Pull']);
    });

    test('does not come without a plan', () {
      expect(_planned(evening), isEmpty);
      expect(_planned(evening, training: PlanOfTheDay(const TrainingPlan(), _wednesday)), isEmpty);
    });

    test('stays within what iOS allows', () {
      final plan = CaloriePlan(
        analysis: BodyAnalysis(profile: const BodyProfile(), weightKg: 80, now: DateTime(2026, 12, 23, 1)),
        goal: 2000,
        entries: [CalorieEntry(DateTime(2026, 12, 22), 2400)],
        meals: [for (var hour = 8; hour < 8 + MealTime.maxPerDay; hour++) MealTime(MealKind.snack, hour * 60)],
        now: DateTime(2026, 12, 23, 1),
      );
      final reminders = planReminders(
        settings: const ReminderSettings(weighIn: 420, meals: true, burn: 600, training: 1020),
        plan: plan,
        training: PlanOfTheDay(TrainingPlan(rotates: true, rotation: [push]), plan.now),
        weighedToday: false,
        days: 7,
        weekly: true,
      );
      expect(reminders, hasLength(64));
      expect(reminders.where((reminder) => reminder.kind == ReminderKind.training && reminder.time.day < 30), hasLength(7));
    });
  });

  test('all reminders are sorted by time', () {
    final times = _planned(const ReminderSettings(weighIn: 480, meals: true, burn: 600), eaten: {23: 2400})
        .map((reminder) => reminder.time)
        .toList();
    expect(times, [...times]..sort());
  });

  test('measuring comes back every four weeks after the last time', () {
    const settings = ReminderSettings(measure: 8 * 60);
    List<DateTime> after(DateTime? last, {DateTime? now}) =>
        [for (final reminder in _planned(settings, lastMeasured: last, now: now)) reminder.time];
    final today = DateTime(_wednesday.year, _wednesday.month, _wednesday.day);
    DateTime day(int ahead) => DateTime(today.year, today.month, today.day + ahead, 8);
    final morning = DateTime(today.year, today.month, today.day, 7), evening = DateTime(today.year, today.month, today.day, 20);
    expect(after(null), isEmpty);
    expect(after(today, now: morning), [day(28)]);
    expect(after(day(-3), now: morning), [day(25), day(53)]);
    expect(after(day(-28), now: morning), [day(0), day(28)]);
    expect(after(day(-28), now: evening), [day(28)]);
    expect(after(day(-40), now: morning), [day(16), day(44)]);
    expect(_planned(settings, lastMeasured: day(-3)).every((reminder) => !reminder.repeats), isTrue);
  });
}
