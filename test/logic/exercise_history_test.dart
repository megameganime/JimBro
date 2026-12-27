import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/exercise_history.dart';
import 'package:jim_bro/models/exercise_info.dart';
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

  test('with the body as the weight, more weight or reps are records but less help too', () {
    Measure? record(SetEntry set, List<SetEntry> history, ExerciseKind kind) => findNewRecord(set, history: history, kind: kind);
    const body = ExerciseKind.bodyWeight, helped = ExerciseKind.assisted;
    expect(record(aSet(0, 13), [aSet(0, 12)], body), Measure.reps);
    expect(record(aSet(5, 6), [aSet(0, 12)], body), Measure.heaviest);
    expect(record(aSet(0, 13), [aSet(0, 12), aSet(5, 14)], body), isNull, reason: 'did more with more weight');
    expect(record(aSet(20, 8), [aSet(30, 8)], helped), Measure.heaviest);
    expect(record(aSet(40, 12), [aSet(30, 8)], helped), Measure.reps);
    expect(record(aSet(40, 8), [aSet(30, 8)], helped), isNull);
    expect(record(aSet(0, 0, 70), [aSet(0, 0, 60)], ExerciseKind.time), Measure.time);
  });

  test('a session can be shown with what was really moved', () {
    const pullUp = ExerciseInfo(id: 'p', name: 'Pull-Up', muscle: 'Back', kind: ExerciseKind.bodyWeight);
    final session = ExerciseSession(workoutId: 'w', day: DateTime(2026), bodyWeight: 80, sets: [aSet(10, 6)]).withLoads(pullUp);
    expect(Measure.forSets(session.sets, kind: pullUp.kind), [Measure.reps, Measure.oneRepMax]);
    expect(Measure.oneRepMax.of(session.sets), 108);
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
