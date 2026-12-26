import 'dart:math';

import 'package:jim_bro/models/body_profile.dart';

/// Which BMI is usual at one age, from the growth charts for boys and girls of the
/// U.S. Centers for Disease Control and Prevention (CDC).
/// https://www.cdc.gov/growthcharts/percentile_data_files.htm
class GrowthChart {
  static const minAge = 5;

  final double _skew, _median, _spread;

  GrowthChart._(this._skew, this._median, this._spread);

  /// Null when there is no chart for this gender or age.
  static GrowthChart? of(Gender? gender, {required double ageInMonths}) {
    final rows = switch (gender) { Gender.male => _boys, Gender.female => _girls, _ => null };
    final position = (ageInMonths - minAge * 12) / 6;
    if (rows == null || position < 0 || position > rows.length - 1) return null;
    final index = min(position.floor(), rows.length - 2);
    final (a, b, part) = (rows[index], rows[index + 1], position - index);
    double between(double from, double to) => from + (to - from) * part;
    return GrowthChart._(between(a.$1, b.$1), between(a.$2, b.$2), between(a.$3, b.$3));
  }

  // the limits the CDC uses: the 5th, 85th and 95th percentile
  late final double healthyFrom = _bmiAt(-1.644854);
  late final double overweightFrom = _bmiAt(1.036433);
  late final double obeseFrom = _bmiAt(1.644854);

  double _bmiAt(double z) => _median * pow(1 + _skew * _spread * z, 1 / _skew);

  /// How many percent of the children in the chart have a lower BMI.
  double percentileOf(double bmi) => 100 * _normal((pow(bmi / _median, _skew) - 1) / (_skew * _spread));

  /// Share of a normal distribution below [z] (Abramowitz and Stegun 26.2.17).
  static double _normal(double z) {
    final t = 1 / (1 + 0.2316419 * z.abs());
    final tail = exp(-z * z / 2) /
        sqrt(2 * pi) *
        t *
        (0.319381530 + t * (-0.356563782 + t * (1.781477937 + t * (-1.821255978 + t * 1.330274429))));
    return z < 0 ? tail : 1 - tail;
  }

  // Skew, median and spread (L, M and S) for every half year from 5 to 18 years.
  static const _boys = [
    (-2.57897, 15.4246, 0.07576),
    (-2.95582, 15.3813, 0.07892),
    (-3.1973, 15.3817, 0.08271),
    (-3.30995, 15.4238, 0.08702),
    (-3.32503, 15.5046, 0.09173),
    (-3.27636, 15.6207, 0.09666),
    (-3.19111, 15.7687, 0.10167),
    (-3.0883, 15.9458, 0.10661),
    (-2.98016, 16.1491, 0.11134),
    (-2.87395, 16.3762, 0.11576),
    (-2.77369, 16.6246, 0.11979),
    (-2.68126, 16.8921, 0.12338),
    (-2.59722, 17.1765, 0.1265),
    (-2.52132, 17.4759, 0.12911),
    (-2.45285, 17.7881, 0.13123),
    (-2.39079, 18.1114, 0.13287),
    (-2.334, 18.4438, 0.13406),
    (-2.28128, 18.7834, 0.13483),
    (-2.23143, 19.1286, 0.13523),
    (-2.18338, 19.4776, 0.13531),
    (-2.13625, 19.8284, 0.13513),
    (-2.08947, 20.1794, 0.13476),
    (-2.04288, 20.5287, 0.13424),
    (-1.99693, 20.8743, 0.13367),
    (-1.9527, 21.2144, 0.1331),
    (-1.91201, 21.5468, 0.13262),
    (-1.87725, 21.8695, 0.1323),
  ];
  static const _girls = [
    (-3.34706, 15.1537, 0.08398),
    (-3.33071, 15.1581, 0.08829),
    (-3.23577, 15.2107, 0.09336),
    (-3.09692, 15.3064, 0.09895),
    (-2.93956, 15.4409, 0.10483),
    (-2.78034, 15.6098, 0.1108),
    (-2.62927, 15.8092, 0.11668),
    (-2.49176, 16.0353, 0.12231),
    (-2.37034, 16.2845, 0.12759),
    (-2.26579, 16.5532, 0.13242),
    (-2.17794, 16.838, 0.13672),
    (-2.10609, 17.1357, 0.14047),
    (-2.04936, 17.4431, 0.14363),
    (-2.00679, 17.7572, 0.14621),
    (-1.97744, 18.0749, 0.14822),
    (-1.96044, 18.3935, 0.14968),
    (-1.95498, 18.7102, 0.15064),
    (-1.96024, 19.0224, 0.15115),
    (-1.97542, 19.3275, 0.15126),
    (-1.99965, 19.6233, 0.15104),
    (-2.0319, 19.9074, 0.15056),
    (-2.07096, 20.1779, 0.1499),
    (-2.11529, 20.4327, 0.14915),
    (-2.16299, 20.6701, 0.14841),
    (-2.21171, 20.8884, 0.14777),
    (-2.25863, 21.0861, 0.14735),
    (-2.30051, 21.2616, 0.14726),
  ];
}

/// Calories per day that someone from 5 to 18 needs to stay active and keep growing, from the
/// Dietary Reference Intakes for Energy (2023) of the U.S. National Academies.
/// https://www.canada.ca/en/health-canada/services/food-nutrition/healthy-eating/dietary-reference-intakes/tables/equations-estimate-energy-requirement.html
double youthCalories({
  required Gender gender,
  required double age,
  required double heightCm,
  required double weightKg,
  required ActivityLevel activity,
}) {
  double boy(_Movement movement) {
    final (base, height, weight) = switch (movement) {
      _Movement.inactive => (-447.51, 13.01, 13.15),
      _Movement.lowActive => (19.12, 8.62, 20.28),
      _Movement.active => (-388.19, 12.66, 20.46),
      _Movement.veryActive => (-671.75, 15.38, 23.25),
    };
    final growth = age < 9 ? 15 : (age < 14 ? 25 : 20);
    return base + 3.68 * age + height * heightCm + weight * weightKg + growth;
  }

  double girl(_Movement movement) {
    final (base, height, weight) = switch (movement) {
      _Movement.inactive => (55.59, 8.43, 17.07),
      _Movement.lowActive => (-297.54, 12.77, 14.73),
      _Movement.active => (-189.55, 11.74, 18.34),
      _Movement.veryActive => (-709.59, 18.22, 14.25),
    };
    final growth = age < 9 ? 15 : (age < 14 ? 30 : 20);
    return base - 22.25 * age + height * heightCm + weight * weightKg + growth;
  }

  double at(_Movement movement) => switch (gender) {
        Gender.male => boy(movement),
        Gender.female => girl(movement),
        Gender.other => (boy(movement) + girl(movement)) / 2,
      };

  return switch (activity) {
    ActivityLevel.low => at(_Movement.inactive),
    // less than the half hour a day of "low active"
    ActivityLevel.light => (at(_Movement.inactive) + at(_Movement.lowActive)) / 2,
    ActivityLevel.moderate => at(_Movement.lowActive),
    ActivityLevel.high => at(_Movement.active),
    ActivityLevel.veryHigh => at(_Movement.veryActive),
  };
}

/// The activity levels the equations were made for: on top of daily life, "low active" is at
/// least half an hour of exercise a day, "active" an hour and "very active" two hours.
enum _Movement { inactive, lowActive, active, veryActive }
