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
double scoreSet(SetEntry set, WeightUnit unit) {
  final seconds = set.durationSeconds ?? 0;
  if (set.reps <= 0 && seconds <= 0) return 0;
  final reps = set.reps > 0 ? set.reps + seconds / 60 : seconds / 2;
  return (unit.toKg(set.weightKg) + 20) * (reps + 30) / 20;
}

/// Warm-up sets don't count. Older sets don't say whether they were one, so to compare with them,
/// [countWarmUps] has to be true on both sides.
int scoreSets(Iterable<SetEntry> sets, WeightUnit unit, {bool countWarmUps = false}) => sets
    .where((set) => countWarmUps || !set.isWarmUp)
    .fold(0.0, (sum, set) => sum + scoreSet(set, unit))
    .round();

/// Whether any of the [sets] was logged before they had a kind.
bool haveOldSets(Iterable<SetEntry> sets) => sets.any((set) => set.kind == null);

/// The sum of what its exercises show, so the numbers on screen add up.
int scoreWorkout(WorkoutInstance workout, WeightUnit unit, {bool countWarmUps = false}) =>
    workout.exercises.fold(0, (sum, exercise) => sum + scoreSets(exercise.sets, unit, countWarmUps: countWarmUps));
