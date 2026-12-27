import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/data/dishes.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/logic/weight_trend.dart' show daysBetween;
import 'package:jim_bro/models/meal.dart';

/// What a reminder is about. Phones let the user mute each of these in their settings.
enum ReminderKind {
  weighIn('weigh_in', 'Weigh-in'),
  meal('meals', 'Meals'),
  training('training', 'Training'),
  burn('burn_calories', 'Burn calories'),
  measure('measurements', 'Measurements');

  const ReminderKind(this.id, this.label);

  final String id;
  final String label;
}

/// A notification at [time]. When it [repeats], it comes back every week.
class PlannedReminder {
  final ReminderKind kind;
  final DateTime time;
  final String title;
  final String body;
  final bool repeats;

  const PlannedReminder(this.kind, this.time, this.title, this.body, {this.repeats = false});
}

/// The reminders the user turned on. Times are in minutes after midnight, null when off.
class ReminderSettings {
  final int? weighIn;
  final bool meals;
  final int? burn;
  final int? training;
  final int? measure;

  const ReminderSettings({this.weighIn, this.meals = false, this.burn, this.training, this.measure});

  bool get isEmpty => weighIn == null && !meals && burn == null && training == null && measure == null;

  ReminderSettings withMeals(bool on) =>
      ReminderSettings(weighIn: weighIn, meals: on, burn: burn, training: training, measure: measure);

  /// The same with another time for [kind], or without it. Meals have their own times.
  ReminderSettings withTime(ReminderKind kind, int? minutes) => ReminderSettings(
        weighIn: kind == ReminderKind.weighIn ? minutes : weighIn,
        meals: meals,
        burn: kind == ReminderKind.burn ? minutes : burn,
        training: kind == ReminderKind.training ? minutes : training,
        measure: kind == ReminderKind.measure ? minutes : measure,
      );
}

/// All reminders for today and the [days] after it, sorted by time.
///
/// With [weekly], the days after today repeat every week, so they keep coming when the app isn't
/// opened. Today's can't: systems ignore the start date of something that repeats, so a reminder
/// that is skipped today would come anyway.
List<PlannedReminder> planReminders({
  required ReminderSettings settings,
  required CaloriePlan plan,
  required bool weighedToday,
  PlanOfTheDay? training,
  DateTime? lastMeasured,
  required int days,
  bool weekly = false,
}) {
  final now = plan.now;
  final reminders = <PlannedReminder>[];

  void add(ReminderKind kind, int daysAhead, int minutes, String title, String body, {bool canRepeat = true}) {
    final time = _at(now, daysAhead, minutes);
    if (!time.isAfter(now)) return;
    // next week's is planned once if repeating it would already start later today
    final startsToday = daysAhead == 7 && _at(now, 0, minutes).isAfter(now);
    final repeats = weekly && canRepeat && daysAhead > 0 && !startsToday;
    reminders.add(PlannedReminder(kind, time, title, body, repeats: repeats));
  }

  for (var day = 0; day <= days; day++) {
    if (settings.weighIn case final minutes? when day > 0 || !weighedToday) {
      add(ReminderKind.weighIn, day, minutes, 'Good morning!', 'Time for your weigh-in.');
    }
    if ((settings.training, training) case (final minutes?, final training?) when day > 0 || !training.isDone) {
      if (training.after(day) case final template?) {
        add(ReminderKind.training, day, minutes, 'Time to train', template.name);
      }
    }
    if (settings.meals) {
      for (final meal in plan.meals) {
        if (_describeMeal(plan, meal, day) case final body?) {
          add(ReminderKind.meal, day, meal.minutes, meal.kind == MealKind.snack ? 'Time for a snack' : 'Time for ${_inSentence(meal.kind.label)}', body);
        }
      }
    }
  }

  // The day after going over the goal, when the total is final. On Mondays it's about the week.
  if (settings.burn case final minutes?) {
    for (final daysAhead in [0, 1]) {
      final toBurn = plan.at(_at(now, daysAhead, minutes)).toBurn;
      final over = toBurn.where((entry) => entry.period == BurnPeriod.lastWeek).firstOrNull ??
          toBurn.where((entry) => entry.period == BurnPeriod.yesterday).firstOrNull;
      if (over == null) continue;
      add(
        ReminderKind.burn,
        daysAhead,
        minutes,
        '${over.kcal} kcal over your goal ${_inSentence(over.period.label)}',
        _describeBurning(plan, over.kcal),
        canRepeat: false,
      );
    }
  }
  // every four weeks after the last time
  if ((settings.measure, lastMeasured) case (final minutes?, final last?)) {
    final next = -daysBetween(last, now) % 28;
    for (final daysAhead in [if (daysBetween(last, now) > 0) next, next + 28]) {
      add(ReminderKind.measure, daysAhead, minutes, 'Time to measure', 'See what changed in four weeks.', canRepeat: false);
    }
  }
  reminders.sort((a, b) => a.time.compareTo(b.time));
  return weekly ? reminders.take(_maxPlanned).toList() : reminders;
}

/// iOS doesn't plan more notifications ahead.
const _maxPlanned = 64;

DateTime _at(DateTime now, int daysAhead, int minutes) =>
    DateTime(now.year, now.month, now.day + daysAhead, minutes ~/ 60, minutes % 60);

/// Null when [meal] was already eaten today, or when there is nothing left to eat.
String? _describeMeal(CaloriePlan plan, MealTime meal, int daysAhead) {
  int? kcal;
  if (daysAhead > 0) {
    kcal = plan.plannedFor(meal);
  } else if (plan.target != null) {
    kcal = plan.mealsLeft.where((left) => left.meal == meal).firstOrNull?.kcal;
    if (kcal == null) return null;
  }
  if (kcal == null) return 'Set a calorie goal to see how much to eat.';
  final dish = suggestDishes(meal.kind, kcal, _at(plan.now, daysAhead, 0), count: 1, choices: plan.choices).firstOrNull;
  return 'About $kcal kcal${dish == null ? '' : ', for example ${_inSentence(dish.name)}'}.';
}

String _describeBurning(CaloriePlan plan, int kcal) {
  final minutes = [
    for (final activity in [running, walking]) plan.analysis.burnRate.minutesFor(activity.usual!, kcal, plan.now),
  ];
  if (minutes case [final jogging?, final walking?]) {
    return '${formatSessions(jogging)} of jogging or ${formatSessions(walking)} of brisk walking burns that.';
  }
  return 'Log your weight to see how long it takes to burn that.';
}

String _inSentence(String name) => name.startsWith('Greek') ? name : name[0].toLowerCase() + name.substring(1);
