import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/burn_rate.dart';
import 'package:jim_bro/models/body_profile.dart';

void main() {
  final now = DateTime(2026, 12, 26, 12);
  const oneMore = Effort(2, 'burns as much on top as resting does');

  BurnRate rate(double weightKg, {BodyProfile profile = const BodyProfile()}) =>
      BurnRate(profile: profile, weights: [(day: DateTime(2026, 12, 1), weightKg: weightKg)], usualSteps: 7500);

  test('only what comes on top of resting counts', () {
    expect(rate(80).kcal(weightLifting.usual!, 60, now), (3.5 - 1) * 80);
    expect(rate(80).kcal(running.usual!, 60, now), (8.5 - 1) * 80);
    expect(rate(80).kcal(running.usual!, 15, now), 150);
  });

  test('burning something takes longer for lighter people and easier activities', () {
    expect(rate(80).minutesFor(running.usual!, 300, now), 30);
    expect(rate(60).minutesFor(running.usual!, 300, now), 40);
    expect(rate(80).minutesFor(weightLifting.usual!, 300, now), 90);
  });

  test('the weight of that time is used', () {
    final rate = BurnRate(profile: const BodyProfile(), usualSteps: 7500, weights: [
      (day: DateTime(2026, 11, 1), weightKg: 90),
      (day: DateTime(2026, 12, 20), weightKg: 85),
      (day: DateTime(2026, 12, 26), weightKg: 80),
    ]);
    double? on(int month, int day) => rate.kcal(oneMore, 60, DateTime(2026, month, day));
    expect([on(10, 1), on(11, 1), on(12, 19), on(12, 20), on(12, 25), on(12, 26), on(12, 31)], [90, 90, 90, 85, 85, 80, 80]);
  });

  test('without a weight nothing is estimated', () {
    const rate = BurnRate(profile: BodyProfile(), weights: [], usualSteps: 7500);
    expect(rate.kcal(running.usual!, 60, now), isNull);
    expect(rate.minutesFor(running.usual!, 300, now), isNull);
  });

  test('young people burn more per kilogram', () {
    double perHour(int age, Gender? gender, double weightKg) =>
        rate(weightKg, profile: BodyProfile(birthDate: DateTime(2026 - age), gender: gender)).kcal(oneMore, 60, now)!;
    // the Schofield equations: 17.686 x 60 + 658.2 and 13.384 x 60 + 692.6 per day
    expect(perHour(15, Gender.male, 60), closeTo(1719.36 / 24, 0.01));
    expect(perHour(15, Gender.female, 60), closeTo(1495.64 / 24, 0.01));
    expect(perHour(15, null, 60), closeTo((1719.36 + 1495.64) / 48, 0.01));
    expect(perHour(8, Gender.male, 28), closeTo((22.706 * 28 + 504.3) / 24, 0.01));
    expect(perHour(8, Gender.female, 28), closeTo((20.315 * 28 + 485.9) / 24, 0.01));
    expect(perHour(18, Gender.male, 60), 60);
  });

  test('a workout takes three minutes per set, more when the sets are longer', () {
    expect(estimateWorkoutMinutes(sets: 10, seconds: 10 * secondsPerSet), 30);
    expect(estimateWorkoutMinutes(sets: 3, seconds: 3 * 105), 12);
  });

  group('how long a workout took', () {
    test('is measured from set to set, without long breaks', () {
      final start = DateTime(2026, 12, 26, 10);
      int next(int trained, Duration since) => addSetTime(trainedSeconds: trained, lastSetAt: start, now: start.add(since));
      expect(addSetTime(trainedSeconds: null, lastSetAt: null, now: start), 45);
      expect(next(45, const Duration(minutes: 3)), 225);
      expect(next(45, const Duration(hours: 8)), 90, reason: 'the rest of the workout was in the evening');
      expect(next(45, const Duration(hours: -1)), 90, reason: 'the clock was changed');
    });

    test('is estimated when the sets were typed in later', () {
      expect(workoutMinutes(sets: 10, seconds: 450, trainedSeconds: 2400), 40);
      expect(workoutMinutes(sets: 10, seconds: 450, trainedSeconds: 60), 30);
      expect(workoutMinutes(sets: 10, seconds: 450), 30);
    });
  });
}
