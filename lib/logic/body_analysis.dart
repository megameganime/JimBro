import 'dart:math';

import 'package:jim_bro/logic/burn_rate.dart';
import 'package:jim_bro/logic/growth.dart';
import 'package:jim_bro/logic/weight_trend.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';

typedef Range = ({double min, double max});

/// Estimates based on common formulas. A value is null when the details it needs are missing.
/// Weights are in kilograms.
class BodyAnalysis {
  final BodyProfile profile;
  final double? weightKg;
  final double? goalKg;

  /// All logged weights by day, oldest first.
  final List<({DateTime day, double weightKg})> history;

  /// What the user does in a usual week.
  final List<TrainingEntry> trainingWeek;

  /// Steps of a usual day when other apps count them. They say more about the daily life than what
  /// the user chose in the [profile], so that is ignored then.
  final int? measuredSteps;

  /// See [withNeeds].
  final double? measuredNeeds;
  final DateTime now;

  BodyAnalysis({
    required this.profile,
    this.weightKg,
    this.goalKg,
    this.history = const [],
    this.trainingWeek = const [],
    this.measuredSteps,
    this.measuredNeeds,
    required this.now,
  });

  /// The same analysis with what the user really needs on a day without activities, instead of the
  /// average for people like them.
  BodyAnalysis withNeeds(double kcal) => BodyAnalysis(
        profile: profile,
        weightKg: weightKg,
        goalKg: goalKg,
        history: history,
        trainingWeek: trainingWeek,
        measuredSteps: measuredSteps,
        measuredNeeds: kcal,
        now: now,
      );

  late final int? age = profile.ageOn(now);

  /// Under 18, growth charts and formulas for that age are used. There is no reliable one for
  /// body fat or muscle growth, and losing weight takes a doctor's advice, so those are left out.
  bool get isMinor => (age ?? 18) < 18;

  /// Too young for any of the estimates.
  bool get isTooYoung => (age ?? 18) < GrowthChart.minAge;

  late final double? _ageInMonths =
      profile.birthDate == null ? null : now.difference(profile.birthDate!).inDays / 30.4375;

  late final GrowthChart? _chart = isMinor ? GrowthChart.of(profile.gender, ageInMonths: _ageInMonths!) : null;

  /// Where a healthy BMI, overweight and obesity start. Null when that depends on a detail
  /// that is missing.
  late final ({double healthy, double overweight, double obese})? _bmiLimits = () {
    if (!isMinor) return (healthy: 18.5, overweight: 25.0, obese: 30.0);
    final chart = _chart;
    return chart == null ? null : (healthy: chart.healthyFrom, overweight: chart.overweightFrom, obese: chart.obeseFrom);
  }();

  late final double? _heightM = profile.heightCm == null ? null : profile.heightCm! / 100;

  late final double? bmi = () {
    final weight = weightKg, height = _heightM;
    return weight == null || height == null || isTooYoung ? null : weight / (height * height);
  }();

  String? get bmiCategory => switch ((bmi, _bmiLimits)) {
        (final bmi?, final limits?) => bmi < limits.healthy
            ? 'Underweight'
            : bmi < limits.overweight
                ? 'Healthy'
                : bmi < limits.obese
                    ? 'Overweight'
                    : 'Obese',
        _ => null,
      };

  /// How many percent of children of the same age have a lower BMI. Null for adults.
  late final double? bmiPercentile = bmi == null ? null : _chart?.percentileOf(bmi!);

  /// False for people who are still growing or underweight. They shouldn't be told to eat less than
  /// the formulas say, or to make up for eating more.
  late final bool canEatLess = !isMinor && bmiCategory != 'Underweight';

  /// Body weights with a healthy BMI.
  late final Range? healthyWeight = () {
    final height = _heightM, limits = _bmiLimits;
    if (height == null || limits == null) return null;
    return (min: limits.healthy * height * height, max: limits.overweight * height * height);
  }();

  /// True when [bodyFat] was entered by the user instead of estimated from measurements.
  bool get isBodyFatMeasured => profile.bodyFatPercent != null;

