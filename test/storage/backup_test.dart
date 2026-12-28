import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/backup.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/photo_database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/muscle_sets.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/data/foods.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/food.dart';
import 'package:jim_bro/models/food_entry.dart';
import 'package:jim_bro/models/health_feature.dart';
import 'package:jim_bro/models/home_card.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/measurement.dart';
import 'package:jim_bro/models/product.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

/// Puts something into every table.
Future<void> _fill() async {
  await savePushTemplate();
  await StorageService.saveTrainingPlan(TrainingPlan(rotates: true, rotation: await StorageService.getWorkoutTemplates()));
  await logWorkout(daysAgo(3), id: 'z', name: 'Straße "é", 💪', [anExercise('Bench', [aSet(82.5, 8, 30), aSet(80, 8)])]);
  await logWorkout(daysAgo(3), id: 'a', name: 'Second', [anExercise('Dips', [])], finished: true);
  await StorageService.saveRest('Bench', const Duration(minutes: 3));
  await StorageService.savePinnedNote('Bench', 'Seat on 4');
  await StorageService.setFavorite('lib-pull-up', true);
  await StorageService.upsertDatedWeight(WeightEntry(daysAgo(2), 80));
  await StorageService.saveCalories(CalorieEntry(daysAgo(2), 2100));
  await StorageService.saveLeftOut({FoodMark.nuts});
  await StorageService.hideDish('Almonds');
  await StorageService.saveOwnDish((id: null, meals: {MealKind.snack}, dish: const Dish('Toast', [Portion(Foods.bread, 32)])));
  await StorageService.saveFoods([FoodEntry(day: daysAgo(2), meal: MealKind.lunch, name: 'egg', grams: 50, kcal: 78, protein: 6.3)]);
  await StorageService.saveProduct(const Product(barcode: jarBarcode, name: 'Hazelnut spread', kcal: 539));
  await StorageService.saveProfile(BodyProfile(birthDate: DateTime(1998, 5, 4), gender: Gender.female, heightCm: 170));
  await StorageService.saveMeasurement(Measurement(daysAgo(4), const {BodyMeasure.waist: 70}));
  await StorageService.saveMealTimes(const [MealTime(MealKind.lunch, 720)]);
  await StorageService.saveCustomExercise(const ExerciseInfo(id: 'own', name: 'Farmer walk', muscle: 'Back', isCustom: true));
  await StorageService.saveActivity(ActivityEntry(day: daysAgo(1), activity: running, effort: running.usual, minutes: 30));
  await StorageService.saveTraining(TrainingEntry(activity: running, effort: running.usual!, timesPerWeek: 2, minutes: 30));
  await StorageService.setWeekOff(mondayOf(daysAgo(14)), true);
  await StorageService.deleteDatedWeight(daysAgo(20));
  await StorageService.saveSharedRecord(HealthFeature.shareWeights, SharedRecord(item: 'day', start: daysAgo(1), end: daysAgo(1), weightKg: 80), 'id');
  await StorageService.saveHealthData(steps: {dayBefore(1): 9000}, sessions: [aSession(cycling, days: 1, kcal: 200)]);
  await StorageService.setUnit(WeightUnit.lb);
  await StorageService.setDarkMode(false);
  await StorageService.saveHomeOrder(HomeCard.values.reversed.toList());
  await StorageService.saveReminders(const ReminderSettings(weighIn: 480, training: 1020));
}

Future<String> _exportAndClear() async {
  final backup = await StorageService.exportBackup();
  await StorageService.clearAll();
  return backup;
}

Future<void> _restore(String content) => StorageService.restoreBackup(StorageService.readBackup(content));

