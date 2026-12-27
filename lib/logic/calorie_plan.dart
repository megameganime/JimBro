import 'dart:math';

import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/logic/calorie_needs.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/food_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/meal_choices.dart';

/// When too much was eaten.
enum BurnPeriod {
  today('Today'),
  yesterday('Yesterday'),
  thisWeek('This week'),
  lastWeek('Last week');

  const BurnPeriod(this.label);

  final String label;
}

/// How much the user wants to burn per day, or per week.
typedef BurnGoal = ({int kcal, bool weekly});

/// Compares what was eaten and burned with the goal, and divides what is left over the meals of
/// the day.
class CaloriePlan {
  final BodyAnalysis analysis;

  /// Daily goal set by the user.
  final int? goal;

  /// Not set by default, and separate from [goal].
  final BurnGoal? burnGoal;

  /// Grams of protein per day set by the user.
  final int? ownProteinGoal;

  /// Everything that was eaten, oldest first.
  final List<FoodEntry> foods;

  /// The sum of each logged day, oldest first.
  final List<CalorieEntry> entries;

  /// Everything that burned calories, logged workouts included.
  final List<ActivityEntry> activities;

  /// The meals of a day, by time.
  final List<MealTime> meals;
  final MealChoices choices;
  final DateTime now;

  CaloriePlan({
    required this.analysis,
    this.goal,
    this.burnGoal,
    this.ownProteinGoal,
    this.foods = const [],
    this.entries = const [],
    this.activities = const [],
    this.meals = MealTime.recommended,
    this.choices = const MealChoices(),
    required this.now,
  });

  /// The same plan at another time.
  CaloriePlan at(DateTime now) => _copyWith(now: now);

  CaloriePlan _copyWith({BodyAnalysis? analysis, DateTime? now}) => CaloriePlan(
        analysis: analysis ?? this.analysis,
        goal: goal,
        burnGoal: burnGoal,
        ownProteinGoal: ownProteinGoal,
        foods: foods,
        entries: entries,
        activities: activities,
        meals: meals,
        choices: choices,
        now: now ?? this.now,
      );

  /// Going over the goal by less than this isn't worth mentioning.
  static const _margin = 50;

  /// Calories to eat on a day without activity: the goal, or what is recommended without one.
  late final int? target = goal ?? analysis.recommendedCalories;

  /// Calories to eat today: the target and what was burned on top of daily life.
  late final int? budget = target == null ? null : target! + extraBurnedToday;

  late final int eatenToday = eatenOn(now);
  late final int burnedToday = burnedOn(now);
  late final int extraBurnedToday = extraBurnedOn(now);

  /// From Monday up to today.
  late final int burnedThisWeek = [
    for (var ago = 0; ago < now.weekday; ago++) burnedOn(DateTime(now.year, now.month, now.day - ago)),
  ].fold(0, (sum, kcal) => sum + kcal);

  /// Calories left today, negative when more than the budget was eaten.
  late final int? left = budget == null ? null : budget! - eatenToday;

  int eatenOn(DateTime day) => entries.where((entry) => _isSameDay(entry.date, day)).firstOrNull?.kcal ?? 0;

  /// Grams of protein in what was eaten on [day], as far as it's known.
  int proteinOn(DateTime day) =>
      foods.where((food) => _isSameDay(food.day, day)).fold(0.0, (sum, food) => sum + (food.protein ?? 0)).round();

  /// Nothing is recommended to people under 18, and a goal isn't shown to them either.
  late final int? proteinGoal = analysis.isMinor ? null : ownProteinGoal ?? analysis.recommendedProtein;

  /// Whether the user logs foods, so that their protein says something.
  late final bool knowsProtein = () {
    final since = DateTime(now.year, now.month, now.day - 14);
    return foods.any((food) => food.protein != null && !food.day.isBefore(since));
  }();

  int burnedOn(DateTime day) => _activitiesOn(day).fold(0, (sum, activity) => sum + activity.countedKcal);

  /// Without the steps of a usual day, which the [target] already includes.
  int extraBurnedOn(DateTime day) => _activitiesOn(day).fold(0, (sum, activity) => sum + activity.extraKcal);

  Iterable<ActivityEntry> _activitiesOn(DateTime day) => activities.where((activity) => _isSameDay(activity.day, day));

  /// Whether the user may make up for eating more.
  bool get canBurn => analysis.canEatLess;

