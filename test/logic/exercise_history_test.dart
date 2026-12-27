import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/exercise_history.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

import '../helpers.dart';

ExerciseSession _session(int day, List<SetEntry> sets) =>
    ExerciseSession(workoutId: '$day', day: DateTime(2026, 12, day), sets: sets);

void main() {
  test('the one-rep max is estimated from up to 10 reps', () {
    expect(estimateOneRepMax(aSet(90, 10)), 120);
    expect(estimateOneRepMax(aSet(100, 1)), 100);
    expect([estimateOneRepMax(aSet(60, 11)), estimateOneRepMax(aSet(0, 8)), estimateOneRepMax(aSet(50, 0, 30))], [null, null, null]);
  });

  test('sets are measured by weight, or by reps and time without any', () {
    expect(Measure.forSets([aSet(0, 12), aSet(100, 8)]), [Measure.heaviest, Measure.oneRepMax, Measure.volume]);
    expect(Measure.forSets([aSet(40, 15)]), [Measure.heaviest, Measure.volume]);
    expect(Measure.forSets([aSet(0, 12)]), [Measure.reps]);
    expect(Measure.forSets([aSet(0, 0, 60)]), [Measure.time]);
    expect(Measure.forSets([]), isEmpty);
    expect(Measure.volume.of([aSet(100, 8), aSet(50, 10)]), 1300);
    expect(Measure.volume.format(1300.4, WeightUnit.lb), '1300 lb');
    expect(Measure.time.format(60, WeightUnit.kg), '60s');
  });

  test('a record belongs to the first day it was reached', () {
    final sessions = [
      _session(20, [aSet(100, 8)]),
      _session(13, [aSet(100, 10), aSet(90, 10)]),
      _session(6, [aSet(95, 10)]),
    ];
    expect(findRecord(Measure.heaviest, sessions)?.session.day.day, 13);
    expect(findRecord(Measure.volume, sessions)?.value, 1900);
    expect(findRecord(Measure.time, sessions), isNull);
  });

  test('a new record is better than everything before it', () {
    final history = [aSet(100, 8), aSet(90, 10)];
    expect(findNewRecord(aSet(102.5, 3), history: history), Measure.heaviest);
    expect(findNewRecord(aSet(100, 9), history: history), Measure.oneRepMax);
    expect(findNewRecord(aSet(100, 8), history: history), isNull);
    expect(findNewRecord(aSet(100.001, 8), history: history), isNull, reason: 'only the conversion differs');
    expect(findNewRecord(aSet(102.5, 3), history: history, before: [aSet(105, 1)]), isNull);
    expect(findNewRecord(aSet(200, 8), history: []), isNull, reason: 'the first time');
    expect(findNewRecord(aSet(0, 13), history: [aSet(0, 12)]), Measure.reps);
    expect(findNewRecord(aSet(0, 0, 70), history: [aSet(0, 0, 60)]), Measure.time);
    expect(findNewRecord(aSet(5, 5), history: [aSet(0, 12)]), Measure.heaviest);
  });
}
