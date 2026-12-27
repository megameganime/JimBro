import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/meal.dart';

final _wednesday = DateTime(2026, 12, 23, 12);

CaloriePlan _plan({
  int? goal = 2000,
  Map<int, int> eaten = const {}, // by day of the month
  Map<int, int> burned = const {},
  DateTime? now,
  BodyProfile profile = const BodyProfile(),
  double? weightKg,
  double? goalKg,
  List<MealTime> meals = MealTime.recommended,
}) {
  now ??= _wednesday;
  return CaloriePlan(
    analysis: BodyAnalysis(profile: profile, weightKg: weightKg, goalKg: goalKg, now: now),
    goal: goal,
    entries: [for (final MapEntry(key: day, value: kcal) in eaten.entries) CalorieEntry(DateTime(2026, 12, day), kcal)],
    activities: [
      for (final MapEntry(key: day, value: kcal) in burned.entries)
        ActivityEntry(day: DateTime(2026, 12, day), activity: running, minutes: 30, kcal: kcal),
    ],
    meals: meals,
    now: now,
  );
}

List<(BurnPeriod, int)> _toBurn(CaloriePlan plan) => [for (final (:period, :kcal) in plan.toBurn) (period, kcal)];

List<(MealKind, int)> _left(CaloriePlan plan) => [for (final (:meal, :kcal) in plan.mealsLeft) (meal.kind, kcal)];

