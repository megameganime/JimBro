import 'package:jim_bro/data/activities.dart';

/// An activity that another app on this device recorded.
class HealthSession {
  /// Of the record in Health Connect or Apple Health.
  final String id;
  final DateTime start, end;
  final Activity activity;

  /// What it is when [activity] doesn't say it exactly.
  final String? otherName;

  /// Null when the app doesn't know the calories.
  final int? kcal;

  /// Whether [kcal] includes what the body uses anyway.
  final bool includesRest;

  /// Null when they are unknown.
  final int? steps;

  /// The name of the app that recorded it.
  final String app;

  const HealthSession({
    required this.id,
    required this.start,
    required this.end,
    required this.activity,
    this.otherName,
    this.kcal,
    this.includesRest = false,
    this.steps,
    required this.app,
  });

  int get minutes => (end.difference(start).inSeconds / 60).round();
}
