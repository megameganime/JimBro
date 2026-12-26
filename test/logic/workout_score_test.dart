import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/workout_score.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

import '../helpers.dart';

void main() {
  double score(double weight, int reps, [int? seconds]) => scoreSet(aSet(weight, reps, seconds), WeightUnit.kg);

  test('more weight, reps or time each raise the score', () {
    expect(score(82.5, 8), greaterThan(score(80, 8)));
    expect(score(80, 9), greaterThan(score(80, 8)));
    expect(score(80, 8, 40), greaterThan(score(80, 8, 30)));
    expect(score(0, 11), greaterThan(score(0, 10)), reason: 'without weight');
    expect(score(0, 0, 60), greaterThan(score(0, 0, 45)), reason: 'only timed');
  });

  test('a set without reps or time is worth nothing', () {
    expect(score(100, 0), 0);
    expect(score(100, 0, 0), 0);
    expect(scoreSets([], WeightUnit.kg), 0);
  });

  test('a light warm-up set counts less than a working set', () {
    expect(score(40, 10), lessThan(score(100, 5) / 1.7));
  });

  test('writing down the time does not outweigh the lifting', () {
    expect(score(80, 8, 45) / score(80, 8), inInclusiveRange(1, 1.05));
  });

  test('the score does not depend on the unit', () {
    final pounds = scoreSet(aSet(WeightUnit.lb.fromKg(80), 8), WeightUnit.lb);
    expect(pounds, closeTo(score(80, 8), 1e-6));
  });

  test('a workout is worth the sum of its exercises', () {
    final exercises = [
      anExercise('Bench', [aSet(80, 8), aSet(80, 7)]),
      anExercise('Dips', [aSet(0, 12)]),
    ];
    final workout = WorkoutInstance(id: 'w', date: DateTime.now(), exercises: exercises);
    expect(scoreWorkout(workout, WeightUnit.kg), [for (final e in exercises) scoreSets(e.sets, WeightUnit.kg)].reduce((a, b) => a + b));
    expect(scoreSets(exercises.last.sets, WeightUnit.kg), 42); // (0 + 20) x (12 + 30) / 20
  });
}