void main() {
  final adult = BodyProfile(
    birthDate: DateTime(1996, 1, 1), gender: Gender.male, heightCm: 180, dailyLife: DailyLife.someWalking);

  group('recommended calories', () {
    int? recommended({double? weightKg = 80, double? goalKg}) =>
        _plan(profile: adult, weightKg: weightKg, goalKg: goalKg).analysis.recommendedCalories;

    test('depend on whether the weight should stay, go down or go up', () {
      // 10 x 80 + 6.25 x 180 - 5 x 30 + 5 = 1780 at rest, x 1.65
      expect(recommended(), 2950);
      expect(recommended(goalKg: 80), 2950);
      expect(recommended(goalKg: 75), 2300);
      expect(recommended(goalKg: 85), 3250);
    });

    test('never lead to an unhealthy weight', () => expect(recommended(goalKg: 50), 2950));

    test('need body details', () => expect(recommended(weightKg: null), isNull));

    test('are only used without an own goal', () {
      expect(_plan(goal: null, profile: adult, weightKg: 80).target, 2950);
      expect(_plan(goal: 2000, profile: adult, weightKg: 80).target, 2000);
      expect(_plan(goal: null).target, isNull);
    });
  });

  group('meals', () {
    test('share the goal on a normal day', () {
      final plan = _plan();
      expect([for (final meal in plan.meals) plan.plannedFor(meal)], [500, 700, 200, 600]);
    });

    test('that are still ahead share what is left', () {
      expect(_left(_plan(eaten: {23: 500})), [(MealKind.lunch, 700), (MealKind.snack, 200), (MealKind.dinner, 600)]);
      expect(_left(_plan(eaten: {23: 900}, now: DateTime(2026, 12, 23, 18))), [(MealKind.dinner, 900)]);
    });

    test('that were eaten early are not suggested again', () {
      expect(_left(_plan(eaten: {23: 1200})), [(MealKind.snack, 200), (MealKind.dinner, 600)]);
      // dinner is still far away
      expect(_left(_plan(eaten: {23: 1800})), [(MealKind.snack, 50), (MealKind.dinner, 150)]);
    });

    test('do not get everything when little was logged', () {
      expect(_left(_plan(now: DateTime(2026, 12, 23, 19))), [(MealKind.dinner, 900)]);
    });

    test('are replaced by one more when all are over', () {
      final late = DateTime(2026, 12, 23, 22);
      expect(_left(_plan(eaten: {23: 1700}, now: late)), [(MealKind.snack, 300)]);
      expect(_left(_plan(eaten: {23: 1000}, now: late)), [(MealKind.dinner, 900)]);
    });

    test('end when the goal is reached', () {
      expect(_plan(eaten: {23: 1980}).mealsLeft, isEmpty);
      expect(_plan(eaten: {23: 2600}).left, -600);
      expect(_plan(eaten: {23: 2600}).mealsLeft, isEmpty);
    });

    test('of an own schedule share the goal too', () {
      const meals = [MealTime(MealKind.lunch, 720), MealTime(MealKind.lunch, 1080)];
      final plan = _plan(meals: meals);
      expect([for (final meal in meals) plan.plannedFor(meal)], [1000, 1000]);
    });

    test('also get what was burned today', () {
      final plan = _plan(eaten: {23: 500}, burned: {22: 900, 23: 300});
      expect([plan.burnedToday, plan.budget, plan.left], [300, 2300, 1800]);
      expect(_left(plan), [(MealKind.lunch, 840), (MealKind.snack, 240), (MealKind.dinner, 720)]);
      expect([for (final meal in plan.meals) plan.plannedFor(meal)], [500, 700, 200, 600], reason: 'other days stay the same');
    });
  });

  group('going over the goal', () {
    test('counts for the day', () {
      expect(_plan(eaten: {23: 2350}).overOn(_wednesday), 350);
      expect(_plan(eaten: {23: 2000}).overOn(_wednesday), 0);
      expect(_plan(eaten: {23: 2049}).overOn(_wednesday), 0, reason: 'not worth mentioning');
      expect(_plan(goal: null, eaten: {23: 9000}).overOn(_wednesday), 0);
    });

    test('is balanced by other days of the same week', () {
      // Sunday the 20th belongs to the week before
      expect(_plan(eaten: {20: 5000, 21: 2600, 22: 1800}).overInWeekOf(_wednesday), 400);
      expect(_plan(eaten: {21: 2300, 22: 1500}).overInWeekOf(_wednesday), 0);
      expect(_plan(eaten: {21: 2300, 23: 2300}).overInWeekOf(_wednesday), 600);
    });

    test('is not balanced by today until it is over', () {
      final plan = _plan(eaten: {21: 2300, 23: 400});
      expect(plan.overInWeekOf(_wednesday), 300);
      expect(plan.at(DateTime(2026, 12, 24)).overInWeekOf(_wednesday), 0);
    });

    test('does not matter for minors and underweight people', () {
      final minor = _plan(eaten: {23: 3000}, profile: BodyProfile(birthDate: DateTime(2011, 1, 1)));
      final underweight = _plan(eaten: {23: 3000}, profile: adult, weightKg: 50);
      for (final plan in [minor, underweight]) {
        expect([plan.overOn(_wednesday), plan.overInWeekOf(_wednesday)], [0, 0]);
        expect(plan.toBurn, isEmpty);
      }
    });

    test('does not include what was burned in earlier weeks', () {
      // Monday was the 21st
      final burned = {20: 900, 21: 100, 22: 200, 23: 50, 24: 700};
      expect(_plan(burned: burned).burnedThisWeek, 350);
      expect(_plan(burned: burned, now: DateTime(2026, 12, 21, 8)).burnedThisWeek, 100);
      expect(_plan(burned: burned, now: DateTime(2026, 12, 20, 23)).burnedThisWeek, 900);
    });

    test('matters less when something was burned', () {
      expect(_plan(eaten: {23: 2600}, burned: {23: 250}).overOn(_wednesday), 350);
      expect(_plan(eaten: {23: 2600}, burned: {23: 600}).overOn(_wednesday), 0);
      expect(_plan(eaten: {21: 2600}, burned: {21: 100, 22: 200, 23: 50}).overInWeekOf(_wednesday), 250);
    });
  });

  group('what is worth burning', () {
    test('is listed for each period, but not twice', () {
      expect(_toBurn(_plan(eaten: {22: 2400, 23: 2350})),
          [(BurnPeriod.today, 350), (BurnPeriod.yesterday, 400), (BurnPeriod.thisWeek, 750)]);
      expect(_toBurn(_plan(eaten: {23: 2350})), [(BurnPeriod.today, 350)]);
      expect(_toBurn(_plan(eaten: {22: 1900, 23: 1000})), isEmpty);
    });

    test('is about the whole last week on Mondays', () {
      final monday = DateTime(2026, 12, 28, 9);
      expect(_toBurn(_plan(now: monday, eaten: {26: 2500, 27: 2300})), [(BurnPeriod.yesterday, 300), (BurnPeriod.lastWeek, 800)]);
      expect(_toBurn(_plan(now: monday, eaten: {26: 1000, 27: 2300})), [(BurnPeriod.yesterday, 300)]);
    });

    test('gets less by being active today, once that made up for today', () {
      expect(_toBurn(_plan(eaten: {22: 2400, 23: 1000}, burned: {23: 250})), [(BurnPeriod.yesterday, 150)]);
      expect(_toBurn(_plan(eaten: {22: 2400, 23: 2350}, burned: {23: 500})), [(BurnPeriod.yesterday, 250)]);
      expect(_toBurn(_plan(eaten: {22: 2400, 23: 2350}, burned: {23: 750})), isEmpty);
      final monday = DateTime(2026, 12, 28, 9);
      expect(_toBurn(_plan(now: monday, eaten: {26: 2500, 27: 2300}, burned: {28: 400})), [(BurnPeriod.lastWeek, 400)]);
    });
  });
}
