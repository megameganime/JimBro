import 'dart:math';

import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/rep_target.dart';
import 'package:jim_bro/models/workout_models.dart';

/// The sets of one exercise while training: those that were done, and those still to do.
class ExerciseTraining {
  final Exercise exercise;
  final ExerciseKind kind;

  String? note;
  final String? lastNote;

  /// Done so far, in this order.
  final List<SetEntry> logged;

  /// Still to do, filled in with what was done last time.
  final List<SetEntry> planned;

  ExerciseTraining(this.exercise, {Exercise? lastTime, this.kind = ExerciseKind.weight})
      : note = exercise.note,
        logged = [...exercise.sets],
        planned = _plan(exercise, lastTime).skip(exercise.sets.length).toList(),
        lastNote = lastTime?.note {
    if (logged.isEmpty && planned.isEmpty) addSet();
    _addMissing();
  }

  static List<SetEntry> _plan(Exercise exercise, Exercise? lastTime) {
    final target = RepTarget.tryParse(exercise.target);
    final sets = withKinds(lastTime?.sets ?? const [], target);
    // last time may have been for another target, such as before an easier week
    return target == null || lastTime?.target == exercise.target ? sets : fitToTarget(sets, target);
  }

  /// Both kinds, in the order they are shown.
  List<SetEntry> get sets => [...logged, ...planned];

  bool get isDone => planned.isEmpty;

  bool isLogged(int index) => index < logged.length;

  /// Whether there is anything to log in the set at [index].
  bool isComplete(int index) => sets[index].reps > 0 || (sets[index].durationSeconds ?? 0) > 0;

  void change(int index, SetEntry set) =>
      isLogged(index) ? logged[index] = set : planned[index - logged.length] = set;

  /// Marks a planned set as done, and plans another one if it was the last but the target asks for
  /// more. Returns its new index, behind the ones done before it.
  int log(int index) {
    logged.add(planned.removeAt(index - logged.length));
    final logIndex = logged.length - 1;
    _addMissing();
    return logIndex;
  }

  void _addMissing() {
    if (planned.isEmpty && needsMoreSets(logged, RepTarget.tryParse(exercise.target))) _addSetLike(_withoutDrops(logged));
  }

  /// Marks a set as not done after all, but keeps its numbers.
  void takeBack(int index) => planned.insert(0, logged.removeAt(index));

  /// Adds a set to do, like the one before it.
  void addSet() => _addSetLike(sets);

  void _addSetLike(List<SetEntry> before) {
    final last = before.lastOrNull ?? SetEntry(weightKg: 0, reps: 0);
    planned.add(last.copyWith(
      kind: nextKind([for (final set in before) set.kind], RepTarget.tryParse(exercise.target)),
      repsLeft: () => null,
    ));
  }

  /// Whether it makes sense to offer warm-up sets.
  bool get needsWarmUp => logged.isEmpty && !planned.any((set) => set.isWarmUp);

  void addWarmUps(List<SetEntry> warmUps) => planned.insertAll(0, warmUps);

  bool _isFilled(SetEntry set) {
    if (set.isWarmUp || set.kind == SetKind.drop) return false;
    final weights = planned.where((set) => !set.isWarmUp).map((set) => set.weightKg);
    return (set.weightKg - weights.reduce(kind == ExerciseKind.assisted ? min : max)).abs() < 0.01;
  }

  /// Puts [suggestion] into the hardest sets that are still to do. Easier ones are warm-ups.
  void fill(SetEntry suggestion) {
    final filled = [for (final set in planned) _isFilled(set)];
    for (final (i, set) in planned.indexed) {
      if (filled[i]) planned[i] = SetEntry(weightKg: suggestion.weightKg, reps: suggestion.reps, kind: set.kind);
    }
  }

  /// Whether [fill] would change anything.
  bool canFill(SetEntry suggestion) => planned.any((set) =>
      _isFilled(set) && ((set.weightKg - suggestion.weightKg).abs() > 0.01 || set.reps != suggestion.reps));

  void remove(int index) => isLogged(index) ? logged.removeAt(index) : planned.removeAt(index - logged.length);

