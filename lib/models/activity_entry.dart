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

  /// Whether the user entered [kcal], for example from a watch. Otherwise it's estimated.
  final bool isMeasured;

  /// The logged workout this stands for. When there is an [id] too, the user corrected the
  /// estimate.
  final String? workoutId;

  const ActivityEntry({
    this.id,
    required this.day,
    required this.activity,
    this.effort,
    required this.minutes,
    this.kcal,
    this.isMeasured = false,
    this.workoutId,
  });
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
