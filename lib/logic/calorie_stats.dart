import 'dart:math';

import 'package:jim_bro/models/calorie_entry.dart';

/// The last [count] logged days, oldest first. [entries] has to be sorted by date.
List<CalorieEntry> lastDays(List<CalorieEntry> entries, {int count = 7}) => entries.sublist(max(0, entries.length - count));

/// Average calories per logged day for each week, dated by its Monday, for the last [count]
/// weeks that have any, oldest first. Being an average, it compares to a daily goal.
List<CalorieEntry> weeklyAverages(List<CalorieEntry> entries, {int count = 7}) {
  final weeks = <DateTime, List<int>>{};
  for (final entry in entries) {
    final monday = DateTime(entry.date.year, entry.date.month, entry.date.day - (entry.date.weekday - 1));
    weeks.putIfAbsent(monday, () => []).add(entry.kcal);
  }
  return lastDays([
    for (final MapEntry(key: monday, value: days) in weeks.entries)
      CalorieEntry(monday, (days.reduce((a, b) => a + b) / days.length).round()),
  ], count: count);
}

/// Reads calories typed by the user, or returns null when [text] is not a whole number a
/// person could eat in a day.
int? tryParseCalories(String text) {
  final value = int.tryParse(text.trim());
  return value == null || value < 0 || value > 20000 ? null : value;
}
