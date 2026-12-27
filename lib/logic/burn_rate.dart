import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/models/body_profile.dart';

/// How many calories activities burn for one person, on top of what their body uses anyway.
///
/// The body burns some more after exercise and to digest the food that makes up for it, about 28%
/// in the method of the U.S. Dietary Reference Intakes. It also saves about 28% during the rest of
/// the day (Careau et al. 2021, doi.org/10.1016/j.cub.2021.08.016). So neither is counted.
class BurnRate {
  final BodyProfile profile;

  /// All logged weights by day, oldest first.
  final List<({DateTime day, double weightKg})> weights;

  /// Steps that daily life already includes.
  final int usualSteps;

  const BurnRate({required this.profile, required this.weights, required this.usualSteps});

  /// The last weight logged up to [day], or the first one for days before that.
  double? weightOn(DateTime day) {
    final nextDay = DateTime(day.year, day.month, day.day + 1);
    return (weights.where((entry) => entry.day.isBefore(nextDay)).lastOrNull ?? weights.firstOrNull)?.weightKg;
  }

  /// Calories burned in [minutes], or null without a weight.
  double? kcal(Effort effort, num minutes, DateTime day) {
    final rest = atRest(minutes, day);
    return rest == null ? null : (effort.met - 1) * rest;
  }

  /// Calories the body uses in [minutes] anyway, or null without a weight.
  double? atRest(num minutes, DateTime day) {
    final perHour = _perHourAtRest(day);
    return perHour == null ? null : perHour * minutes / 60;
  }

  /// How long it takes to burn [kcal], or null without a weight.
  int? minutesFor(Effort effort, num kcal, DateTime day) {
    final perHour = this.kcal(effort, 60, day);
    return perHour == null ? null : (kcal / perHour * 60).ceil();
  }

  /// 1 kcal per kilogram for adults, which is how the energy use of activities is defined.
  /// Younger people use more, estimated with the Schofield equations.
  double? _perHourAtRest(DateTime day) {
    final weight = weightOn(day);
    if (weight == null) return null;
    final age = profile.ageOn(day);
    if (age == null || age >= 18) return weight;
    double boy() => age < 10 ? 22.706 * weight + 504.3 : 17.686 * weight + 658.2;
    double girl() => age < 10 ? 20.315 * weight + 485.9 : 13.384 * weight + 692.6;
    final perDay = switch (profile.gender) {
      Gender.male => boy(),
      Gender.female => girl(),
      Gender.other || null => (boy() + girl()) / 2,
    };
    return perDay / 24;
  }
}

/// Time a set takes when it wasn't logged, and the rest after it with the way to the next exercise.
const secondsPerSet = 45, secondsOfRest = 135;

/// How long a workout probably took. [seconds] is the time of all [sets] without rest.
int estimateWorkoutMinutes({required int sets, required int seconds}) => ((seconds + sets * secondsOfRest) / 60).round();