  Exercise toExercise() => exercise.copyWith(sets: [...logged], note: note ?? '');
}

/// The [sets] of last time as they are planned now. Older ones have no kind yet: when the [target]
/// includes warm-up sets, the first ones are, as long as they are lighter than the heaviest.
List<SetEntry> withKinds(List<SetEntry> sets, RepTarget? target) {
  final isOld = sets.every((set) => set.kind == null);
  final heaviest = sets.fold(0.0, (weight, set) => max(weight, set.weightKg));
  final warmUps = isOld ? sets.take(target?.maxWarmUps ?? 0).takeWhile((set) => set.weightKg < heaviest - 0.01).length : 0;
  return [
    for (final (i, set) in sets.indexed)
      set.copyWith(kind: set.kind ?? (i < warmUps ? SetKind.warmUp : SetKind.working), repsLeft: () => null),
  ];
}

/// Drop sets belong to the set before them.
List<SetEntry> _withoutDrops(Iterable<SetEntry> sets) => [
      for (final set in sets)
        if (set.kind != SetKind.drop) set,
    ];

/// Whether the [target] asks for more than these [sets]. With only a few warm-ups, that's when all
/// other sets are done.
bool needsMoreSets(Iterable<SetEntry> sets, RepTarget? target) {
  if (target == null) return false;
  final done = _withoutDrops(sets), others = done.where((set) => !set.isWarmUp).length;
  return done.length < target.minSets ||
      done.length < target.maxSets && others < target.maxSets - target.maxWarmUps;
}

/// Leaves out those of the [sets] that are more than the [target] asks for.
List<SetEntry> fitToTarget(List<SetEntry> sets, RepTarget target) {
  final kept = <SetEntry>[];
  var keepsDrops = false;
  for (final set in sets) {
    if (set.kind != SetKind.drop) {
      keepsDrops = needsMoreSets(kept, target) &&
          (!set.isWarmUp || kept.where((other) => other.isWarmUp).length < target.maxWarmUps);
    }
    if (keepsDrops) kept.add(set);
  }
  return kept;
}

/// What a new set behind the ones [before] it is for: a warm-up until there are as many as the
/// [target] says, and then a working set. Drop sets come in a row.
SetKind nextKind(List<SetKind?> before, RepTarget? target) {
  if (before.lastOrNull == SetKind.drop) return SetKind.drop;
  final warmUps = before.where((kind) => kind == SetKind.warmUp).length;
  return warmUps == before.length && warmUps < (target?.minWarmUps ?? 0) ? SetKind.warmUp : SetKind.working;
}

/// Rest after a set until the user changes it for an exercise.
const defaultRest = Duration(minutes: 2);

/// Where a set is in a workout.
typedef SetPosition = ({int exercise, int set});

/// The exercises that are done in turns with the one at [index], or only that one.
({int first, int last}) findSuperset(List<ExerciseTraining> exercises, int index) {
  var first = index, last = index;
  while (first > 0 && exercises[first - 1].exercise.superset) {
    first--;
  }
  while (last < exercises.length - 1 && exercises[last].exercise.superset) {
    last++;
  }
  return (first: first, last: last);
}

/// The next set to do: in the exercise [after] or its superset if there is one left, then in the ones
/// behind it, then in those that were skipped. Null when everything is done.
SetPosition? findNextSet(List<ExerciseTraining> exercises, {int after = 0}) {
  for (var i = 0; i < exercises.length; i++) {
    final group = findSuperset(exercises, (after + i) % exercises.length);
    // the one that is behind the others
    int? next;
    for (var index = group.first; index <= group.last; index++) {
      if (exercises[index].isDone) continue;
      if (next == null || exercises[index].logged.length < exercises[next].logged.length) next = index;
    }
    if (next != null) return (exercise: next, set: exercises[next].logged.length);
  }
  return null;
}

/// Whether the user goes on with [next] right after a set of the exercise at [index], because both are
/// in the same round of a superset.
bool isSameRound(List<ExerciseTraining> exercises, int index, int next) =>
    next > index && next <= findSuperset(exercises, index).last;
