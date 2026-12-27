import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/training.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

import '../helpers.dart';

void main() {
  List<(double, int)> numbers(List<SetEntry> sets) => [for (final set in sets) (set.weightKg, set.reps)];

  final lastTime = [aSet(60, 10), aSet(80, 8), aSet(80, 7)];

  test('the sets still to do are those from last time', () {
    final fresh = ExerciseTraining(anExercise('Bench', []), lastTime: anExercise('Bench', lastTime));
    expect(numbers(fresh.planned), [(60.0, 10), (80.0, 8), (80.0, 7)]);
    final started = ExerciseTraining(anExercise('Bench', [aSet(62.5, 10)]), lastTime: anExercise('Bench', lastTime));
    expect(numbers(started.sets), [(62.5, 10), (80.0, 8), (80.0, 7)]);
    final done = ExerciseTraining(anExercise('Bench', [for (var i = 0; i < 4; i++) aSet(80, 8)]), lastTime: anExercise('Bench', lastTime));
    expect([done.isDone, done.sets.length], [true, 4]);
  });

  test('a new exercise starts with an empty set, and the next ones are like the one before', () {
    final training = ExerciseTraining(anExercise('Bench', []));
    expect(training.isComplete(0), isFalse);
    training
      ..change(0, aSet(50, 9))
      ..log(0)
      ..addSet();
    expect(numbers(training.logged), [(50.0, 9)]);
    expect(numbers(training.planned), [(50.0, 9)]);
  });

  test('sets are saved in the order they were done and can be taken back', () {
    final training = ExerciseTraining(anExercise('Bench', []), lastTime: anExercise('Bench', lastTime));
    expect(training.log(2), 0);
    expect(training.log(1), 1);
    expect(numbers(training.toExercise().sets), [(80.0, 7), (60.0, 10)]);
    training.takeBack(0);
    expect(numbers(training.toExercise().sets), [(60.0, 10)]);
    expect(numbers(training.planned), [(80.0, 7), (80.0, 8)]);
    training
      ..remove(0)
      ..remove(0);
    expect(numbers(training.sets), [(80.0, 8)]);
  });

  test('a set with only a time counts too', () {
    expect(ExerciseTraining(anExercise('Plank', [aSet(0, 0, 60)])).isComplete(0), isTrue);
  });

  test('the next set is in the same exercise, then in later ones, then in skipped ones', () {
    ExerciseTraining exercise(int logged) => ExerciseTraining(anExercise('Bench', lastTime.take(logged).toList()), lastTime: anExercise('Bench', lastTime));
    expect(findNextSet([exercise(3), exercise(1), exercise(0)]), (exercise: 1, set: 1));
    expect(findNextSet([exercise(3), exercise(1), exercise(0)], after: 2), (exercise: 2, set: 0));
    expect(findNextSet([exercise(1), exercise(3), exercise(3)], after: 1), (exercise: 0, set: 1));
    expect(findNextSet([exercise(3), exercise(3)]), isNull);
    expect(findNextSet([]), isNull);
  });

  test('weights go up and down in steps', () {
    expect([for (final weight in [0.0, 1.0, 2.5, 80.0, 81.3]) WeightUnit.kg.previousStep(weight)], [0, 0, 0, 77.5, 80]);
    expect([for (final weight in [0.0, 45.0, 47.0]) WeightUnit.lb.previousStep(weight)], [0, 40, 45]);
  });
}