  /// Body fat in percent, estimated with the U.S. Navy method when it wasn't entered.
  late final double? bodyFat = () {
    if (profile.bodyFatPercent != null) return profile.bodyFatPercent;
    if (isMinor) return null;
    final height = profile.heightCm, neck = profile.neckCm, waist = profile.waistCm;
    if (height == null || neck == null || waist == null) return null;
    double log10(double value) => log(value) / ln10;
    final double density;
    switch (profile.gender) {
      case Gender.male:
        if (waist <= neck) return null;
        density = 1.0324 - 0.19077 * log10(waist - neck) + 0.15456 * log10(height);
      case Gender.female:
        final hips = profile.hipsCm;
        if (hips == null || waist + hips <= neck) return null;
        density = 1.29579 - 0.35004 * log10(waist + hips - neck) + 0.22100 * log10(height);
      case Gender.other || null:
        return null;
    }
    final percent = 495 / density - 450;
    return percent >= 2 && percent <= 65 ? percent : null; // outside of that, a measurement is wrong
  }();

  late final double? leanMassKg = weightKg == null || bodyFat == null ? null : weightKg! * (1 - bodyFat! / 100);

  late final double? waistToHeight =
      profile.waistCm == null || profile.heightCm == null || isTooYoung ? null : profile.waistCm! / profile.heightCm!;

  /// Calories burned per day at rest: Katch-McArdle when body fat is known, otherwise
  /// Mifflin-St Jeor.
  late final double? restingCalories = () {
    if (isMinor) return null;
    if (leanMassKg != null) return 370 + 21.6 * leanMassKg!;
    final weight = weightKg, height = profile.heightCm, years = age;
    if (weight == null || height == null || years == null || profile.gender == null) return null;
    return 10 * weight + 6.25 * height - 5 * years + switch (profile.gender!) { Gender.male => 5, Gender.female => -161, Gender.other => -78 };
  }();

  /// Calories needed on a day without training.
  late final double? restDayCalories = () {
    final (from, to, share) = _dailyLife;
    if (from == null || isTooYoung) return null;
    final low = _restDayCalories(from), high = to == null ? low : _restDayCalories(to);
    if (low == null || high == null) return null;
    final measured = measuredNeeds;
    if (measured != null && canEatLess) return max(measured, restingCalories!);
    return low + (high - low) * share;
  }();

  /// How the user lives, or between which two levels and how far, by their steps. Steps don't show
  /// hard physical work, so more of them only count on the days they are made.
  late final (DailyLife?, DailyLife?, double) _dailyLife = () {
    if (measuredSteps == null) return (profile.dailyLife, null, 0.0);
    const levels = [DailyLife.sitting, DailyLife.someWalking, DailyLife.standing];
    final from = _usualSteps < levels[1].usualSteps ? 0 : 1;
    final low = levels[from], high = levels[from + 1];
    return (low, high, (_usualSteps - low.usualSteps) / (high.usualSteps - low.usualSteps));
  }();

  late final int _usualSteps =
      measuredSteps?.clamp(DailyLife.sitting.usualSteps, DailyLife.standing.usualSteps) ??
          (profile.dailyLife ?? DailyLife.someWalking).usualSteps;

  double? _restDayCalories(DailyLife dailyLife) {
    if (!isMinor) return restingCalories == null ? null : restingCalories! * dailyLife.factor;
    final gender = profile.gender, height = profile.heightCm, weight = weightKg;
    if (gender == null || height == null || weight == null) return null;
    return youthCalories(gender: gender, age: _ageInMonths! / 12, heightCm: height, weightKg: weight, dailyLife: dailyLife);
  }

  late final BurnRate burnRate = BurnRate(
    profile: profile,
    weights: history.isEmpty && weightKg != null ? [(day: now, weightKg: weightKg!)] : history,
    usualSteps: _usualSteps,
  );

  /// Calories [training] burns per day, averaged over the week. Null without a weight.
  double? perDay(TrainingEntry training) {
    final each = burnRate.kcal(training.effort, training.minutes, now);
    return each == null ? null : each * training.timesPerWeek / 7;
  }

  late final double _trainingCalories = trainingWeek.fold(0, (sum, training) => sum + (perDay(training) ?? 0));

