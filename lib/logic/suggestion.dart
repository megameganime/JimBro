import 'dart:math';

import 'package:jim_bro/logic/exercise_history.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/rep_target.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

/// Suggests the next working set of an exercise from the sets of earlier workouts, newest first,
/// with weights in [unit].
///
/// When every working set reached the highest reps of the [target], it's time for one weight step
/// more, starting again at the lowest reps. Otherwise, the same weight with one more rep. After
/// missing the lowest reps twice in a row, about 10% less weight. When the weight is help, it's the
/// other way round. Null without a target or sets with reps.
SetEntry? suggestSet(
  RepTarget? target,
  Iterable<List<SetEntry>> earlier, {
  required WeightUnit unit,
  double? step,
  ExerciseKind kind = ExerciseKind.weight,
}) {
  final isHelp = kind == ExerciseKind.assisted;
  final done = earlier.map((sets) => _workingSets(sets, isHelp)).where((sets) => sets.isNotEmpty).take(2).toList();
  if (target == null || done.isEmpty) return null;
  final weight = done.first.first.weightKg, reps = _fewestReps(done.first);
  SetEntry suggest(double weight, int reps) => SetEntry(weightKg: weight, reps: reps);

  if (reps >= target.maxReps) {
    if (weight <= 0) return suggest(0, reps + 1);
    return suggest(isHelp ? unit.previousStep(weight, step) : unit.nextStep(weight, step), target.minReps);
  }
  if (done.length == 2 && done.every((sets) => _fewestReps(sets) < target.minReps)) {
    if (isHelp) return suggest(unit.nextStep(weight, step), target.minReps);
    final size = step ?? unit.step, lighter = (weight * 0.9 / size + 0.001).floor() * size;
    if (lighter > 0) return suggest(lighter, target.minReps);
  }
  return suggest(weight, reps + 1);
}

/// The sets to go on from. Those of easy weeks only count when there are no others.
Iterable<List<SetEntry>> setsToImprove(Iterable<ExerciseSession> sessions) {
  final usual = sessions.where((session) => !session.isEasy);
  return (usual.isEmpty ? sessions : usual).map((session) => session.sets);
}

/// The sets with the heaviest weight. Lighter ones were done when already tired, or are warm-ups from
/// before sets had a kind.
List<SetEntry> _workingSets(List<SetEntry> sets, bool isHelp) {
  final counted = sets.where((set) => set.reps > 0 && !set.isWarmUp && set.kind != SetKind.drop).toList();
  if (counted.isEmpty) return const [];
  final hardest = counted.map((set) => set.weightKg).reduce(isHelp ? min : max);
  return counted.where((set) => (set.weightKg - hardest).abs() < 0.01).toList();
}

int _fewestReps(List<SetEntry> sets) => sets.map((set) => set.reps).reduce(min);
