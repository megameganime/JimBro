import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

/// Rates sets, exercises and workouts, so they can be compared with last time. [unit] is
/// the unit the weights are in; the score is the same for every unit.
///
/// A set is worth (weight in kg + 20) x (reps + 30) / 20 points. That follows how the
/// heaviest possible lift is estimated from a set: more weight, more reps and more sets all
/// raise the score. The 20 on top of the weight makes
/// sets without weight count. Time adds one rep per minute, or one rep per two seconds for
/// sets that are only timed, such as a plank.
///
/// With the [exercise] and what the user weighed, the part of the body that is moved counts like
/// any other weight.
double scoreSet(SetEntry set, WeightUnit unit, {ExerciseInfo? exercise, double? bodyWeightKg}) {
  final seconds = set.durationSeconds ?? 0;
  if (set.reps <= 0 && seconds <= 0) return 0;
  final isTimed = seconds > 0 && (set.reps <= 0 || exercise?.kind == ExerciseKind.time);
  final reps = isTimed ? seconds / 2 : set.reps + seconds / 60;
  final weight = unit.toKg(set.weightKg);
  return ((exercise?.loadOf(weight, bodyWeightKg) ?? weight) + 20) * (reps + 30) / 20;
}

/// Warm-up sets don't count. Older sets don't say whether they were one, so to compare with them,
/// [countWarmUps] has to be true on both sides.
int scoreSets(
  Iterable<SetEntry> sets,
  WeightUnit unit, {
  bool countWarmUps = false,
  ExerciseInfo? exercise,
  double? bodyWeightKg,
}) =>
    sets
        .where((set) => countWarmUps || !set.isWarmUp)
        .fold(0.0, (sum, set) => sum + scoreSet(set, unit, exercise: exercise, bodyWeightKg: bodyWeightKg))
        .round();

/// How to score things that are compared with each other, so it's the same for all of them.
class ScoreRule {
  final WeightUnit unit;
  final ExerciseLibrary library;
  final bool countWarmUps;
  final bool useBodyWeight;

  ScoreRule(this.unit, this.library, Iterable<Exercise> compared)
      : countWarmUps = compared.any((exercise) => haveOldSets(exercise.sets)),
        useBodyWeight = compared.every((exercise) => exercise.bodyWeightKg != null);

  int scoreOf(Exercise exercise) => scoreSets(
        exercise.sets,
        unit,
        countWarmUps: countWarmUps,
        exercise: library.find(exercise.name),
        bodyWeightKg: useBodyWeight ? exercise.bodyWeightKg : null,
      );

  /// The sum of what its exercises show, so the numbers on screen add up.
  int scoreOfWorkout(WorkoutInstance workout) =>
      workout.exercises.fold(0, (sum, exercise) => sum + scoreOf(exercise));
}

/// Whether any of the [sets] was logged before they had a kind.
bool haveOldSets(Iterable<SetEntry> sets) => sets.any((set) => set.kind == null);

