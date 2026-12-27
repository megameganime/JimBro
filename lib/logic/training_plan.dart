import 'dart:math';

import 'package:jim_bro/models/workout_models.dart';

/// Which workouts the user wants to do: one for each weekday, or some that take turns on any day.
class TrainingPlan {
  final bool rotates;

  /// Monday first, null on rest days.
  final List<WorkoutTemplate?> week;
  final List<WorkoutTemplate> rotation;

  const TrainingPlan({
    this.rotates = false,
    this.week = const [null, null, null, null, null, null, null],
    this.rotation = const [],
  });

  bool get isEmpty => rotates ? rotation.isEmpty : week.nonNulls.isEmpty;

  TrainingPlan copyWith({bool? rotates, List<WorkoutTemplate?>? week, List<WorkoutTemplate>? rotation}) =>
      TrainingPlan(rotates: rotates ?? this.rotates, week: week ?? this.week, rotation: rotation ?? this.rotation);

  /// The next workout of the rotation after the [done] ones, whose template ids are sorted from
  /// new to old. Null when there is no rotation.
  WorkoutTemplate? nextAfter(List<String> done) {
    if (rotation.isEmpty) return null;
    var next = 0, longest = 0;
    for (var end = 0; end < rotation.length; end++) {
      // a workout can be in the rotation twice, so the ones before it have to fit too
      var length = 0;
      while (length < min(done.length, rotation.length) &&
          rotation[(end - length) % rotation.length].id == done[length]) {
        length++;
      }
      if (length > longest) {
        longest = length;
        next = (end + 1) % rotation.length;
      }
    }
    return rotation[next];
  }
}

/// What the [plan] says about today and the days after it.
class PlanOfTheDay {
  final TrainingPlan plan;
  final DateTime today;

  /// What to train today, or null on a rest day.
  final WorkoutTemplate? template;

  /// Today's workout from [template], once it was started.
  final WorkoutInstance? workout;

  /// The workout of the rotation after today's.
  final WorkoutTemplate? _nextInRotation;

  const PlanOfTheDay._(this.plan, this.today, this.template, this.workout, this._nextInRotation);

  /// [done] are the template ids of the workouts so far, from new to old, and [workouts] are the
  /// ones of today.
  factory PlanOfTheDay(TrainingPlan plan, DateTime today,
      {List<String> done = const [], List<WorkoutInstance> workouts = const []}) {
    final next = plan.nextAfter(done);
    WorkoutInstance? workoutFrom(WorkoutTemplate? template) =>
        workouts.where((workout) => workout.templateId == template?.id).lastOrNull;
    if (!plan.rotates) {
      final template = plan.week[today.weekday - 1];
      return PlanOfTheDay._(plan, today, template, template == null ? null : workoutFrom(template), null);
    }
    final trained = plan.rotation.where((template) => template.id == done.firstOrNull).firstOrNull;
    final workout = trained == null ? null : workoutFrom(trained);
    if (workout != null) return PlanOfTheDay._(plan, today, trained, workout, next);
    return PlanOfTheDay._(plan, today, next, null, next == null ? null : plan.nextAfter([next.id, ...done]));
  }

  bool get isDone => workout?.finished ?? false;

  /// What to train in [days] days, or null on a rest day. A rotation waits until its workout is done.
  WorkoutTemplate? after(int days) {
    if (plan.rotates) return isDone ? _nextInRotation : template;
    return plan.week[(today.weekday - 1 + days) % 7];
  }

  /// The workout after today's, and in how many days it is. A rotation doesn't know the day.
  ({WorkoutTemplate template, int? days})? get next {
    if (plan.rotates) return _nextInRotation == null ? null : (template: _nextInRotation, days: null);
    for (var days = 1; days <= 7; days++) {
      if (after(days) case final template?) return (template: template, days: days);
    }
    return null;
  }
}
