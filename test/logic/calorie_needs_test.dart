import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/logic/calorie_needs.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';

void main() {
  final now = DateTime(2026, 12, 27, 18);
  DateTime day(int ago) => DateTime(now.year, now.month, now.day - ago);

  CalorieNeeds find(int? Function(int ago) eaten, {double weekly = -0.3, int days = 60, int burned = 0, int weightDays = 60}) =>
      CalorieNeeds.find(
        eaten: [for (var ago = days; ago >= 0; ago--) if (eaten(ago) case final kcal?) CalorieEntry(day(ago), kcal)],
        weights: [for (var ago = weightDays; ago >= 0; ago -= 2) (day: day(ago), weightKg: 80 - weekly * ago / 7)],
        burnedOn: (_) => burned,
        now: now,
      );

  test('losing weight means needing more than was eaten', () {
    final needs = find((_) => 2400);
    expect(needs.total, closeTo(2730, 0.5));
    expect(needs.range, (min: 2550, max: 2950));
    expect(needs.loggedDays, 28);
    expect(find((_) => 2400, weekly: 0.2).total, closeTo(2180, 0.5));
  });

  test('activities are part of it, and not added twice', () {
    final needs = find((_) => 2400, burned: 200);
    expect(needs.total, closeTo(2730, 0.5));
    expect(needs.withoutActivities, closeTo(2530, 0.5));
  });

  test('days without an entry and today are left out', () {
    expect(find((ago) => ago == 0 ? 300 : ago.isEven ? 2400 : null).total, closeTo(2730, 0.5));
    expect(find((ago) => ago.isEven ? 2400 : 0).total, closeTo(2730, 0.5));
  });

  test('says what is missing', () {
    final few = find((ago) => ago <= 13 ? 2400 : null);
    expect([few.loggedDays, few.hasTrend, few.total, few.range], [13, true, null, null]);
    final noWeights = find((_) => 2400, weightDays: 10);
    expect([noWeights.loggedDays, noWeights.hasTrend, noWeights.total], [28, false, null]);
    expect(find((ago) => ago >= 1 && ago <= 14 ? 2400 : null, days: 14, weightDays: 14).total, closeTo(2730, 0.5));
  });

  test('one unusual week changes little', () {
    final usual = find((_) => 2400).total!, holiday = find((ago) => ago <= 7 ? 3400 : 2400).total!;
    expect(holiday - usual, closeTo(100, 1), reason: 'the plain average of four weeks would say 250');
  });

  test('only adults who may eat less get it as a recommendation', () {
    CaloriePlan plan({int age = 30, double weight = 80, int eaten = 2400}) => CaloriePlan(
          analysis: BodyAnalysis(
            profile: BodyProfile(birthDate: DateTime(now.year - age, 1, 1), gender: Gender.male, heightCm: 180, dailyLife: DailyLife.sitting),
            weightKg: weight,
            history: [for (var ago = 60; ago >= 0; ago -= 2) (day: day(ago), weightKg: weight + 0.3 * ago / 7)],
            now: now,
          ),
          entries: [for (var ago = 60; ago >= 0; ago--) CalorieEntry(day(ago), eaten)],
          activities: [for (var ago = 60; ago >= 0; ago--) ActivityEntry(day: day(ago), activity: running, minutes: 30, kcal: 230)],
          now: now,
        );
    final adult = plan();
    expect(adult.withNeeds().target, 2500);
    expect(adult.withNeeds().budget, 2730);
    expect(adult.withNeeds().target, isNot(adult.target));
    expect(plan(age: 16).withNeeds().target, plan(age: 16).target);
    expect(plan(weight: 55).withNeeds().target, plan(weight: 55).target);
    // someone who forgets to log most of what they eat
    expect(plan(eaten: 700).withNeeds().analysis.restDayCalories, adult.analysis.restingCalories);
  });
}
