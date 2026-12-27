import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/preset_templates.dart';
import 'package:jim_bro/logic/suggestion.dart';
import 'package:jim_bro/logic/training.dart';
import 'package:jim_bro/models/rep_target.dart';
import 'package:jim_bro/models/weight_unit.dart';

import '../helpers.dart';

final _target = RepTarget.tryParse('4–5 sets of 6–8 reps, including 1–2 warm-up sets');

/// The weight and reps suggested after [earlier] workouts, newest first.
List<num>? _next(List<List<(double, int)>> earlier, {RepTarget? target, WeightUnit unit = WeightUnit.kg, double? step}) {
  final set = suggestSet(target ?? _target, [
    for (final sets in earlier) [for (final (weight, reps) in sets) aSet(weight, reps)],
  ], unit: unit, step: step);
  return set == null ? null : [set.weightKg, set.reps];
}

void main() {
  group('a target', () {
    test('keeps the text of every built-in template', () {
      for (final exercise in presetTemplates.expand((template) => template.exercises)) {
        expect('${RepTarget.tryParse(exercise.target)}', exercise.target);
      }
    });

    test('is read with and without ranges and warm-up sets', () {
      final target = RepTarget.tryParse('5–6 sets of 6–8 reps, including 2 warm-up sets')!;
      expect([target.minSets, target.maxSets, target.minReps, target.maxReps, target.minWarmUps, target.maxWarmUps], [5, 6, 6, 8, 2, 2]);
      expect('${RepTarget.tryParse('1 set of 5 reps')}', '1 set of 5 reps');
      expect(RepTarget.tryParse('1 set of 5 reps')!.maxWarmUps, 0);
      expect([RepTarget.tryParse('as many as possible'), RepTarget.tryParse(null)], [null, null]);
    });
  });

  group('the next set', () {
    test('has more weight once all working sets reached the highest reps', () {
      expect(_next([[(60, 10), (100, 8), (100, 9)]]), [102.5, 6]);
      expect(_next([[(100, 8), (100, 7)]]), [100, 8], reason: 'the second one did not');
      expect(_next([[(185, 8)]], unit: WeightUnit.lb), [190, 6]);
      expect(_next([[(12, 8)]], step: 1), [13, 6]);
    });

    test('has one more rep otherwise', () {
      expect(_next([[(100, 6), (100, 7), (80, 12)]]), [100, 7]);
      expect(_next([[(100, 4)]]), [100, 5], reason: 'missed for the first time');
      expect(_next([[(100, 4)], [(97.5, 8)]]), [100, 5]);
    });

    test('has 10% less weight after missing the lowest reps twice in a row', () {
      expect(_next([[(100, 5)], [(100, 4), (100, 6)]]), [90, 6]);
      expect(_next([[(102.5, 5)], [(102.5, 5)]]), [90, 6], reason: 'rounded down to a step');
      expect(_next([[(2.5, 5)], [(2.5, 5)]]), [2.5, 6], reason: 'there is nothing lighter');
      expect(_next([[(100, 5)], [], [(100, 4)]]), [90, 6]);
    });

    test('has more reps without weights', () {
      expect(_next([[(0, 8)]]), [0, 9]);
      expect(_next([[(0, 3)], [(0, 3)]]), [0, 4]);
    });

    test('needs a target and earlier sets with reps', () {
      expect(_next([]), isNull);
      expect(suggestSet(_target, [[aSet(0, 0, 60)]], unit: WeightUnit.kg), isNull);
      expect(suggestSet(null, [[aSet(100, 8)]], unit: WeightUnit.kg), isNull);
    });
  });

  test('only the heaviest sets that are still to do are filled in', () {
    final training = ExerciseTraining(anExercise('Bench', [aSet(100, 8)]),
        lastTime: anExercise('Bench', [aSet(100, 8), aSet(60, 10), aSet(100, 8), aSet(100, 7)]));
    final suggestion = aSet(102.5, 6);
    expect(training.canFill(suggestion), isTrue);
    training.fill(suggestion);
    expect([for (final set in training.sets) (set.weightKg, set.reps)], [(100, 8), (60, 10), (102.5, 6), (102.5, 6)]);
    expect(training.canFill(suggestion), isFalse);
    training.planned.clear();
    expect(training.canFill(suggestion), isFalse);
  });
}
