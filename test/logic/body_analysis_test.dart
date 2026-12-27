import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';

void main() {
  final now = DateTime(2026, 12, 26);
  final adult = DateTime(1996, 5, 1); // 30 years old

  BodyAnalysis analyse(
    BodyProfile profile, {
    double? weight,
    double? goal,
    Map<int, double> daysAgo = const {},
    List<TrainingEntry> training = const [],
    int? steps,
  }) =>
      BodyAnalysis(
        profile: profile,
        weightKg: weight,
        goalKg: goal,
        history: [
          for (final MapEntry(key: days, value: kg) in daysAgo.entries) (day: DateTime(now.year, now.month, now.day - days), weightKg: kg),
        ],
        trainingWeek: training,
        measuredSteps: steps,
        now: now,
      );

  test('age changes on the birthday', () {
    int? age(DateTime birth) => BodyProfile(birthDate: birth).ageOn(now);
    expect(age(DateTime(2000, 12, 26)), 26);
    expect(age(DateTime(2000, 12, 27)), 25);
    expect(const BodyProfile().ageOn(now), isNull);
  });

  test('nothing is estimated from nothing', () {
    final empty = analyse(const BodyProfile());
    expect(
      [empty.bmi, empty.bmiCategory, empty.healthyWeight, empty.bodyFat, empty.leanMassKg, empty.maintenanceCalories, empty.weeklyTrendKg, empty.weeksToGoal, empty.monthlyMuscleKg],
      everyElement(isNull),
    );
  });

  test('BMI and healthy weight', () {
    final result = analyse(const BodyProfile(heightCm: 180), weight: 81);
    expect(result.bmi, closeTo(25, 0.01));
    expect(result.healthyWeight!.min, closeTo(59.9, 0.1));
    expect(result.healthyWeight!.max, closeTo(81, 0.1));
    String? category(double weight) => analyse(const BodyProfile(heightCm: 180), weight: weight).bmiCategory;
    expect([category(55), category(75), category(90), category(110)], ['Underweight', 'Healthy', 'Overweight', 'Obese']);
  });

  test('body fat follows the Navy formula and prefers a measured value', () {
    // expected values calculated with the original version of the formula, in inches
    const man = BodyProfile(gender: Gender.male, heightCm: 180, neckCm: 38, waistCm: 85);
    expect(analyse(man).bodyFat, closeTo(16.2, 0.3));
    const woman = BodyProfile(gender: Gender.female, heightCm: 165, neckCm: 32, waistCm: 70, hipsCm: 96);
    expect(analyse(woman).bodyFat, closeTo(25.6, 0.3));
    const measured = BodyProfile(gender: Gender.male, heightCm: 180, neckCm: 38, waistCm: 85, bodyFatPercent: 12);
    expect(analyse(measured, weight: 80).leanMassKg, closeTo(70.4, 0.01));
  });

  test('impossible measurements give no body fat instead of nonsense', () {
    expect(analyse(const BodyProfile(gender: Gender.male, heightCm: 180, neckCm: 90, waistCm: 80)).bodyFat, isNull);
    expect(analyse(const BodyProfile(gender: Gender.male, heightCm: 180, neckCm: 38, waistCm: 39)).bodyFat, isNull);
    expect(analyse(const BodyProfile(gender: Gender.other, heightCm: 180, neckCm: 38, waistCm: 85)).bodyFat, isNull);
  });

  test('calories use Mifflin-St Jeor, or Katch-McArdle with body fat', () {
    final mifflin = analyse(BodyProfile(birthDate: adult, gender: Gender.male, heightCm: 180, dailyLife: DailyLife.someWalking), weight: 80);
    expect(mifflin.restingCalories, 10 * 80 + 6.25 * 180 - 5 * 30 + 5);
    expect(mifflin.maintenanceCalories, closeTo(1780 * 1.65, 0.01));
    final katch = analyse(const BodyProfile(bodyFatPercent: 15, dailyLife: DailyLife.sitting), weight: 80);
    expect(katch.restingCalories, closeTo(370 + 21.6 * 68, 0.01));
  });

  group('measured steps', () {
    BodyProfile person(DailyLife? life, {DateTime? birth}) =>
        BodyProfile(birthDate: birth ?? adult, gender: Gender.male, heightCm: 180, dailyLife: life);

    test('replace the daily life the user chose', () {
      for (final life in [null, DailyLife.sitting, DailyLife.physicalWork]) {
        for (final (steps, factor, usual) in [
          (1000, 1.45, 5000),
          (5000, 1.45, 5000),
          (6250, 1.55, 6250),
          (7500, 1.65, 7500),
          (9000, 1.77, 9000),
          (10000, 1.85, 10000),
          (20000, 1.85, 10000),
        ]) {
          final result = analyse(person(life), weight: 80, steps: steps);
          expect(result.restDayCalories, closeTo(1780 * factor, 0.01), reason: '$steps steps, $life');
          expect(result.burnRate.usualSteps, usual, reason: '$steps steps, $life');
        }
      }
    });

    test('work for ages 5 to 17 too', () {
      final birth = DateTime(2012, 6, 1);
      double? need({DailyLife? life, int? steps}) => analyse(person(life, birth: birth), weight: 60, steps: steps).restDayCalories;
      expect(need(life: DailyLife.physicalWork, steps: 5000), need(life: DailyLife.sitting));
      expect(need(steps: 6250), closeTo((need(life: DailyLife.sitting)! + need(life: DailyLife.someWalking)!) / 2, 0.01));
      expect(need(steps: 12000), closeTo(need(life: DailyLife.standing)!, 0.01));
    });

    test('are not enough without the other details', () {
      expect(analyse(const BodyProfile(), weight: 80, steps: 6000).restDayCalories, isNull);
    });
  });

  test('losing weight means eating less, gaining means eating more, but never less than at rest', () {
    final result = analyse(BodyProfile(birthDate: adult, gender: Gender.male, heightCm: 180, dailyLife: DailyLife.someWalking), weight: 80);
    expect(result.lossCalories!.max, lessThan(result.maintenanceCalories!));
    expect(result.gainCalories!.min, greaterThan(result.maintenanceCalories!));
    final sitting = analyse(BodyProfile(birthDate: adult, gender: Gender.female, heightCm: 160, dailyLife: DailyLife.sitting), weight: 70);
    expect(sitting.lossCalories!.min, sitting.restingCalories);
  });

  group('weekly training', () {
    final man = BodyProfile(birthDate: adult, gender: Gender.male, heightCm: 180, dailyLife: DailyLife.sitting);
    final lifting = TrainingEntry(activity: weightLifting, effort: weightLifting.usual!, timesPerWeek: 3, minutes: 60);
    final jogging = TrainingEntry(activity: running, effort: running.usual!, timesPerWeek: 2, minutes: 30);

    test('is averaged over the week, and an hour of running counts like three of lifting', () {
      final result = analyse(man, weight: 80, training: [lifting, jogging]);
      expect(result.perDay(lifting), closeTo(3 * 200 / 7, 0.01));
      expect(result.perDay(jogging), closeTo(2 * 300 / 7, 0.01));
      expect(result.restDayCalories, closeTo(1780 * 1.45, 0.01));
      expect(result.maintenanceCalories, closeTo(1780 * 1.45 + 1200 / 7, 0.01));
    });

    test('comes on top of losing and gaining weight, but not of the recommended goal', () {
      for (final goal in [70.0, 80.0, 90.0]) {
        final without = analyse(man, weight: 80, goal: goal);
        final result = analyse(man, weight: 80, goal: goal, training: [lifting, jogging]);
        expect(result.lossCalories!.min, closeTo(without.lossCalories!.min + 1200 / 7, 0.01));
        expect(result.gainCalories!.max, closeTo(without.gainCalories!.max + 1200 / 7, 0.01));
        expect(result.recommendedCalories, without.recommendedCalories);
      }
    });

    test('needs a weight', () => expect(analyse(man, training: [lifting]).perDay(lifting), isNull));
  });

  test('losing weight is not suggested to someone who is underweight', () {
    final result = analyse(const BodyProfile(heightCm: 180), weight: 58, goal: 55);
    expect(result.weeklyLossKg, isNull);
    expect(result.weeksToGoal, isNull);
    expect(analyse(const BodyProfile(heightCm: 180), weight: 70, goal: 50).weeksToGoal, isNull, reason: 'unhealthy goal');
  });

  group('under 18', () {
    BodyAnalysis boy(DateTime birth, {double weight = 65, Gender? gender = Gender.male, double? bodyFat}) => analyse(
          BodyProfile(
            birthDate: birth,
            gender: gender,
            heightCm: 175,
            neckCm: 36,
            waistCm: 77,
            bodyFatPercent: bodyFat,
            dailyLife: DailyLife.someWalking,
            training: TrainingLevel.beginner,
          ),
          weight: weight,
          goal: 60,
        );
    final sixteen = DateTime(2010, 12, 1);

    test('BMI is compared with the same age', () {
      final result = boy(sixteen);
      expect(result.bmi, closeTo(21.22, 0.01));
      expect(result.bmiCategory, 'Healthy');
      expect(result.bmiPercentile, closeTo(57, 2));
      // a BMI below 18.5 is healthy at 13, and one below 25 can be overweight
      expect(boy(DateTime(2013, 12, 1), weight: 53).bmiCategory, 'Healthy');
      expect(boy(DateTime(2013, 12, 1), weight: 72).bmiCategory, 'Overweight');
      expect(boy(DateTime(2013, 12, 1)).healthyWeight!.max, lessThan(result.healthyWeight!.max));
    });

    test('without boy or girl there is a BMI but nothing to compare it with', () {
      for (final gender in [null, Gender.other]) {
        final result = boy(sixteen, gender: gender);
        expect(result.bmi, isNotNull);
        expect([result.bmiCategory, result.bmiPercentile, result.healthyWeight], everyElement(isNull));
      }
      expect(boy(sixteen, gender: null).maintenanceCalories, isNull);
      expect(boy(sixteen, gender: Gender.other).maintenanceCalories, isNotNull);
    });

    test('calories are enough to grow, and there is no advice to lose weight', () {
      final result = boy(sixteen, weight: 90);
      expect(result.maintenanceCalories, closeTo(2924.70 + 25 * 20.28, 1));
      expect(
        [result.lossCalories, result.weeklyLossKg, result.gainCalories, result.weeklyGainKg, result.weeksToGoal, result.monthlyMuscleKg],
        everyElement(isNull),
      );
    });

    test('body fat is only shown when it was measured', () {
      expect(boy(sixteen).bodyFat, isNull);
      expect(boy(sixteen, bodyFat: 15).leanMassKg, closeTo(55.25, 1e-9));
      expect(boy(sixteen, bodyFat: 15).maintenanceCalories, boy(sixteen).maintenanceCalories);
      expect(boy(sixteen).waistToHeight, closeTo(0.44, 1e-9));
    });

    test('changes to the estimates for adults on the 18th birthday', () {
      final dayBefore = boy(DateTime(2008, 12, 27)), birthday = boy(DateTime(2008, 12, 26));
      expect([dayBefore.isMinor, birthday.isMinor], [true, false]);
      expect([dayBefore.bmiPercentile, birthday.bmiPercentile], [isNotNull, isNull]);
      expect([dayBefore.weeklyLossKg, birthday.weeklyLossKg], [isNull, isNotNull]);
      expect(birthday.healthyWeight!.min, closeTo(18.5 * 1.75 * 1.75, 1e-9));
    });

    test('there are no estimates below 5 years', () {
      final result = boy(DateTime(2022, 1, 1));
      expect([result.bmi, result.healthyWeight, result.waistToHeight, result.maintenanceCalories], everyElement(isNull));
    });
  });

  test('the trend follows the last four weeks', () {
    final losing = analyse(const BodyProfile(), weight: 78, goal: 76, daysAgo: {60: 95, 21: 81, 14: 80, 7: 79, 0: 78});
    expect(losing.weeklyTrendKg, closeTo(-1, 1e-9));
    expect(losing.weeksToGoalAtTrend, closeTo(2, 1e-9));
    expect(losing.weeksToGoal!.min, closeTo(2 / 0.78, 1e-9));
    final gaining = analyse(const BodyProfile(), weight: 80, goal: 76, daysAgo: {14: 78, 7: 79, 0: 80});
    expect(gaining.weeksToGoalAtTrend, isNull, reason: 'moving away from the goal');
  });

  test('a trend needs three weights over a week', () {
    expect(analyse(const BodyProfile(), daysAgo: {7: 80, 0: 79}).weeklyTrendKg, isNull);
    expect(analyse(const BodyProfile(), daysAgo: {2: 80, 1: 79, 0: 78}).weeklyTrendKg, isNull);
  });

  test('muscle gain slows down with experience', () {
    double most(TrainingLevel level) => analyse(BodyProfile(gender: Gender.male, training: level), weight: 80).monthlyMuscleKg!.max;
    expect(most(TrainingLevel.beginner), closeTo(1.2, 1e-9));
    expect(most(TrainingLevel.beginner), greaterThan(most(TrainingLevel.intermediate)));
    expect(most(TrainingLevel.intermediate), greaterThan(most(TrainingLevel.advanced)));
  });
}
