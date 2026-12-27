import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/models/rep_target.dart';
import 'package:jim_bro/models/workout_models.dart';

/// How many sets to aim for per muscle group and week.
typedef SetRange = ({int min, int max});

/// Studies saw more growth from about 10 weekly sets on, and little more beyond 20.
const SetRange usualSetRange = (min: 10, max: 20);

/// The Monday of the week [weeksAgo] weeks before [day].
DateTime mondayOf(DateTime day, {int weeksAgo = 0}) => DateTime(day.year, day.month, day.day - (day.weekday - 1) - weeksAgo * 7);

/// Sets per muscle group, each counted for the main muscle of its exercise.
class MuscleSets {
  /// The sets of each exercise by muscle group, also of groups without any, in the order of the library.
  final Map<String, Map<String, int>> byMuscle;

  /// The sets of exercises that aren't in the library, so nobody knows their muscle.
  final Map<String, int> unknown;

  const MuscleSets._(this.byMuscle, this.unknown);

  bool get isEmpty => unknown.isEmpty && byMuscle.values.every((exercises) => exercises.isEmpty);

  int of(String muscle) => byMuscle[muscle]?.values.fold(0, (sum, sets) => sum! + sets) ?? 0;

  /// The sets that were done, without warm-ups.
  factory MuscleSets.done(Iterable<Exercise> exercises, ExerciseLibrary library) => MuscleSets._count([
        for (final exercise in exercises)
          (
            exercise.name,
            exercise.sets.where((set) => !set.isWarmUp && (set.reps > 0 || (set.durationSeconds ?? 0) > 0)).length,
          ),
      ], library);

  /// The sets that [templates] ask for, without warm-ups. Exercises without a target don't say it.
  factory MuscleSets.planned(Iterable<WorkoutTemplate> templates, ExerciseLibrary library) => MuscleSets._count([
        for (final template in templates)
          for (final (i, name) in template.exerciseNames.indexed)
            if (RepTarget.tryParse(template.exerciseTargets[i]) case final target?) (name, target.workingSets),
      ], library);

  factory MuscleSets._count(Iterable<(String, int)> sets, ExerciseLibrary library) {
    final byMuscle = {
      for (final muscle in library.muscles)
        if (muscle != _warmUp) muscle: <String, int>{},
    };
    final unknown = <String, int>{};
    for (final (name, count) in sets) {
      if (count == 0) continue;
      final exercise = library.find(name);
      if (exercise?.muscle == _warmUp) continue;
      final counts = exercise == null ? unknown : byMuscle[exercise.muscle]!;
      final key = exercise?.name ?? name.trim();
      counts[key] = (counts[key] ?? 0) + count;
    }
    return MuscleSets._(byMuscle, unknown);
  }

  // a group of the library for exercises that only warm up
  static const _warmUp = 'Warm-up';
}