Matcher _fails(String message) =>
    throwsA(isA<BackupException>().having((error) => error.message, 'message', contains(message)));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(useEmptyApp);
  tearDown(() => AppDatabase.instance.close());

  test('contains every table, and nothing is lost', () async {
    await _fill();
    final backup = await StorageService.exportBackup();
    final tables = (jsonDecode(backup) as Map)['tables'] as Map;
    for (final table in AppDatabase.instance.allTables) {
      if ([AppDatabase.instance.previousData, AppDatabase.instance.backupState].contains(table)) continue;
      // a new table has to be filled above, so this test looks at it too
      expect(tables[table.actualTableName], isNotEmpty, reason: table.actualTableName);
    }

    // on another device
    AppDatabase.instance = AppDatabase(NativeDatabase.memory());
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(50), 99));
    await _restore(backup);
    expect(await StorageService.exportBackup(), backup);
    expect((await StorageService.getWeights()).single.weight, 80);
    final workouts = await StorageService.getWorkoutInstancesForDate(daysAgo(3));
    expect(workouts.map((workout) => workout.name), ['Straße "é", 💪', 'Second'], reason: 'in the same order');
    expect(await StorageService.getUnit(), WeightUnit.lb);
    // new entries still get their own ids
    await StorageService.saveActivity(ActivityEntry(day: daysAgo(0), activity: running, effort: running.usual, minutes: 20));
    await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(100, 5)])]);
  });

  test('says what is in it', () async {
    await _fill();
    final backup = StorageService.readBackup(await StorageService.exportBackup());
    expect([backup.workouts, backup.weights, backup.lastDay], [2, 1, dayBefore(1)]);
    expect(StorageService.readBackup(await _exportAndClear().then((_) => StorageService.exportBackup())).lastDay, isNull);
  });

  test('can be undone once', () async {
    await _fill();
    final mine = await _exportAndClear();
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 70));
    expect(await StorageService.getRestoreDate(), isNull);
    await _restore(mine);
    expect(await StorageService.getRestoreDate(), isNotNull);
    expect((jsonDecode(await StorageService.exportBackup()) as Map)['tables'], isNot(contains('previous_data')));
    await StorageService.undoRestore();
    expect((await StorageService.getWeights()).single.weight, 70);
    expect(await StorageService.getWorkoutTemplates(), isEmpty);
    expect(await StorageService.getRestoreDate(), isNull);
  });

  test('a file from the web app works, where whole numbers have no decimals', () async {
    await _fill();
    final backup = (await _exportAndClear()).replaceAllMapped(RegExp(r'(\d)\.0(?=[,}\]])'), (match) => match[1]!);
    expect(backup, contains('"weight_kg":80'));
    expect(backup, isNot(contains('"weight_kg":80.0')));
    await _restore(backup);
    expect((await StorageService.getWeights()).single.weight, 80.0);
  });

  test('a file without newer columns and tables gets their defaults', () async {
    await _fill();
    final json = jsonDecode(await _exportAndClear()) as Map;
    final tables = json['tables'] as Map;
    json['databaseVersion'] = AppDatabase.instance.schemaVersion - 1;
    tables.remove('exercise_options');
    for (final row in tables['settings'] as List) {
      (row as Map).remove('plan_rotates');
    }
    await _restore(jsonEncode(json));
    expect((await StorageService.getTrainingPlan()).rotates, isFalse);
    expect(await StorageService.getRest('Bench'), const Duration(minutes: 2));
  });

  test('measurements without a day count as measured today', () async {
    await _fill();
    final json = jsonDecode(await _exportAndClear()) as Map;
    final tables = json['tables'] as Map;
    json['databaseVersion'] = 11;
    tables.remove('measurements');
    ((tables['profiles'] as List).single as Map)['waist_cm'] = 81.5;
    await _restore(jsonEncode(json));
    expect((await StorageService.getProfile()).waistCm, 81.5);
    expect((await StorageService.getMeasurements()).single.day, dayBefore(0));
  });

  test('photos are only in the file when that is wanted, and never replace others', () async {
    final photos = PhotoDatabase.instance;
    final first = Uint8List.fromList([1, 2, 3]), second = Uint8List.fromList([4, 5]);
    await _fill();
    await photos.add(daysAgo(9), first);
    expect(await StorageService.exportBackup(), isNot(contains('"photos"')));
    final backup = await StorageService.exportBackup(withPhotos: true);
    expect(StorageService.readBackup(backup).photos, hasLength(1));
    await StorageService.clearAll();
    expect(await photos.list(), isEmpty);

    await photos.add(daysAgo(2), second);
    await _restore(backup);
    expect((await photos.list()).map((photo) => photo.day), [dayBefore(9), dayBefore(2)]);
    expect(await photos.read((await photos.list()).first.id), first);
    await _restore(backup);
    expect(await photos.list(), hasLength(2), reason: 'not twice');
    await photos.clear();
    await photos.add(daysAgo(2), second);
    await _restore(backup);
    await StorageService.undoRestore();
    expect((await photos.list()).single.day, dayBefore(2));

    final json = jsonDecode(backup) as Map;
    for (final damaged in [
      'photo',
      [1],
      [{'day': 'today', 'bytes': ''}],
      [{'day': '2026-12-01', 'bytes': '%'}],
    ]) {
      expect(() => StorageService.readBackup(jsonEncode({...json, 'photos': damaged})), _fails('damaged'), reason: '$damaged');
    }
  });

  test('other, newer and damaged files change nothing', () async {
    await _fill();
    final good = await StorageService.exportBackup();
    String change(void Function(Map<dynamic, dynamic> json, Map<dynamic, dynamic> tables) edit) {
      final json = jsonDecode(good) as Map;
      edit(json, json['tables'] as Map);
      return jsonEncode(json);
    }

    Map<dynamic, dynamic> first(Map<dynamic, dynamic> tables, String name) => (tables[name] as List).first as Map;

    for (final content in ['', 'hello', '[]', '{}', '{"format": "other"}', good.substring(0, good.length ~/ 2)]) {
      expect(() => StorageService.readBackup(content), _fails("isn't a JimBro backup"), reason: content);
    }
    expect(() => _restore(change((json, _) => json['databaseVersion'] = 999)), _fails('newer version'));
    expect(() => _restore(change((json, _) => json['version'] = 2)), _fails('newer version'));
    final damaged = {
      'no tables': change((json, _) => json.remove('tables')),
      'unknown table': change((_, tables) => tables['sqlite_master'] = []),
      'unknown column': change((_, tables) => first(tables, 'weights')['x") VALUES (1); --'] = 1),
      'nested value': change((_, tables) => first(tables, 'weights')['day'] = ['2026-12-01']),
      'missing value': change((_, tables) => first(tables, 'weights').remove('weight_kg')),
      'text as a number': change((_, tables) => first(tables, 'weights')['weight_kg'] = 'heavy'),
      'impossible day': change((_, tables) => first(tables, 'weights')['day'] = 'yesterday'),
      'impossible time': change((_, tables) => first(tables, 'workouts')['created_at'] = 'soon'),
      'sets without an exercise': change((_, tables) => tables['workout_exercises'] = []),
      'no settings': change((_, tables) => tables['settings'] = []),
      'the same day twice': change((_, tables) => (tables['weights'] as List).add(first(tables, 'weights'))),
    };
    for (final MapEntry(key: problem, value: content) in damaged.entries) {
      await expectLater(() async => _restore(content), _fails('damaged'), reason: problem);
      expect(await StorageService.exportBackup(), good, reason: problem);
      expect(await StorageService.getRestoreDate(), isNull, reason: problem);
    }
  });

  test('the tables for spreadsheets have a row for every set and weight', () async {
    await _fill();
    expect((await StorageService.getWorkoutTable()).first, ['Date', 'Workout', 'Exercise', 'Set', 'Reps', 'Weight (lb)', 'Seconds', 'Type']);
    expect((await StorageService.getWeightTable()).last.last, '176.4');
    await StorageService.setUnit(WeightUnit.kg);
    expect((await StorageService.getWorkoutTable()).skip(1).map((row) => row.sublist(1)), [
      ['Straße "é", 💪', 'Bench', 1, 8, '82.5', 30, null],
      ['Straße "é", 💪', 'Bench', 2, 8, '80.0', null, null],
    ]);
    expect((await StorageService.getWeightTable()).last, [StorageService.dayKey(daysAgo(2)), '80.0']);
  });
}
