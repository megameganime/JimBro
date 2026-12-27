import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/logic/muscle_sets.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/rep_target.dart';
import 'package:jim_bro/models/workout_models.dart';

import '../helpers.dart';

void main() {
  final library = ExerciseLibrary(const [ExerciseInfo(id: 'own', name: 'Farmer walk', muscle: 'Grip', isCustom: true)]);

  test('counts working sets for the main muscle', () {
    final sets = MuscleSets.done([
      anExercise('barbell bench press ', [aSet(40, 10).copyWith(kind: SetKind.warmUp), aSet(80, 8), aSet(80, 0)]),
      anExercise('Barbell Bench Press', [aSet(80, 8)]),
      anExercise('Long-Lever Plank', [aSet(0, 0, 60)]),
      anExercise('Farmer walk', [aSet(30, 1)]),
      anExercise('Arm Circles', [aSet(0, 20)]),
      anExercise('My own', [aSet(30, 8), aSet(30, 8)]),
      anExercise('Not started', []),
    ], library);
    expect([sets.of('Chest'), sets.of('Abs'), sets.of('Grip'), sets.of('Back')], [2, 1, 1, 0]);
    expect(sets.byMuscle['Chest'], {'Barbell Bench Press': 2});
    expect(sets.unknown, {'My own': 2});
    expect(sets.byMuscle, isNot(contains('Warm-up')));
    expect(sets.byMuscle, contains('Hamstrings'), reason: 'gaps are shown');
  });

  test('templates ask for the sets of their targets', () {
    final sets = MuscleSets.planned([
      WorkoutTemplate(
        id: 't',
        name: 'T',
        exerciseNames: ['Barbell Bench Press', 'Pull-Up', 'DB Curl'],
        exerciseTargets: ['4–6 sets of 6–8 reps, including 1–2 warm-up sets', '3 sets of 8 reps', null],
      ),
    ], library);
    expect([sets.of('Chest'), sets.of('Back'), sets.of('Biceps')], [4, 3, 0]);
    expect(const RepTarget(minSets: 1, maxSets: 1, minReps: 5, maxReps: 5, minWarmUps: 1, maxWarmUps: 1).workingSets, 0);
    for (final template in builtInTemplates) {
      expect(MuscleSets.planned([template], library).isEmpty, isFalse, reason: template.name);
    }
  });

  test('weeks start on Monday', () {
    expect(mondayOf(DateTime(2026, 12, 27, 15)), DateTime(2026, 12, 21));
    expect(mondayOf(DateTime(2026, 12, 21)), DateTime(2026, 12, 21));
    expect(mondayOf(DateTime(2027, 1, 1), weeksAgo: 1), DateTime(2026, 12, 21));
    expect(mondayOf(DateTime(2026, 12, 27), weeksAgo: -1), DateTime(2026, 12, 28));
  });
}
