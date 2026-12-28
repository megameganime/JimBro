import 'dart:math';

import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/weight_trend.dart' show daysBetween;
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

/// Body weights in kilograms that can be right.
const minBodyKg = 20.0, maxBodyKg = 500.0;

/// More than anyone does in one set.
const _maxSetKg = 1000.0, _maxReps = 1000, _maxSeconds = 6 * 60 * 60;

/// What to tell someone who entered a body weight that can't be right, or null.
String? findBodyWeightError(double? kg, WeightUnit unit) => kg != null && kg >= minBodyKg && kg <= maxBodyKg
    ? null
    : 'Enter ${unit.fromKg(minBodyKg).ceil()}–${unit.fromKg(maxBodyKg).floor()} ${unit.label}';

/// What to ask about a body weight that is far from the one logged closest to [day], or null. A few
/// kilograms can be water and food, and more needs time.
String? askAboutBodyWeight(double kg, DateTime day, Iterable<({DateTime day, double weight})> logged, WeightUnit unit) {
  int distance(({DateTime day, double weight}) entry) => daysBetween(entry.day, day).abs();
  // one from the same day is replaced, maybe because it was wrong
  final others = logged.where((entry) => distance(entry) > 0);
  if (others.isEmpty) return null;
  final closest = others.reduce((a, b) => distance(b) <= distance(a) ? b : a);
  final change = kg - closest.weight;
  if (change.abs() <= 5 + distance(closest) / 7) return null;
  return '${unit.formatKg(kg)} is ${unit.formatKg(change.abs())} ${change > 0 ? 'more' : 'less'} than on '
      '${Formats.date(closest.day)}.';
}

/// What can't be right about the numbers of a set, with the [weight] in [unit].
String? findSetWeightError(double weight, WeightUnit unit) =>
    unit.toKg(weight) <= _maxSetKg ? null : 'At most ${unit.fromKg(_maxSetKg).floor()}';
String? findRepsError(int reps) => reps <= _maxReps ? null : 'At most $_maxReps';
String? findSecondsError(int? seconds) => (seconds ?? 0) <= _maxSeconds ? null : 'At most $_maxSeconds';

bool canBeRight(SetEntry set, WeightUnit unit) =>
    findSetWeightError(set.weightKg, unit) == null &&
    findRepsError(set.reps) == null &&
    findSecondsError(set.durationSeconds) == null;

/// What to ask about a set that is far better than every one of the [earlier] sets of its exercise, or
/// null. Easier sets are fine, they can be warm-ups. All weights are in [unit].
String? askAboutSet(SetEntry set, Iterable<SetEntry> earlier, {required WeightUnit unit, required ExerciseKind kind}) {
  if (earlier.isEmpty) return null;
  final weights = earlier.map((set) => set.weightKg), weight = set.weightKg;
  final isHelp = kind == ExerciseKind.assisted, best = weights.reduce(isHelp ? min : max);
  final [low, high] = [weight, best]..sort();
  // a machine whose weight was never entered says nothing
  if ((isHelp ? weight < best : weight > best && (best > 0 || kind == ExerciseKind.bodyWeight)) &&
      high > low * 1.5 &&
      unit.toKg(high - low) > 20.01) {
    return '${unit.format(weight)}${isHelp ? ' of help' : ''} is ${unit.format(high - low)} ${isHelp ? 'less' : 'more'} than ever before.';
  }
  final reps = earlier.map((set) => set.reps).reduce(max);
  if (reps > 0 && set.reps > reps * 2 && set.reps > reps + 20) {
    return '${set.reps} reps are ${set.reps - reps} more than ever before.';
  }
  final longest = earlier.map((set) => set.durationSeconds ?? 0).reduce(max), seconds = set.durationSeconds ?? 0;
  if (longest > 0 && seconds > longest * 3 && seconds > longest + 120) {
    return '$seconds seconds are ${seconds - longest} more than ever before.';
  }
  return null;
}
