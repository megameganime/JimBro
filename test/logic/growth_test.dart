import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/growth.dart';
import 'package:jim_bro/models/body_profile.dart';

void main() {
  test('percentiles match the results of the official CDC program', () {
    // gender, age in months, BMI, its percentile, BMI at the 95th percentile
    const official = [
      (Gender.male, 72.77, 14.167, 12.82, 18.43),
      (Gender.male, 141.27, 18.263, 60.00, 23.96),
      (Gender.male, 195.52, 16.739, 2.29, 27.74),
      (Gender.male, 206.00, 26.329, 90.35, 28.34),
      (Gender.female, 66.10, 15.217, 51.72, 18.49),
      (Gender.female, 123.79, 20.735, 87.63, 23.30),
      (Gender.female, 170.71, 18.064, 29.76, 27.42),
      (Gender.female, 210.79, 23.023, 70.35, 30.00),
    ];
    for (final (gender, months, bmi, percentile, p95) in official) {
      final chart = GrowthChart.of(gender, ageInMonths: months)!;
      expect(chart.percentileOf(bmi), closeTo(percentile, 0.25), reason: '$gender at $months months');
      expect(chart.obeseFrom, closeTo(p95, 0.02), reason: '$gender at $months months');
      expect(chart.percentileOf(chart.healthyFrom), closeTo(5, 0.001));
      expect(chart.percentileOf(chart.overweightFrom), closeTo(85, 0.001));
    }
  });

  test('there is a chart for boys and girls from 5 to 18', () {
    for (final gender in [Gender.male, Gender.female]) {
      expect(GrowthChart.of(gender, ageInMonths: 60), isNotNull);
      expect(GrowthChart.of(gender, ageInMonths: 216), isNotNull);
      expect(GrowthChart.of(gender, ageInMonths: 59), isNull);
      expect(GrowthChart.of(gender, ageInMonths: 217), isNull);
    }
    expect(GrowthChart.of(Gender.other, ageInMonths: 150), isNull);
    expect(GrowthChart.of(null, ageInMonths: 150), isNull);
  });

  test('calories follow the equations for that age', () {
    double boy(ActivityLevel activity) => youthCalories(gender: Gender.male, age: 16, heightCm: 175, weightKg: 65, activity: activity);
    double girl(ActivityLevel activity) => youthCalories(gender: Gender.female, age: 12, heightCm: 152, weightKg: 42, activity: activity);
    expect(boy(ActivityLevel.low), closeTo(2762.87, 0.01));
    expect(boy(ActivityLevel.moderate), closeTo(2924.70, 0.01));
    expect(boy(ActivityLevel.high), closeTo(3236.09, 0.01));
    expect(boy(ActivityLevel.veryHigh), closeTo(3609.88, 0.01));
    expect(girl(ActivityLevel.low), closeTo(1816.89, 0.01));
    expect(girl(ActivityLevel.moderate), closeTo(2025.16, 0.01));
    expect(girl(ActivityLevel.high), closeTo(2128.21, 0.01));
    expect(girl(ActivityLevel.veryHigh), closeTo(2421.35, 0.01));
    for (final need in [boy, girl]) {
      final levels = ActivityLevel.values.map(need).toList();
      expect(levels, [...levels]..sort(), reason: 'more activity needs more');
    }
  });
}
