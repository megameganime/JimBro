import 'dart:math';

import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/burn_rate.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/health_feature.dart';
import 'package:jim_bro/models/health_session.dart';
import 'package:jim_bro/models/measurement.dart';

/// Leaves out what a second app recorded at the same time.
List<HealthSession> withoutDuplicates(Iterable<HealthSession> sessions) {
  // the most useful first, always in the same order
  final sorted = sessions.where((session) => session.minutes > 0).toList()
    ..sort((a, b) {
      if ((a.kcal == null) != (b.kcal == null)) return a.kcal == null ? 1 : -1;
      final byLength = b.minutes.compareTo(a.minutes);
      return byLength != 0 ? byLength : a.id.compareTo(b.id);
    });
  final kept = <HealthSession>[];
  for (final session in sorted) {
    if (!kept.any((other) => _isSame(session, other))) kept.add(session);
  }
  return kept..sort((a, b) => a.start.compareTo(b.start));
}

/// Whether most of the shorter one happened during the other.
bool _isSame(HealthSession a, HealthSession b) {
  final start = a.start.isAfter(b.start) ? a.start : b.start;
  final end = a.end.isBefore(b.end) ? a.end : b.end;
  final shorter = min(a.end.difference(a.start).inSeconds, b.end.difference(b.start).inSeconds);
  return end.difference(start).inSeconds > shorter / 2;
}

/// The first of the [readings] on each day that make sense. Scales can save several a day, and the
/// first one is usually before breakfast.
Map<DateTime, ScaleReading> firstOfDays(ScaleValue kind, List<ScaleReading> readings) {
  final (min, max) = kind == ScaleValue.weight ? (20, 400) : (BodyMeasure.bodyFat.min, BodyMeasure.bodyFat.max);
  final days = <DateTime, ScaleReading>{};
  for (final reading in readings) {
    if (reading.value < min || reading.value > max) continue;
    final time = reading.time, day = DateTime(time.year, time.month, time.day), first = days[day];
    if (first == null || time.isBefore(first.time)) days[day] = reading;
  }
  return days;
}

/// Adds what other apps [measured] and the [steps] of each day to the activities [logged] in
/// JimBro, without counting anything twice. Sorted by day.
List<ActivityEntry> mergeActivities({
  required List<ActivityEntry> logged,
  required List<ActivityEntry> measured,
  required Map<DateTime, int> steps,
  required BurnRate burnRate,
}) {
  final days = <DateTime, ({List<ActivityEntry> logged, List<ActivityEntry> measured})>{
    for (final day in steps.keys) day: (logged: [], measured: []),
  };
  for (final entry in logged) {
    days.putIfAbsent(entry.day, () => (logged: [], measured: [])).logged.add(entry);
  }
  for (final entry in measured) {
    days.putIfAbsent(entry.day, () => (logged: [], measured: [])).measured.add(entry);
  }
  return [
    for (final day in days.keys.toList()..sort())
      ..._countSteps(_mergeDay(days[day]!.logged, days[day]!.measured, burnRate), steps[day], day, burnRate),
  ];
}

/// What the user logged comes before what was measured of the same activity.
List<ActivityEntry> _mergeDay(List<ActivityEntry> logged, List<ActivityEntry> measured, BurnRate burnRate) {
  final left = [...measured];
  ActivityEntry? take(bool Function(ActivityEntry) matches) {
    final index = left.indexWhere(matches);
    return index < 0 ? null : left.removeAt(index);
  }

  return [
    for (final entry in logged)
      if (entry.workoutId == null)
        _withSteps(entry, take((other) => _isSameActivity(entry, other))?.steps)
      else
        _mergeWorkout(entry, take((other) => other.activity.kind == ActivityKind.lifting), burnRate),
    ...left,
  ];
}

/// "Other" can be anything, so there the names have to match too.
bool _isSameActivity(ActivityEntry a, ActivityEntry b) =>
    a.activity == b.activity &&
    (a.activity != otherActivity || a.otherName != null && a.otherName?.toLowerCase() == b.otherName?.toLowerCase());

