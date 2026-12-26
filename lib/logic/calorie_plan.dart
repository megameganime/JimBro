import 'dart:math';

import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/meal.dart';

/// Compares what was eaten with the goal, and divides what is left over the meals of the day.
class CaloriePlan {
  final BodyAnalysis analysis;

  /// Daily goal set by the user.
  final int? goal;

  /// All logged days, oldest first.
  final List<CalorieEntry> entries;

  /// The meals of a day, by time.
  final List<MealTime> meals;
  final DateTime now;

  CaloriePlan({
    required this.analysis,
    this.goal,
    this.entries = const [],
    this.meals = MealTime.recommended,
    required this.now,
  });

  /// Going over the goal by less than this isn't worth mentioning.
  static const _margin = 50;

  /// Calories to eat per day: the goal, or what is recommended without one.
  late final int? target = goal ?? analysis.recommendedCalories;

  late final int eatenToday = eatenOn(now);

  /// Calories left today, negative when more than the target was eaten.
  late final int? left = target == null ? null : target! - eatenToday;

  int eatenOn(DateTime day) => entries.where((entry) => _isSameDay(entry.date, day)).firstOrNull?.kcal ?? 0;

  /// False for people who are still growing or underweight. They shouldn't make up for
  /// eating more.
  late final bool canBurn = !analysis.isMinor && analysis.bmiCategory != 'Underweight';

  /// Calories eaten above the goal on [day].
  int overOn(DateTime day) => goal == null || !canBurn ? 0 : _worthIt(eatenOn(day) - goal!);

  /// Calories eaten above the goal in the week of [day], from Monday up to that day. Logged
  /// days below the goal make up for others. Today only does if [todayIsOver].
  int overInWeekOf(DateTime day, {bool todayIsOver = false}) {
    final goal = this.goal;
    if (goal == null || !canBurn) return 0;
    final last = DateTime(day.year, day.month, day.day);
    final monday = DateTime(day.year, day.month, day.day - (day.weekday - 1));
    var over = 0;
    for (final entry in entries) {
      final date = DateTime(entry.date.year, entry.date.month, entry.date.day);
      if (date.isBefore(monday) || date.isAfter(last)) continue;
      over += _isSameDay(date, now) && !todayIsOver ? max(0, entry.kcal - goal) : entry.kcal - goal;
    }
    return _worthIt(over);
  }

  static int _worthIt(int over) => over < _margin ? 0 : over;

  /// Calories for [meal] on a day that goes as planned.
  int? plannedFor(MealTime meal) {
    final target = this.target;
    if (target == null || meals.isEmpty) return null;
    return _round(target * meal.kind.share / meals.fold(0, (sum, meal) => sum + meal.kind.share));
  }

  /// The meals that are still ahead today, with what is left divided over them.
  late final List<({MealTime meal, int kcal})> mealsLeft = () {
    final target = this.target, left = this.left;
    if (target == null || left == null || left < _margin) return const <({MealTime meal, int kcal})>[];
    final minutes = now.hour * 60 + now.minute;
    var ahead = <MealTime>[];
    var plannedBefore = 0;
    for (final meal in meals) {
      final planned = plannedFor(meal)!;
      // there is no list of what was eaten, so a meal counts as eaten when its time is near and
      // most of its calories were logged
      final isEaten = meal.minutes <= minutes + 60 && eatenToday >= plannedBefore + planned / 2;
      if (!isEaten && meal.minutes > minutes - 60) ahead.add(meal);
      plannedBefore += planned;
    }
    if (ahead.isEmpty) ahead = [MealTime(left < target * 0.2 ? MealKind.snack : MealKind.dinner, minutes)];
    final shares = ahead.fold(0, (sum, meal) => sum + meal.kind.share);
    return [
      for (final meal in ahead)
        (
          meal: meal,
          // when little was logged so far, the rest isn't meant for a single huge meal
          kcal: _round(min(left * meal.kind.share / shares, target * meal.kind.share / 100 * 1.5)),
        ),
    ];
  }();

  static int _round(double kcal) => (kcal / 10).round() * 10;

  static bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}