  /// What the entries say about the calories the user needs.
  late final CalorieNeeds needs =
      CalorieNeeds.find(eaten: entries, weights: analysis.history, burnedOn: extraBurnedOn, now: now);

  /// The same plan with what is recommended based on [needs], if they are known.
  CaloriePlan withNeeds() {
    final kcal = needs.withoutActivities;
    return kcal == null ? this : _copyWith(analysis: analysis.withNeeds(kcal));
  }

  /// Calories eaten above the goal on [day] that weren't burned that day.
  int overOn(DateTime day) => goal == null || !canBurn ? 0 : _worthIt(eatenOn(day) - goal! - extraBurnedOn(day));

  /// Calories eaten above the goal and not burned in the week of [day], from Monday up to that day.
  /// Days below the goal make up for others if food was logged, except for today, which isn't over.
  int overInWeekOf(DateTime day) {
    final goal = this.goal;
    if (goal == null || !canBurn) return 0;
    var over = 0;
    for (var weekday = DateTime.monday; weekday <= day.weekday; weekday++) {
      final date = DateTime(day.year, day.month, day.day - day.weekday + weekday);
      final eaten = eatenOn(date);
      final balance = eaten == 0 ? 0 : eaten - goal;
      over += (_isSameDay(date, now) ? max(0, balance) : balance) - extraBurnedOn(date);
    }
    return _worthIt(over);
  }

  /// What is still worth burning. On Mondays, that includes the whole last week. Calories burned
  /// today count for the days before once they made up for what was eaten today.
  late final List<({BurnPeriod period, int kcal})> toBurn = () {
    final goal = this.goal;
    if (goal == null || !canBurn) return const <({BurnPeriod period, int kcal})>[];
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final overToday = max(0, eatenToday - goal);
    final spare = max(0, extraBurnedToday - overToday);
    final periods = [
      (period: BurnPeriod.today, kcal: overOn(now)),
      (period: BurnPeriod.yesterday, kcal: _worthIt(overOn(yesterday) - spare)),
      if (now.weekday == DateTime.monday)
        (period: BurnPeriod.lastWeek, kcal: _worthIt(overInWeekOf(yesterday) - spare))
      else
        (period: BurnPeriod.thisWeek, kcal: overInWeekOf(now)),
    ];
    // a week with just one day over the goal is no news
    final amounts = {0};
    return [
      for (final entry in periods)
        if (amounts.add(entry.kcal)) entry,
    ];
  }();

  static int _worthIt(int over) => over < _margin ? 0 : over;

  /// Calories for [meal] on a day that goes as planned.
  int? plannedFor(MealTime meal) {
    final target = this.target;
    if (target == null || meals.isEmpty) return null;
    return _round(target * meal.kind.share / meals.fold(0, (sum, meal) => sum + meal.kind.share));
  }

  /// The meals that are still ahead today, with what is left divided over them.
  late final List<({MealTime meal, int kcal})> mealsLeft = () {
    final budget = this.budget, left = this.left;
    if (budget == null || left == null || left < _margin) return const <({MealTime meal, int kcal})>[];
    final minutes = now.hour * 60 + now.minute;
    var ahead = <MealTime>[];
    // two snacks a day can't be told apart
    final logged = {for (final food in foods) if (_isSameDay(food.day, now)) ?food.meal}
      ..removeWhere((kind) => meals.where((meal) => meal.kind == kind).length != 1);
    var plannedBefore = 0;
    for (final meal in meals) {
      final planned = plannedFor(meal)!;
      // the calories may have been logged without a meal, so it also counts as eaten when its time
      // is near and most of its calories were logged
      final isEaten = logged.contains(meal.kind) || meal.minutes <= minutes + 60 && eatenToday >= plannedBefore + planned / 2;
      if (!isEaten && meal.minutes > minutes - 60) ahead.add(meal);
      plannedBefore += planned;
    }
    if (ahead.isEmpty) ahead = [MealTime(left < budget * 0.2 ? MealKind.snack : MealKind.dinner, minutes)];
    final shares = ahead.fold(0, (sum, meal) => sum + meal.kind.share);
    return [
      for (final meal in ahead)
        (
          meal: meal,
          // when little was logged so far, the rest isn't meant for a single huge meal
          kcal: _round(min(left * meal.kind.share / shares, budget * meal.kind.share / 100 * 1.5)),
        ),
    ];
  }();

  static int _round(double kcal) => (kcal / 10).round() * 10;

  static bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}
