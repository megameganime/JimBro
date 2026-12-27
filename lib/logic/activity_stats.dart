import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/models/activity_entry.dart';

/// What was done in a day or week, dated by its first day.
typedef ActivityPeriod = ({DateTime start, List<ActivityEntry> entries});

/// The last [count] days or weeks up to [now], oldest first, also those without activity. Weeks
/// start on Monday.
List<ActivityPeriod> groupActivities(List<ActivityEntry> entries, DateTime now, {required bool weekly, int count = 7}) {
  final days = weekly ? 7 : 1;
  final sinceStart = weekly ? now.weekday - 1 : 0;
  DateTime start(int periodsAgo) => DateTime(now.year, now.month, now.day - sinceStart - periodsAgo * days);
  return [
    for (var ago = count - 1; ago >= 0; ago--)
      (
        start: start(ago),
        entries: entries.where((entry) => !entry.day.isBefore(start(ago)) && entry.day.isBefore(start(ago - 1))).toList(),
      ),
  ];
}

({int minutes, int kcal}) totalOf(Iterable<ActivityEntry> entries, ActivityKind kind) {
  var minutes = 0, kcal = 0;
  for (final entry in entries.where((entry) => entry.activity.kind == kind)) {
    minutes += entry.minutes;
    kcal += entry.countedKcal;
  }
  return (minutes: minutes, kcal: kcal);
}

String formatDuration(int minutes) {
  final hours = minutes ~/ 60, rest = minutes % 60;
  return [if (hours > 0) '$hours h', if (rest > 0 || hours == 0) '$rest min'].join(' ');
}
