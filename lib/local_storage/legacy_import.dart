import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Copies data saved by versions of the app that used shared preferences into the empty
/// [db] and creates the settings row. The old data is left in place and entries that
/// can't be read are skipped. Call inside a transaction.
Future<void> importLegacyData(AppDatabase db) async {
  final prefs = await SharedPreferences.getInstance();

  final weights = <WeightsCompanion>[];
  for (final line in prefs.getStringList('datedWeights') ?? <String>[]) {
    final parts = line.split(',');
    final date = DateTime.tryParse(parts.first);
    final weight = parts.length < 2 ? null : double.tryParse(parts[1]);
    if (date == null || weight == null) continue;
    weights.add(WeightsCompanion.insert(day: StorageService.dayKey(date), weightKg: weight));
  }

  final templates = _decode(prefs.getStringList('workoutTemplates'), WorkoutTemplate.fromJson);

  // one list per day, under 'workoutInstances_YYYY-MM-DD'
  final workoutKeys = prefs.getKeys().where((key) => key.startsWith('workoutInstances_')).toList()..sort();
  final workouts = [for (final key in workoutKeys) ..._decode(prefs.getStringList(key), WorkoutInstance.fromJson)];

  for (final weight in weights) {
    await db.into(db.weights).insertOnConflictUpdate(weight);
  }
  for (final template in templates) {
    await StorageService.writeTemplate(db, template);
  }
  for (final workout in workouts) {
    await StorageService.writeWorkout(db, workout);
  }
  await db.into(db.settings).insert(SettingsCompanion.insert(
        darkMode: Value.absentIfNull(prefs.getBool('isDarkMode')),
        useLbs: Value.absentIfNull(prefs.getBool('useLbs')),
        weightGoalKg: Value(prefs.getDouble('weightGoal')),
      ));
}

List<T> _decode<T>(List<String>? items, T Function(Map<String, dynamic>) fromJson) {
  final result = <T>[];
  for (final item in items ?? <String>[]) {
    try {
      result.add(fromJson(jsonDecode(item) as Map<String, dynamic>));
    } catch (_) {
      // unreadable entry
    }
  }
  return result;
}
