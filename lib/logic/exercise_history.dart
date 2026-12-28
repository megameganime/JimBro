import 'dart:math';

import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

/// The sets of one exercise in one workout, with the weights in the user's unit.
class ExerciseSession {
  final String workoutId;
  final DateTime day;
  final String? workoutName;
  final String? note;
  final List<SetEntry> sets;

  /// Of the user at that time, in their unit.
  final double? bodyWeight;

  /// Whether it was in a starting or deload week, which is easier on purpose.
  final bool isEasy;

  const ExerciseSession({
    required this.workoutId,
    required this.day,
    this.workoutName,
    this.note,
    this.bodyWeight,
    this.isEasy = false,
    required this.sets,
  });

  /// The same with what was really moved in [exercise] as the weights.
  ExerciseSession withLoads(ExerciseInfo exercise) => ExerciseSession(
        workoutId: workoutId,
        day: day,
        workoutName: workoutName,
        note: note,
        bodyWeight: bodyWeight,
        isEasy: isEasy,
        sets: [for (final set in sets) set.copyWith(weightKg: exercise.loadOf(set.weightKg, bodyWeight))],
      );
}

/// Estimates the weight for a single rep with Epley's formula. Null for sets of more than 10 reps,
/// which say too little about it.
double? estimateOneRepMax(SetEntry set) {
  if (set.weightKg <= 0 || set.reps < 1 || set.reps > 10) return null;
  return set.reps == 1 ? set.weightKg : set.weightKg * (1 + set.reps / 30);
}

/// What the progress in an exercise can be measured with.
enum Measure {
  heaviest('Heaviest set'),
  oneRepMax('Est. one-rep max'),
  volume('Volume'),
  reps('Most reps'),
  time('Longest set');

  const Measure(this.label);

  final String label;

  double _of(SetEntry set) => switch (this) {
        heaviest => set.weightKg,
        oneRepMax => estimateOneRepMax(set) ?? 0,
        volume => set.weightKg * set.reps,
        reps => set.reps.toDouble(),
        time => (set.durationSeconds ?? 0).toDouble(),
      };

  /// The value of the best of the [sets], or of all together for the volume. 0 when there is none.
  double of(Iterable<SetEntry> sets) => sets.map(_of).fold(0, this == volume ? (a, b) => a + b : max);

  /// Writes a [value], whose weight is already in [unit].
  String format(double value, WeightUnit unit) => switch (this) {
        heaviest || oneRepMax => unit.format(value),
        volume => '${value.round()} ${unit.label}',
        reps => '${value.round()} reps',
        time => '${value.round()}s',
      };

  /// The ones that say something about [sets]: weights if there are any, otherwise reps and time.
  /// With the body as the weight, the heaviest set would only say how heavy the user is.
  static List<Measure> forSets(Iterable<SetEntry> sets, {ExerciseKind kind = ExerciseKind.weight}) => [
        for (final measure in switch (kind) {
          ExerciseKind.time => const [time],
          ExerciseKind.bodyWeight || ExerciseKind.assisted => const [reps, oneRepMax, time],
          ExerciseKind.weight => heaviest.of(sets) > 0 ? const [heaviest, oneRepMax, volume] : const [reps, time],
        })
          if (measure.of(sets) > 0) measure,
      ];
}

// weights change a tiny bit when they are converted
const _tolerance = 0.01;

/// The best of the [sessions], and the first one if several are equally good.
({ExerciseSession session, double value})? findRecord(Measure measure, List<ExerciseSession> sessions) {
  ({ExerciseSession session, double value})? best;
  for (final session in [...sessions]..sort((a, b) => a.day.compareTo(b.day))) {
    final value = measure.of(session.sets);
    if (value > (best?.value ?? 0) + _tolerance) best = (session: session, value: value);
  }
  return best;
}

/// What [set] is better in than all sets in [history] and the ones [before] it today. Null without
/// a history, because then everything would be a record.
Measure? findNewRecord(
  SetEntry set, {
  required List<SetEntry> history,
  List<SetEntry> before = const [],
  ExerciseKind kind = ExerciseKind.weight,
}) {
  if (history.isEmpty) return null;
  final earlier = [...history, ...before];
  if (kind.movesBody && set.reps > 0) {
    // less help is harder, and more reps only count if it wasn't easier than before
    double difficulty(SetEntry set) => kind == ExerciseKind.assisted ? -set.weightKg : set.weightKg;
    final asHard = earlier.where((other) => other.reps > 0 && difficulty(other) >= difficulty(set) - _tolerance);
    if (asHard.isEmpty) return Measure.heaviest;
    return asHard.every((other) => other.reps < set.reps) ? Measure.reps : null;
  }
  return Measure.forSets([...earlier, set], kind: kind)
      .where((measure) => measure != Measure.volume && measure.of([set]) > measure.of(earlier) + _tolerance)
      .firstOrNull;
}
