import 'package:jim_bro/logic/weight_trend.dart';
import 'package:jim_bro/models/calorie_entry.dart';

/// What the user really needs per day, from what they ate and what that did to their weight.
///
/// Someone who loses weight ate less than they needed, by about [kcalPerKg] for each kilogram.
class CalorieNeeds {
  static const _days = 28, neededDays = 14;

  /// How far such a result was off for a single person in a study with 140 adults over two years
  /// (Sanghvi et al. 2015).
  static const _margin = 200;

  /// Days with calories in the last four weeks. Today isn't over, so it doesn't count.
  final int loggedDays;

  /// Whether there are enough weights to know where they are going.
  final bool hasTrend;

  /// Calories per day that keep the weight, including all activities. Null without enough entries.
  final double? total;

  /// The same for a day without activities.
  final double? withoutActivities;

  const CalorieNeeds._(this.loggedDays, this.hasTrend, this.total, this.withoutActivities);

  ({int min, int max})? get range {
    final total = this.total;
    if (total == null) return null;
    int round(double kcal) => (kcal / 50).round() * 50;
    return (min: round(total - _margin), max: round(total + _margin));
  }

  /// [burnedOn] says what activities burned on a day, on top of daily life.
  factory CalorieNeeds.find({
    required List<CalorieEntry> eaten,
    required List<({DateTime day, double weightKg})> weights,
    required int Function(DateTime day) burnedOn,
    required DateTime now,
  }) {
    final kcal = {
      for (final entry in eaten)
        if (entry.kcal > 0) daysBetween(entry.date, now): entry.kcal,
    };
    DateTime dayBefore(int days) => DateTime(now.year, now.month, now.day - days);

    // the last four weeks count most, but those before too, so one unusual week changes little
    const weights4 = [4, 3, 2, 1];
    var shares = 0, total = 0.0, activities = 0.0;
    for (final (weeks, share) in weights4.indexed) {
      final last = weeks * 7;
      final days = [for (var ago = last + 1; ago <= last + _days; ago++) ago];
      final logged = days.map((ago) => kcal[ago]).nonNulls.toList();
      final change = weeklyChange(weights, dayBefore(last), minDays: neededDays);
      if (logged.length < neededDays || change == null) {
        if (weeks == 0) return CalorieNeeds._(logged.length, change != null, null, null);
        break;
      }
      shares += share;
      total += share * (logged.reduce((a, b) => a + b) / logged.length - change * kcalPerKg / 7);
      activities += share * days.fold(0, (sum, ago) => sum + burnedOn(dayBefore(ago))) / _days;
    }
    final logged = [for (var ago = 1; ago <= _days; ago++) ?kcal[ago]].length;
    return CalorieNeeds._(logged, true, total / shares, (total - activities) / shares);
  }
}
