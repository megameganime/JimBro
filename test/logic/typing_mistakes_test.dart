import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/typing_mistakes.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/weight_unit.dart';

import '../helpers.dart';

void main() {
  const kg = WeightUnit.kg, lb = WeightUnit.lb;

  test('a body weight that nobody has is refused in both units', () {
    expect(findBodyWeightError(80, kg), isNull);
    expect(findBodyWeightError(800, kg), 'Enter 20–500 kg');
    expect(findBodyWeightError(lb.toKg(1764), lb), 'Enter 45–1102 lb');
    expect(findBodyWeightError(8, kg), isNotNull);
    expect(findBodyWeightError(null, kg), isNotNull);
    expect([findBodyWeightError(20, kg), findBodyWeightError(500, kg)], [null, null]);
  });

  test('a body weight far from the closest day is asked about', () {
    final logged = [(day: daysAgo(100), weight: 90.0), (day: daysAgo(1), weight: 80.0)];
    String? ask(double weight, [int days = 0]) => askAboutBodyWeight(weight, daysAgo(days), logged, kg);
    expect(ask(108), startsWith('108.0 kg is 28.0 kg more than on '));
    expect(ask(18.5 + 50), contains('11.5 kg less'));
    for (final usual in [78.0, 82.5, 85.0]) {
      expect(ask(usual), isNull);
    }
    expect(ask(89, 99), isNull, reason: 'close to the older one');
    expect(ask(80, 99), isNotNull);
  });

  test('months allow for a bigger change, and a mistake of the same day can be corrected', () {
    expect(askAboutBodyWeight(68, daysAgo(0), [(day: daysAgo(60), weight: 80)], kg), isNull);
    expect(askAboutBodyWeight(60, daysAgo(0), [(day: daysAgo(60), weight: 80)], kg), isNotNull);
    expect(askAboutBodyWeight(80, daysAgo(0), [(day: daysAgo(0), weight: 180)], kg), isNull);
    expect(askAboutBodyWeight(80, daysAgo(0), [], kg), isNull);
  });

  test('a set nobody does is refused', () {
    expect(canBeRight(aSet(1000, 1000, 21600), kg), isTrue);
    expect(findSetWeightError(1001, kg), 'At most 1000');
    expect(findSetWeightError(2000, lb), isNull);
    expect(findSetWeightError(2205, lb), 'At most 2204');
    expect(findRepsError(1001), 'At most 1000');
    expect(findSecondsError(21601), 'At most 21600');
  });

  group('a set', () {
    final earlier = [aSet(40, 12), aSet(100, 8), aSet(100, 7)];
    String? ask(double weight, int reps, {ExerciseKind kind = ExerciseKind.weight, WeightUnit unit = kg}) =>
        askAboutSet(aSet(weight, reps), earlier, unit: unit, kind: kind);

    test('that is a normal step or easier is never asked about', () {
      for (final (weight, reps) in [(102.5, 8), (120.0, 5), (140.0, 1), (20.0, 12), (10.0, 8), (100.0, 25), (40.0, 30)]) {
        expect(ask(weight, reps), isNull, reason: '$weight x $reps');
      }
    });

    test('with a digit too many is', () {
      expect(ask(1000, 8), '1000.0 kg is 900.0 kg more than ever before.');
      expect(ask(100, 80), '80 reps are 68 more than ever before.');
      expect(ask(100, 8, unit: lb), isNull);
      expect(askAboutSet(aSet(0, 0, 600), [aSet(0, 0, 60)], unit: kg, kind: ExerciseKind.time), '600 seconds are 540 more than ever before.');
      expect(askAboutSet(aSet(0, 0, 90), [aSet(0, 0, 25)], unit: kg, kind: ExerciseKind.time), isNull);
    });

    test('with little weight may grow fast', () {
      expect(askAboutSet(aSet(40, 8), [aSet(20, 8)], unit: kg, kind: ExerciseKind.weight), isNull);
      expect(askAboutSet(aSet(12, 8), [aSet(5, 8)], unit: kg, kind: ExerciseKind.weight), isNull);
    });

    test('with help is better with less of it', () {
      final earlier = [aSet(50, 8), aSet(45, 8)];
      String? ask(double help) => askAboutSet(aSet(help, 8), earlier, unit: kg, kind: ExerciseKind.assisted);
      expect(ask(5), '5.0 kg of help is 40.0 kg less than ever before.');
      expect([ask(40), ask(500)], [null, null]);
    });

    test('without anything to compare it with is never asked about', () {
      expect(askAboutSet(aSet(300, 8), [], unit: kg, kind: ExerciseKind.weight), isNull);
      expect(askAboutSet(aSet(60, 8), [aSet(0, 10)], unit: kg, kind: ExerciseKind.weight), isNull, reason: 'its weight was never entered');
    });
  });
}
