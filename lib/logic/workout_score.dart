import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

/// Rates sets, exercises and workouts, so they can be compared with last time. [unit] is
/// the unit the weights are in; the score is the same for every unit.
///
/// A set is worth (weight in kg + 20) x (reps + 30) / 20 points. That follows how the
/// heaviest possible lift is estimated from a set: more weight, more reps and more sets all
/// raise the score, and light warm-up sets count less. The 20 on top of the weight makes
/// sets without weight count. Time adds one rep per minute, or one rep per two seconds for
/// sets that are only timed, such as a plank.
double scoreSet(SetEntry set, WeightUnit unit) {
  final seconds = set.durationSeconds ?? 0;
  if (set.reps <= 0 && seconds <= 0) return 0;
  final reps = set.reps > 0 ? set.reps + seconds / 60 : seconds / 2;
  return (unit.toKg(set.weightKg) + 20) * (reps + 30) / 20;
}

int scoreSets(Iterable<SetEntry> sets, WeightUnit unit) => sets.fold(0.0, (sum, set) => sum + scoreSet(set, unit)).round();

/// The sum of what its exercises show, so the numbers on screen add up.
int scoreWorkout(WorkoutInstance workout, WeightUnit unit) =>
    workout.exercises.fold(0, (sum, exercise) => sum + scoreSets(exercise.sets, unit));
