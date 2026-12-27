import 'package:jim_bro/data/activities.dart';

/// Something the user did on one day.
class ActivityEntry {
  /// Null until it is saved.
  final int? id;
  final DateTime day;
  final Activity activity;
  final Effort? effort;
  final int minutes;

  /// Calories burned on top of what the body uses anyway. Null when that can't be estimated
  /// because no weight was logged yet.
  final int? kcal;

  /// Whether [kcal] was entered by the user, for example from a watch, or measured by [app].
  /// Otherwise it's estimated.
  final bool isMeasured;

  /// The logged workout this stands for. When there is an [id] too, the user corrected the
  /// estimate.
  final String? workoutId;

  /// The record this comes from when another app measured it, and the name of that app.
  final String? healthId, app;

  /// What it is when [activity] doesn't say it exactly.
  final String? otherName;

  /// Steps made during it, or null when they are unknown.
  final int? steps;

  /// Whether its calories are already part of the [StepsEntry] of that day.
  final bool isInSteps;

  const ActivityEntry({
    this.id,
    required this.day,
    required this.activity,
    this.effort,
    required this.minutes,
    this.kcal,
    this.isMeasured = false,
    this.workoutId,
    this.healthId,
    this.app,
    this.otherName,
    this.steps,
    this.isInSteps = false,
  });

  String get name => otherName ?? activity.name;

  /// Calories to add up for the day.
  int get countedKcal => isInSteps ? 0 : kcal ?? 0;

  /// The part of [countedKcal] that daily life doesn't include yet, so it can be eaten on top.
  int get extraKcal => countedKcal;
}

/// All steps of a day.
class StepsEntry extends ActivityEntry {
  final int total;

  /// Those that weren't made during another activity, which counts itself.
  final int walked;

  /// Only for the steps that a usual day doesn't include.
  @override
  final int extraKcal;

  const StepsEntry({
    required super.day,
    required this.total,
    required this.walked,
    required super.minutes,
    required super.kcal,
    required this.extraKcal,
  }) : super(activity: walking);
}

/// Something the user does every week.
class TrainingEntry {
  /// Null until it is saved.
  final int? id;
  final Activity activity;
  final Effort effort;
  final int timesPerWeek;

  /// Of each time.
  final int minutes;

  const TrainingEntry({
    this.id,
    required this.activity,
    required this.effort,
    required this.timesPerWeek,
    required this.minutes,
  });
}
