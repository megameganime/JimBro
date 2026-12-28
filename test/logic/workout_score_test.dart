import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/logic/workout_score.dart';
import 'package:jim_bro/models/exercise_info.dart';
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

  test('the moved part of the body counts like any other weight', () {
    final library = ExerciseLibrary(const [
      ExerciseInfo(id: 'own', name: 'Assisted dip', muscle: 'Triceps', kind: ExerciseKind.assisted, isCustom: true),
    ]);
    double of(String name, SetEntry set, double? body, [WeightUnit unit = WeightUnit.kg]) =>
        scoreSet(set, unit, exercise: library.find(name), bodyWeightKg: body);
    expect(of('Pull-Up', aSet(10, 8), 80), score(90, 8));
    expect(of('Pull-Up', aSet(0, 8), 55), lessThan(of('Pull-Up', aSet(0, 8), 100)));
    expect(of('Pull-Up', aSet(0, 8), null), score(0, 8), reason: 'without a weight it stays at 20 kg');
    expect(of('Hanging Leg Raise', aSet(0, 8), 80), closeTo(score(28, 8), 1e-6), reason: 'only the legs');
    expect(of('Assisted dip', aSet(30, 8), 80), score(50, 8));
    expect(of('Assisted dip', aSet(90, 8), 80), score(0, 8));
    expect(of('Pull-Up', aSet(WeightUnit.lb.fromKg(10), 8), 80, WeightUnit.lb), closeTo(score(90, 8), 1e-6));
    expect(of('Barbell Bench Press', aSet(60, 8), 80), score(60, 8));
    expect(of('Long-Lever Plank', aSet(0, 0, 60), 80), greaterThan(of('Long-Lever Plank', aSet(0, 0, 45), 80)));
    expect(of('Long-Lever Plank', aSet(0, 1, 60), 80), of('Long-Lever Plank', aSet(0, 0, 60), 80), reason: 'only the time');
  });

  test('both sides of a comparison are scored the same way', () {
    Exercise pullUps(double? body) => Exercise(id: 'p', name: 'Pull-Up', sets: [aSet(0, 8)], bodyWeightKg: body);
    ScoreRule rule(List<Exercise> compared) => ScoreRule(WeightUnit.kg, ExerciseLibrary(), compared);
    expect(rule([pullUps(80), pullUps(70)]).useBodyWeight, isTrue);
    final unknown = rule([pullUps(80), pullUps(null)]);
    expect(unknown.scoreOf(pullUps(80)), unknown.scoreOf(pullUps(null)));
  });

  test('cardio in a workout has its own score', () {
    final library = ExerciseLibrary(const [ExerciseInfo(id: 'own', name: 'Treadmill', muscle: 'cardio', isCustom: true)]);
    final bench = anExercise('Bench', [aSet(80, 8)]);
    final cardio = [for (final name in ['Light Cardio', 'Treadmill']) anExercise(name, [aSet(0, 0, 600)])];
    final rule = ScoreRule(WeightUnit.kg, library, [bench, ...cardio]);
    expect(cardio.map(rule.isCardio), [true, true]);
    expect(rule.isCardio(bench), isFalse);
    expect(rule.scoreOf(cardio.first), greaterThan(0));
    expect(rule.scoreOfWorkout(WorkoutInstance(id: 'w', date: DateTime.now(), exercises: [bench, ...cardio])), rule.scoreOf(bench));
  });

  test('a workout is worth the sum of its exercises', () {
    final exercises = [
      anExercise('Bench', [aSet(80, 8), aSet(80, 7)]),
      anExercise('Dips', [aSet(0, 12)]),
    ];
    final workout = WorkoutInstance(id: 'w', date: DateTime.now(), exercises: exercises);
    expect(ScoreRule(WeightUnit.kg, ExerciseLibrary(), exercises).scoreOfWorkout(workout), [for (final e in exercises) scoreSets(e.sets, WeightUnit.kg)].reduce((a, b) => a + b));
    expect(scoreSets(exercises.last.sets, WeightUnit.kg), 42); // (0 + 20) x (12 + 30) / 20
  });
}
