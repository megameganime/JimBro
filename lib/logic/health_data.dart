import 'dart:math';

import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/burn_rate.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/health_session.dart';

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

/// Walking at a normal pace: about 100 steps a minute, for three times the energy of resting.
/// https://pubmed.ncbi.nlm.nih.gov/29858465/
const _stepsPerMinute = 100;
const _normalPace = Effort(3, 'Normal pace');

/// Adds the [steps] of the day. Walks that another app recorded are part of them, so together they
/// only count for what is more than on a usual day. Steps of other activities are left out.
List<ActivityEntry> _countSteps(List<ActivityEntry> entries, int? steps, DateTime day, BurnRate burnRate) {
  if (steps == null) return entries;
  int stepsOf(ActivityEntry entry) => entry.steps ?? entry.minutes * entry.activity.stepsPerMinute;
  bool isWalk(ActivityEntry entry) => entry.healthId != null && entry.activity == walking;

  final walks = entries.where(isWalk), others = entries.where((entry) => !isWalk(entry));
  final walked = walks.fold(0, (sum, walk) => sum + stepsOf(walk));
  final rest = max(0, steps - walked - others.fold(0, (sum, entry) => sum + stepsOf(entry)));
  final usual = (burnRate.profile.dailyLife ?? DailyLife.someWalking).usualSteps;

  final extraWalked = max(0, walked - max(0, usual - rest)), extraRest = max(0, rest - usual);
  final walksKcal = walked == 0 ? 0.0 : walks.fold(0, (sum, walk) => sum + (walk.kcal ?? 0)) * extraWalked / walked;
  final restKcal = burnRate.kcal(_normalPace, extraRest / _stepsPerMinute, day);
  return [
    StepsEntry(
      day: day,
      total: steps,
      usual: usual,
      minutes: (extraRest / _stepsPerMinute).round(),
      // null when only the weight is missing to know them
      kcal: extraWalked + extraRest == 0 ? 0 : restKcal == null ? null : (walksKcal + restKcal).round(),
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
