import 'dart:math';

import 'package:jim_bro/models/workout_models.dart';

/// The sets of one exercise while training: those that were done, and those still to do.
class ExerciseTraining {
  final Exercise exercise;

  /// Done so far, in this order.
  final List<SetEntry> logged;

  /// Still to do, filled in with what was done last time.
  final List<SetEntry> planned;

  ExerciseTraining(this.exercise, {List<SetEntry> lastTime = const []})
      : logged = [...exercise.sets],
        planned = [...lastTime.skip(exercise.sets.length)] {
    if (logged.isEmpty && planned.isEmpty) addSet();
  }

  /// Both kinds, in the order they are shown.
  List<SetEntry> get sets => [...logged, ...planned];

  bool get isDone => planned.isEmpty;

  bool isLogged(int index) => index < logged.length;

  /// Whether there is anything to log in the set at [index].
  bool isComplete(int index) => sets[index].reps > 0 || (sets[index].durationSeconds ?? 0) > 0;

  void change(int index, SetEntry set) =>
      isLogged(index) ? logged[index] = set : planned[index - logged.length] = set;

  /// Marks a planned set as done. Returns its new index, behind the ones done before it.
  int log(int index) {
    logged.add(planned.removeAt(index - logged.length));
    return logged.length - 1;
  }

  /// Marks a set as not done after all, but keeps its numbers.
  void takeBack(int index) => planned.insert(0, logged.removeAt(index));

  /// Adds a set to do, like the one before it.
  void addSet() => planned.add(sets.lastOrNull ?? SetEntry(weightKg: 0, reps: 0));

  /// Puts [suggestion] into the heaviest sets that are still to do. Lighter ones are warm-ups.
  void fill(SetEntry suggestion) {
    final heaviest = planned.fold(0.0, (weight, set) => max(weight, set.weightKg));
    for (final (i, set) in planned.indexed) {
      if (set.weightKg > heaviest - 0.01) planned[i] = suggestion;
    }
  }

  /// Whether [fill] would change anything.
  bool canFill(SetEntry suggestion) {
    if (planned.isEmpty) return false;
    final heaviest = planned.fold(0.0, (weight, set) => max(weight, set.weightKg));
    return planned.any((set) =>
        set.weightKg > heaviest - 0.01 &&
        ((set.weightKg - suggestion.weightKg).abs() > 0.01 || set.reps != suggestion.reps));
  }

  void remove(int index) => isLogged(index) ? logged.removeAt(index) : planned.removeAt(index - logged.length);

  Exercise toExercise() => Exercise(
        id: exercise.id,
        name: exercise.name,
        createdAt: exercise.createdAt,
        target: exercise.target,
        sets: [...logged],
      );
}

/// Rest after a set until the user changes it for an exercise.
const defaultRest = Duration(minutes: 2);

/// Where a set is in a workout.
typedef SetPosition = ({int exercise, int set});

/// The next set to do: in the exercise [after] if there is one left, then in the ones behind it,
/// then in those that were skipped. Null when everything is done.
SetPosition? findNextSet(List<ExerciseTraining> exercises, {int after = 0}) {
  for (var i = 0; i < exercises.length; i++) {
    final index = (after + i) % exercises.length;
    if (!exercises[index].isDone) return (exercise: index, set: exercises[index].logged.length);
  }
  return null;
}
