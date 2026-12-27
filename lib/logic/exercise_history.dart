import 'dart:math';

import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

/// The sets of one exercise in one workout, with the weights in the user's unit.
class ExerciseSession {
  final String workoutId;
  final DateTime day;
  final String? workoutName;
  final String? note;
  final List<SetEntry> sets;

  const ExerciseSession({required this.workoutId, required this.day, this.workoutName, this.note, required this.sets});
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
  static List<Measure> forSets(Iterable<SetEntry> sets) => [
        for (final measure in heaviest.of(sets) > 0 ? const [heaviest, oneRepMax, volume] : const [reps, time])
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
Measure? findNewRecord(SetEntry set, {required List<SetEntry> history, List<SetEntry> before = const []}) {
  if (history.isEmpty) return null;
  final earlier = [...history, ...before];
  return Measure.forSets([...earlier, set])
      .where((measure) => measure != Measure.volume && measure.of([set]) > measure.of(earlier) + _tolerance)
      .firstOrNull;
}
