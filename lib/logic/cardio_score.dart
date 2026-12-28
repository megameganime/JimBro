import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/burn_rate.dart';
import 'package:jim_bro/models/activity_entry.dart';

/// Rates cardio: its minutes times how much energy it takes compared to resting. So both longer and
/// harder cardio is worth more, and what the user weighs makes no difference.
///
/// Calories from a watch or a machine say better how hard it was than the chosen effort. Null for
/// weight lifting, which the workouts rate, for steps, and when nothing says how hard it was.
int? scoreCardio(ActivityEntry entry, BurnRate burnRate) {
  if (entry is StepsEntry || entry.activity.kind != ActivityKind.cardio || entry.minutes <= 0) return null;
  final kcal = entry.isMeasured ? entry.kcal : null, rest = burnRate.atRest(entry.minutes, entry.day);
  final met = kcal != null && rest != null && rest > 0 ? 1 + kcal / rest : entry.effort?.met;
  return met == null ? null : (met * entry.minutes).round();
}

/// The score of the last time before [entry] that the user did the same, or null. [all] activities are
/// sorted from old to new.
int? scoreLastCardio(ActivityEntry entry, List<ActivityEntry> all, BurnRate burnRate) {
  final index = all.indexWhere((other) => identical(other, entry));
  for (final other in all.take(index < 0 ? 0 : index).toList().reversed) {
    if (other.name != entry.name || other.activity.id != entry.activity.id) continue;
    if (scoreCardio(other, burnRate) case final score?) return score;
  }
  return null;
}