  /// Calories that keep the weight the same with the usual training, or for minors, that are enough
  /// to keep growing.
  late final double? maintenanceCalories = restDayCalories == null ? null : restDayCalories! + _trainingCalories;

  /// Usual weekly loss that keeps most of the muscle, or null when losing weight isn't advisable.
  late final Range? weeklyLossKg = () {
    final weight = weightKg;
    if (weight == null || isMinor || bmiCategory == 'Underweight') return null;
    return (min: weight * 0.005, max: weight * 0.01);
  }();

  /// Usual weekly gain that adds little fat.
  late final Range? weeklyGainKg =
      weightKg == null || isMinor ? null : (min: weightKg! * 0.0025, max: weightKg! * 0.005);

  /// Daily calories for [weeklyLossKg]. Without training, that's never below what the body needs
  /// at rest.
  late final Range? lossCalories = () {
    final restDay = restDayCalories, loss = weeklyLossKg;
    if (restDay == null || loss == null) return null;
    double eat(double weekly) => max(restDay - weekly * kcalPerKg / 7, restingCalories!) + _trainingCalories;
    return (min: eat(loss.max), max: eat(loss.min));
  }();

  /// Daily calories for [weeklyGainKg].
  late final Range? gainCalories = () {
    final maintenance = maintenanceCalories, gain = weeklyGainKg;
    if (maintenance == null || gain == null) return null;
    return (min: maintenance + gain.min * kcalPerKg / 7, max: maintenance + gain.max * kcalPerKg / 7);
  }();

  /// Daily calories to get to the goal at a healthy pace, or to keep the weight without one.
  /// Training isn't included: what it burns is added on the days it happens.
  late final int? recommendedCalories = () {
    final restDay = restDayCalories;
    if (restDay == null) return null;
    final range = weeksToGoal == null ? null : (goalKg! < weightKg! ? lossCalories : gainCalories);
    final kcal = range == null ? restDay : (range.min + range.max) / 2 - _trainingCalories;
    return (kcal / 50).round() * 50;
  }();

  /// Grams of protein per day that help to build muscle. More than 1.6 g per kilogram didn't help
  /// further in a review of 49 studies with adults (Morton et al. 2018). Fat needs little protein,
  /// so weight above the limit for obesity isn't counted.
  late final int? recommendedProtein = () {
    final weight = weightKg, height = _heightM, limits = _bmiLimits;
    if (weight == null || isMinor) return null;
    final counted = height == null || limits == null ? weight : min(weight, limits.obese * height * height);
    return (counted * 1.6 / 5).round() * 5;
  }();

  /// Muscle that can be built per month with regular training and enough food.
  late final Range? monthlyMuscleKg = () {
    final weight = weightKg, training = profile.training;
    if (weight == null || training == null || isMinor) return null;
    final share = switch (profile.gender) { Gender.female => 0.5, Gender.male => 1.0, _ => 0.75 };
    return (min: weight * training.minMonthlyGain * share, max: weight * training.maxMonthlyGain * share);
  }();

  /// Weight change per week over the last four weeks. Needs three weights over at least a week.
  late final double? weeklyTrendKg = weeklyChange(history, now);

  /// Weeks until the goal at the usual pace, or null when there is no goal or it's reached.
  late final Range? weeksToGoal = () {
    final weight = weightKg, goal = goalKg;
    if (weight == null || goal == null || (goal - weight).abs() < 0.05) return null;
    final pace = goal < weight ? weeklyLossKg : weeklyGainKg;
    if (pace == null) return null;
    // don't make a plan towards an unhealthy weight
    if (goal < weight && healthyWeight != null && goal < healthyWeight!.min) return null;
    final distance = (goal - weight).abs();
    return (min: distance / pace.max, max: distance / pace.min);
  }();

  /// Weeks until the goal if the weight keeps changing like in the last four weeks.
  late final double? weeksToGoalAtTrend = () {
    final weight = weightKg, goal = goalKg, trend = weeklyTrendKg;
    if (weight == null || goal == null || trend == null || weeksToGoal == null || trend.abs() < 0.05) return null;
    final weeks = (goal - weight) / trend;
    return weeks > 0 && weeks <= 104 ? weeks : null;
  }();
}
