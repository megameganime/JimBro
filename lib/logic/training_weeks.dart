import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/muscle_sets.dart' show mondayOf;
import 'package:jim_bro/models/activity_entry.dart';

/// What the user wants to do each week.
typedef TrainingGoal = ({Activity activity, int timesPerWeek, int minutes});

/// How much of the weekly training for one activity is done. Workouts are counted, everything
/// else is measured in minutes.
class TrainingProgress {
  final Activity activity;
  final int done, goal;
  final bool isCounted;

  const TrainingProgress({required this.activity, required this.done, required this.goal, required this.isCounted});

  bool get isReached => done >= goal;
  double get share => done / goal;
  String get text => isCounted ? '$done of $goal ${goal == 1 ? 'workout' : 'workouts'}' : '$done of $goal min';
}

/// Compares the training of each week with what was planned for it. Weeks start on Monday.
class TrainingWeeks {
  /// By the Monday from which on they were planned, also when nothing was.
  final Map<DateTime, List<TrainingGoal>> goals;

  /// The Mondays of weeks that don't count, because of a holiday or an illness.
  final Set<DateTime> weeksOff;

  /// What the user does in a usual week now.
  final List<TrainingEntry> training;
  final List<ActivityEntry> activities;
  final DateTime now;

  TrainingWeeks({required this.goals, required this.weeksOff, required this.training, required List<ActivityEntry> activities, required this.now})
      // steps of a whole day aren't training
      : activities = [for (final entry in activities) if (entry is! StepsEntry) entry];

  static const _comparedWeeks = 4;

  bool isOff(DateTime monday) => weeksOff.contains(monday);

  /// What was planned in the week of [monday]. Later changes don't matter.
  List<TrainingGoal> goalsFor(DateTime monday) {
    final since = goals.keys.where((from) => !from.isAfter(monday)).fold<DateTime?>(
        null, (latest, from) => latest == null || from.isAfter(latest) ? from : latest);
    return goals[since] ?? const [];
  }

  Iterable<ActivityEntry> _in(DateTime monday) {
    final next = mondayOf(monday, weeksAgo: -1);
    return activities.where((entry) => !entry.day.isBefore(monday) && entry.day.isBefore(next));
  }

  /// One for each planned activity, also when it is planned in several ways.
  List<TrainingProgress> progressIn(DateTime monday) {
    final planned = <String, List<TrainingGoal>>{};
    for (final goal in goalsFor(monday)) {
      (planned[goal.activity.id] ??= []).add(goal);
    }
    return [
      for (final same in planned.values)
        () {
          final activity = same.first.activity, isCounted = activity.kind == ActivityKind.lifting;
          final done = _in(monday).where((entry) => entry.activity.id == activity.id);
          return TrainingProgress(
            activity: activity,
            isCounted: isCounted,
            done: isCounted ? done.length : done.fold(0, (sum, entry) => sum + entry.minutes),
            goal: same.fold(0, (sum, goal) => sum + goal.timesPerWeek * (isCounted ? 1 : goal.minutes)),
          );
        }(),
    ];
  }

  bool _isReached(DateTime monday) {
    final progress = progressIn(monday);
    return progress.isNotEmpty && progress.every((activity) => activity.isReached);
  }

  /// Weeks in a row in which everything was done. This week counts once it is.
  late final int streak = () {
    final thisWeek = mondayOf(now);
    var weeks = !isOff(thisWeek) && _isReached(thisWeek) ? 1 : 0;
    for (var ago = 1;; ago++) {
      final monday = mondayOf(now, weeksAgo: ago);
      if (goalsFor(monday).isEmpty) return weeks;
      if (isOff(monday)) continue;
      if (!_isReached(monday)) return weeks;
      weeks++;
    }
  }();

  /// Trainings that were clearly different in the last four weeks, with what was done instead, or
  /// null when that was nothing.
  late final List<({TrainingEntry planned, TrainingEntry? done})> differences = () {
    final weeks = <DateTime>[];
    for (var ago = 1; weeks.length < _comparedWeeks; ago++) {
      final monday = mondayOf(now, weeksAgo: ago);
      if (goalsFor(monday).isEmpty) return const <({TrainingEntry planned, TrainingEntry? done})>[];
      if (!isOff(monday)) weeks.add(monday);
    }
    final differences = <({TrainingEntry planned, TrainingEntry? done})>[];
    for (final entry in training) {
      final activity = entry.activity;
      // nobody knows which of two runs was skipped
      if (training.where((other) => other.activity.id == activity.id).length > 1) continue;
      final wasPlanned = weeks.every((monday) => goalsFor(monday).any((goal) =>
          goal.activity.id == activity.id && goal.timesPerWeek == entry.timesPerWeek && goal.minutes == entry.minutes));
      if (!wasPlanned) continue;
      final done = [for (final monday in weeks) ..._in(monday).where((done) => done.activity.id == activity.id)];
      final times = done.length / weeks.length;
      final minutes = done.fold(0, (sum, entry) => sum + entry.minutes);
      final share = minutes / weeks.length / (entry.timesPerWeek * entry.minutes);
      final isDifferent = activity.kind == ActivityKind.lifting ? (times - entry.timesPerWeek).abs() >= 1 : share < 0.7 || share > 1.3;
      if (!isDifferent) continue;
      differences.add((
        planned: entry,
        done: times < 0.5
            ? null
            : TrainingEntry(
                id: entry.id,
                activity: activity,
                effort: entry.effort,
                timesPerWeek: times.round(),
                minutes: (minutes / weeks.length / times.round() / 5).round().clamp(1, 288) * 5,
              ),
      ));
    }
    return differences;
  }();

  /// Minutes of moderate activity in the week of [monday]. Vigorous activity counts twice.
  int moderateMinutesIn(DateTime monday) => _in(monday)
      .where((entry) => entry.activity.kind == ActivityKind.cardio && (entry.effort?.met ?? 3) >= 3)
      .fold(0, (sum, entry) => sum + entry.minutes * ((entry.effort?.met ?? 3) >= 6 ? 2 : 1));

  /// Minutes of any activity in the week of [monday].
  int minutesIn(DateTime monday) => _in(monday).fold(0, (sum, entry) => sum + entry.minutes);

  /// Days with strength training in the week of [monday].
  int strengthDaysIn(DateTime monday) =>
      {for (final entry in _in(monday)) if (entry.activity.kind == ActivityKind.lifting) DateTime(entry.day.year, entry.day.month, entry.day.day)}.length;
}
