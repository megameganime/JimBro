import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/suggestion.dart';
import 'package:jim_bro/logic/training.dart';
import 'package:jim_bro/logic/workout_score.dart';
import 'package:jim_bro/models/rep_target.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

import '../helpers.dart';

const _target = RepTarget(minSets: 4, maxSets: 6, minReps: 6, maxReps: 8, minWarmUps: 1, maxWarmUps: 2);

SetEntry _warmUp(double weight, int reps) => aSet(weight, reps).copyWith(kind: SetKind.warmUp);
SetEntry _working(double weight, int reps) => aSet(weight, reps).copyWith(kind: SetKind.working);

void main() {
  List<SetKind?> kinds(Iterable<SetEntry> sets) => [for (final set in sets) set.kind];
  const w = SetKind.warmUp, x = SetKind.working;

  test('older sets become warm-ups when the target says so and they are lighter', () {
    List<SetKind?> plan(List<double> weights, [RepTarget? target = _target]) =>
        kinds(withKinds([for (final weight in weights) aSet(weight, 8)], target));
    expect(plan([40, 60, 80, 80]), [w, w, x, x]);
    expect(plan([40, 60, 70, 80]), [w, w, x, x], reason: 'at most 2');
    expect(plan([40, 80, 60]), [w, x, x], reason: 'the last one was lighter because of tiredness');
    expect(plan([80, 80]), [x, x]);
    expect(plan([0, 0]), [x, x]);
    expect(plan([40, 80], null), [x, x]);
    expect(plan([]), isEmpty);
  });

  test('sets that have a kind keep it, but not the reps that were left', () {
    final sets = withKinds([_working(40, 8).copyWith(repsLeft: () => 2), aSet(80, 8).copyWith(kind: SetKind.failure)], _target);
    expect(kinds(sets), [x, SetKind.failure]);
    expect(sets.first.repsLeft, isNull);
  });

  test('new sets are warm-ups until there are enough', () {
    expect(nextKind([], _target), w);
    expect(nextKind([w], _target), x);
    expect(nextKind([x], _target), x);
    expect(nextKind([], null), x);
    expect(nextKind([x, SetKind.drop], null), SetKind.drop);
    expect(nextKind([SetKind.failure], null), x);
    final training = ExerciseTraining(Exercise(id: 'b', name: 'Bench', sets: [], target: '$_target'))..addSet();
    expect(kinds(training.sets), [w, x]);
  });

  test('warm-ups do not change the score, unless it is compared with older sets', () {
    final marked = [_warmUp(40, 10), _working(80, 8)], old = [aSet(40, 10), aSet(80, 8)];
    expect(scoreSets(marked, WeightUnit.kg), scoreSets([_working(80, 8)], WeightUnit.kg));
    expect(scoreSets(marked, WeightUnit.kg, countWarmUps: true), scoreSets(old, WeightUnit.kg));
    expect([haveOldSets(marked), haveOldSets(old), haveOldSets([])], [false, true, false]);
  });

  test('suggestions only look at working sets', () {
    SetEntry? suggest(List<SetEntry> last) => suggestSet(_target, [last], unit: WeightUnit.kg);
    // warm-ups with the same weight as the working sets, such as none
    final set = suggest([_warmUp(80, 3), _working(80, 8), _working(80, 8), aSet(80, 4).copyWith(kind: SetKind.drop)])!;
    expect((set.weightKg, set.reps), (82.5, 6));

    final training = ExerciseTraining(anExercise('Bench', []),
        lastTime: anExercise('Bench', [_warmUp(80, 3), _working(80, 8), aSet(60, 10).copyWith(kind: SetKind.drop)]))
      ..fill(set);
    expect([for (final set in training.sets) (set.weightKg, set.reps, set.kind)], [(80, 3, w), (82.5, 6, x), (60, 10, SetKind.drop)]);
  });

  test('a superset takes turns, and only rests after a round', () {
    ExerciseTraining exercise(int logged, {bool superset = false}) => ExerciseTraining(
          anExercise('Bench', List.filled(logged, _working(80, 8))).copyWith(superset: superset),
          lastTime: anExercise('Bench', List.filled(2, _working(80, 8))),
        );
    List<ExerciseTraining> plan(int a, int b, int c) => [exercise(a, superset: true), exercise(b), exercise(c, superset: true)];

    expect(findNextSet(plan(1, 0, 0)), (exercise: 1, set: 0));
    expect(findNextSet(plan(1, 1, 0), after: 1), (exercise: 0, set: 1));
    expect(findNextSet(plan(2, 1, 0)), (exercise: 1, set: 1));
    expect(findNextSet(plan(2, 2, 0), after: 1), (exercise: 2, set: 0));
    expect(findNextSet(plan(1, 1, 2), after: 2), (exercise: 0, set: 1));
    expect(findNextSet(plan(2, 2, 2)), isNull);
    expect(isSameRound(plan(1, 0, 0), 0, 1), isTrue);
    expect(isSameRound(plan(1, 1, 0), 1, 0), isFalse);
    expect(isSameRound(plan(2, 2, 0), 1, 2), isFalse, reason: 'another exercise');
  });
}
