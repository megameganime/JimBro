import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/models/workout_models.dart';

import '../helpers.dart';

void main() {
  test('a workout is finished when the user says so or its day is over', () {
    WorkoutInstance on(DateTime day, {bool finished = false}) => WorkoutInstance(id: 'w', date: day, exercises: [], finished: finished);
    final now = DateTime.now();
    expect(on(DateTime(now.year, now.month, now.day)).isFinished, isFalse);
    expect(on(now, finished: true).isFinished, isTrue);
    expect(on(daysAgo(1)).isFinished, isTrue);
    expect(on(daysAgo(-1)).isFinished, isFalse);
  });

  test('a workout goes on after midnight until its last set was a while ago', () {
    final day = DateTime(2026, 3, 9), last = DateTime(2026, 3, 9, 23, 50);
    expect(isWorkoutOver(day, null, DateTime(2026, 3, 9, 23, 59)), isFalse);
    expect(isWorkoutOver(day, last, DateTime(2026, 3, 10, 0, 10)), isFalse);
    expect(isWorkoutOver(day, last, DateTime(2026, 3, 10, 2, 49)), isFalse);
    expect(isWorkoutOver(day, last, DateTime(2026, 3, 10, 2, 50)), isTrue);
    expect(isWorkoutOver(day, last, DateTime(2026, 3, 10, 8)), isTrue);
    expect(isWorkoutOver(day, null, DateTime(2026, 3, 10, 0, 10)), isTrue, reason: 'nobody knows when it was');
    expect(isWorkoutOver(day, DateTime(2026, 3, 12), DateTime(2026, 3, 10, 0, 10)), isTrue, reason: 'the clock was wrong');
  });

  test('workouts survive being saved as JSON', () {
    final workout = WorkoutInstance(id: 'w', templateId: 't', date: daysAgo(3), finished: true, exercises: [
      anExercise('Bench', [aSet(80, 8, 30), aSet(82.5, 6)]),
    ]);
    final copy = WorkoutInstance.fromJson(workout.toJson());
    expect(copy.toJson(), workout.toJson());
  });

  test('JSON from the first versions of the app can be read', () {
    final workout = WorkoutInstance.fromJson({'id': '1750000000000000', 'date': '2026-06-15T10:00:00.000'});
    expect(workout.exercises, isEmpty);
    expect(workout.finished, isFalse);
    expect(workout.createdAt, DateTime.fromMicrosecondsSinceEpoch(1750000000000000));
  });
}