ActivityEntry _withSteps(ActivityEntry entry, int? steps) => ActivityEntry(
      id: entry.id,
      day: entry.day,
      activity: entry.activity,
      effort: entry.effort,
      minutes: entry.minutes,
      kcal: entry.kcal,
      isMeasured: entry.isMeasured,
      workoutId: entry.workoutId,
      otherName: entry.otherName,
      steps: steps,
    );

/// A workout with the time and calories that were [measured], unless the user corrected them.
ActivityEntry _mergeWorkout(ActivityEntry workout, ActivityEntry? measured, BurnRate burnRate) {
  if (measured == null || workout.id != null) return _withSteps(workout, measured?.steps);
  return ActivityEntry(
    day: workout.day,
    activity: workout.activity,
    effort: workout.effort,
    minutes: measured.minutes,
    kcal: measured.isMeasured ? measured.kcal : burnRate.kcal(workout.effort!, measured.minutes, workout.day)?.round(),
    isMeasured: measured.isMeasured,
    workoutId: workout.workoutId,
    app: measured.app,
    steps: measured.steps,
  );
}

/// Steps of a usual day in the last four weeks, or null when there are too few days to tell. It's
/// the middle one, so single days don't matter much. Today is left out because it isn't over.
int? findUsualSteps(List<ActivityEntry> activities, DateTime now) {
  final today = DateTime(now.year, now.month, now.day), first = DateTime(now.year, now.month, now.day - 28);
  final days = [
    for (final entry in activities.whereType<StepsEntry>())
      if (entry.total > 0 && entry.day.isBefore(today) && !entry.day.isBefore(first)) entry.walked,
  ]..sort();
  return days.length < 3 ? null : (days[(days.length - 1) ~/ 2] + days[days.length ~/ 2]) ~/ 2;
}

/// Walking at a normal pace: about 100 steps a minute, for three times the energy of resting.
/// https://pubmed.ncbi.nlm.nih.gov/29858465/
const _stepsPerMinute = 100;
const _normalPace = Effort(3, 'Normal pace');

/// Adds the [steps] of the day. Walks that another app recorded are part of them. Steps of other
/// activities are left out.
List<ActivityEntry> _countSteps(List<ActivityEntry> entries, int? steps, DateTime day, BurnRate burnRate) {
  if (steps == null) return entries;
  int stepsOf(ActivityEntry entry) => entry.steps ?? entry.minutes * entry.activity.stepsPerMinute;
  bool isWalk(ActivityEntry entry) => entry.healthId != null && entry.activity == walking;

  final walks = entries.where(isWalk), others = entries.where((entry) => !isWalk(entry));
  final walked = walks.fold(0, (sum, walk) => sum + stepsOf(walk));
  final int rest = max(0, steps - walked - others.fold(0, (sum, entry) => sum + stepsOf(entry)));
  final usual = burnRate.usualSteps;

  final int extraWalked = max(0, walked - max(0, usual - rest)), extraRest = max(0, rest - usual);
  final walksKcal = walks.fold(0, (sum, walk) => sum + (walk.kcal ?? 0));
  double? kcalOf(int steps) => burnRate.kcal(_normalPace, steps / _stepsPerMinute, day);
  final restKcal = kcalOf(rest);
  return [
    StepsEntry(
      day: day,
      total: steps,
      walked: walked + rest,
      minutes: (rest / _stepsPerMinute).round(),
      // null when only the weight is missing to know them
      kcal: walked + rest == 0 ? 0 : restKcal == null ? null : (walksKcal + restKcal).round(),
      extraKcal: ((walked == 0 ? 0 : walksKcal * extraWalked / walked) + (kcalOf(extraRest) ?? 0)).round(),
    ),
    for (final entry in entries)
      if (isWalk(entry))
        ActivityEntry(
          day: entry.day,
          activity: entry.activity,
          effort: entry.effort,
          minutes: entry.minutes,
          kcal: entry.kcal,
          isMeasured: entry.isMeasured,
          healthId: entry.healthId,
          app: entry.app,
          steps: entry.steps,
          isInSteps: true,
        )
      else
        entry,
  ];
}
