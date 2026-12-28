import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/muscle_sets.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/data/foods.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/food.dart';
import 'package:jim_bro/models/food_entry.dart';
import 'package:jim_bro/models/home_card.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/measurement.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers.dart';

/// The database as version [version] of the app created it, with some data in it.
List<String> _oldDatabase(int version) {
  final target = version >= 2 ? ', "target" TEXT NULL' : '';
  return [
    'CREATE TABLE "settings" ("id" INTEGER NOT NULL DEFAULT 1, "dark_mode" INTEGER NOT NULL DEFAULT 1 CHECK ("dark_mode" IN (0, 1)), "use_lbs" INTEGER NOT NULL DEFAULT 0 CHECK ("use_lbs" IN (0, 1)), "weight_goal_kg" REAL NULL, PRIMARY KEY ("id"))',
    'CREATE TABLE "weights" ("day" TEXT NOT NULL, "weight_kg" REAL NOT NULL, PRIMARY KEY ("day"))',
    'CREATE TABLE "templates" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, "created_at" TEXT NOT NULL, PRIMARY KEY ("id"))',
    'CREATE TABLE "template_exercises" ("template_id" TEXT NOT NULL REFERENCES templates (id) ON DELETE CASCADE, "position" INTEGER NOT NULL, "exercise_id" TEXT NOT NULL, "name" TEXT NOT NULL$target, PRIMARY KEY ("template_id", "position"))',
    'CREATE TABLE "workouts" ("id" TEXT NOT NULL, "template_id" TEXT NULL, "day" TEXT NOT NULL, "created_at" TEXT NOT NULL, "finished" INTEGER NOT NULL DEFAULT 0 CHECK ("finished" IN (0, 1)), PRIMARY KEY ("id"))',
    'CREATE TABLE "workout_exercises" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "workout_id" TEXT NOT NULL REFERENCES workouts (id) ON DELETE CASCADE, "position" INTEGER NOT NULL, "exercise_id" TEXT NOT NULL, "name" TEXT NOT NULL, "created_at" TEXT NOT NULL$target, UNIQUE ("workout_id", "position"))',
    'CREATE TABLE "workout_sets" ("workout_exercise_id" INTEGER NOT NULL REFERENCES workout_exercises (id) ON DELETE CASCADE, "position" INTEGER NOT NULL, "weight_kg" REAL NOT NULL, "reps" INTEGER NOT NULL, "duration_seconds" INTEGER NULL, PRIMARY KEY ("workout_exercise_id", "position"))',
    'CREATE INDEX workouts_by_day ON workouts (day)',
    'CREATE INDEX workouts_by_template ON workouts (template_id, day)',
    if (version >= 2) ...[
      'CREATE TABLE "custom_exercises" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, "muscle" TEXT NOT NULL, "description" TEXT NOT NULL DEFAULT \'\', "video_url" TEXT NULL, PRIMARY KEY ("id"))',
      "INSERT INTO custom_exercises (id, name, muscle) VALUES ('own', 'Plate pinch', 'Grip')",
    ],
    if (version >= 3) ...[
      'CREATE TABLE "calories" ("day" TEXT NOT NULL, "kcal" INTEGER NOT NULL, PRIMARY KEY ("day"))',
      'CREATE TABLE "profiles" ("id" INTEGER NOT NULL DEFAULT 1, "birth_day" TEXT NULL, "gender" TEXT NULL, "height_cm" REAL NULL, "neck_cm" REAL NULL, "chest_cm" REAL NULL, "waist_cm" REAL NULL, "hips_cm" REAL NULL, "arm_cm" REAL NULL, "thigh_cm" REAL NULL, "body_fat_percent" REAL NULL, "activity" TEXT NULL, "training" TEXT NULL, PRIMARY KEY ("id"))',
      'ALTER TABLE "settings" ADD COLUMN "calorie_goal" INTEGER NULL',
      'ALTER TABLE "settings" ADD COLUMN "reminder_minutes" INTEGER NULL',
      'ALTER TABLE "settings" ADD COLUMN "ai_features" INTEGER NOT NULL DEFAULT 1 CHECK ("ai_features" IN (0, 1))',
      "INSERT INTO profiles (gender, height_cm, waist_cm, activity, training) VALUES ('male', 181, 88.5, 'low', 'advanced')",
    ],
    if (version >= 4) ...[
      'CREATE TABLE "meal_times" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "kind" TEXT NOT NULL, "minutes" INTEGER NOT NULL)',
      'ALTER TABLE "settings" ADD COLUMN "meal_reminders" INTEGER NOT NULL DEFAULT 0 CHECK ("meal_reminders" IN (0, 1))',
      'ALTER TABLE "settings" ADD COLUMN "burn_reminder_minutes" INTEGER NULL',
      "INSERT INTO meal_times (kind, minutes) VALUES ('dinner', 1200)",
    ],
    if (version >= 5) ...[
      'CREATE TABLE "activities" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "workout_id" TEXT NULL UNIQUE REFERENCES workouts (id) ON DELETE CASCADE, "day" TEXT NOT NULL, "activity" TEXT NOT NULL, "met" REAL NULL, "minutes" INTEGER NOT NULL, "kcal" INTEGER NULL)',
      'CREATE INDEX activities_by_day ON activities (day)',
      'CREATE TABLE "training_week" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "activity" TEXT NOT NULL, "met" REAL NOT NULL, "times_per_week" INTEGER NOT NULL, "minutes" INTEGER NOT NULL)',
      'ALTER TABLE "profiles" RENAME COLUMN "activity" TO "daily_life"',
      "UPDATE profiles SET daily_life = 'sitting'",
      "INSERT INTO activities (day, activity, minutes, kcal) VALUES ('2026-12-08', 'other', 90, 350)",
      "INSERT INTO training_week (activity, met, times_per_week, minutes) VALUES ('swimming', 5.8, 1, 60)",
    ],
    if (version >= 6) ...[
      'CREATE TABLE "steps" ("day" TEXT NOT NULL, "steps" INTEGER NOT NULL, PRIMARY KEY ("day"))',
      'CREATE TABLE "health_activities" ("id" TEXT NOT NULL, "day" TEXT NOT NULL, "activity" TEXT NOT NULL, "name" TEXT NULL, "minutes" INTEGER NOT NULL, "kcal" INTEGER NULL, "includes_rest" INTEGER NOT NULL CHECK ("includes_rest" IN (0, 1)), "steps" INTEGER NULL, "app" TEXT NOT NULL, "hidden" INTEGER NOT NULL DEFAULT 0 CHECK ("hidden" IN (0, 1)), PRIMARY KEY ("id"))',
      'ALTER TABLE "settings" ADD COLUMN "health_apps" INTEGER NOT NULL DEFAULT 0 CHECK ("health_apps" IN (0, 1))',
      'ALTER TABLE "activities" ADD COLUMN "name" TEXT NULL',
    ],
    if (version >= 7) ...[
      'ALTER TABLE "settings" ADD COLUMN "burn_goal" INTEGER NULL',
      'ALTER TABLE "settings" ADD COLUMN "burn_goal_weekly" INTEGER NOT NULL DEFAULT 0 CHECK ("burn_goal_weekly" IN (0, 1))',
    ],
    if (version >= 8) 'ALTER TABLE "settings" ADD COLUMN "home_order" TEXT NULL',
    if (version >= 9) 'ALTER TABLE "workouts" ADD COLUMN "name" TEXT NULL',
    if (version >= 10) ...[
      'ALTER TABLE "workouts" ADD COLUMN "trained_seconds" INTEGER NULL',
      'ALTER TABLE "workouts" ADD COLUMN "last_set_at" TEXT NULL',
      'CREATE TABLE "exercise_options" ("name" TEXT NOT NULL, "rest_seconds" INTEGER NULL, "weight_step_kg" REAL NULL, PRIMARY KEY ("name"))',
      'CREATE TABLE "planned_workouts" ("rotation" INTEGER NOT NULL CHECK ("rotation" IN (0, 1)), "position" INTEGER NOT NULL, "template_id" TEXT NOT NULL, PRIMARY KEY ("rotation", "position"))',
      'CREATE TABLE "previous_data" ("id" INTEGER NOT NULL DEFAULT 1, "saved_at" TEXT NOT NULL, "content" TEXT NOT NULL, PRIMARY KEY ("id"))',
      'ALTER TABLE "settings" ADD COLUMN "plan_rotates" INTEGER NOT NULL DEFAULT 0 CHECK ("plan_rotates" IN (0, 1))',
      'ALTER TABLE "settings" ADD COLUMN "training_reminder_minutes" INTEGER NULL',
    ],
    if (version >= 11) 'ALTER TABLE "settings" ADD COLUMN "update_check_day" TEXT NULL',
    'INSERT INTO settings (id, dark_mode, use_lbs, weight_goal_kg) VALUES (1, 0, 1, 75.5)',
    if (version >= 3) 'UPDATE settings SET reminder_minutes = 450',
    if (version >= 4) 'UPDATE settings SET burn_reminder_minutes = 600, meal_reminders = 1',
    "INSERT INTO weights VALUES ('2026-12-01', 82.4), ('2026-12-08', 81.3)",
    "INSERT INTO templates VALUES ('push', 'Push', '2026-12-01T10:00:00.000')",
    "INSERT INTO template_exercises (template_id, position, exercise_id, name) VALUES ('push', 0, 'bench', 'Bench')",
    "INSERT INTO workouts (id, template_id, day, created_at, finished) VALUES ('w', 'push', '2026-12-10', '2026-12-10T10:00:00.000', 1)",
    "INSERT INTO workouts (id, template_id, day, created_at, finished) VALUES ('w2', 'preset-upper-strength-1', '2026-11-10', '2026-11-10T10:00:00.000', 1)",
    "INSERT INTO workouts (id, template_id, day, created_at, finished) VALUES ('w3', 'deleted', '2026-11-10', '2026-11-10T11:00:00.000', 1)",
    "INSERT INTO workouts (id, template_id, day, created_at, finished) VALUES ('w4', NULL, '2026-11-10', '2026-11-10T12:00:00.000', 1)",
    if (version >= 9) "UPDATE workouts SET name = CASE id WHEN 'w' THEN 'Push' WHEN 'w2' THEN 'Upper (Strength) 1' END",
    "INSERT INTO workout_exercises (workout_id, position, exercise_id, name, created_at) VALUES ('w', 0, 'bench', 'Bench', '2026-12-10T10:00:00.000')",
    'INSERT INTO workout_sets VALUES (1, 0, 82.5, 6, NULL)',
    'PRAGMA user_version = $version',
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferences.setMockInitialValues({});
  });

  for (final version in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) {
    test('data from database version $version is kept', () async {
      AppDatabase.instance = AppDatabase(NativeDatabase.memory(setup: (db) => _oldDatabase(version).forEach(db.execute)));

      expect(await StorageService.getDarkMode(), isFalse);
      expect(await StorageService.getUnit(), WeightUnit.lb);
      expect(await StorageService.getWeightGoal(), 75.5);
      expect((await StorageService.getWeights()).map((entry) => entry.weight), [82.4, 81.3]);
      final template = (await StorageService.getWorkoutTemplates()).single;
      expect([template.name, ...template.exerciseNames, ...template.exerciseTargets], ['Push', 'Bench', null]);
      await StorageService.setUnit(WeightUnit.kg);
      final workout = (await StorageService.getWorkoutInstancesForDate(DateTime(2026, 12, 10))).single;
      expect(workout.finished, isTrue);
      expect(workout.name, 'Push');
      final older = await StorageService.getWorkoutInstancesForDate(DateTime(2026, 11, 10));
      expect(older.map((workout) => workout.name), ['Upper (Strength) 1', null, null]);
      expect(workout.exercises.single.sets.single.weightKg, 82.5);

      // everything added since then works on the old data
      expect(workout.bodyWeightKg, 81.3, reason: 'the last weight up to that day');
      expect(older.first.bodyWeightKg, 82.4, reason: 'the first one after it');
      if (version >= 2) expect((await StorageService.getCustomExercises()).single.kind, ExerciseKind.weight);
      expect([workout.note, workout.exercises.single.note, await StorageService.getPinnedNotes()], [null, null, isEmpty]);
      await StorageService.savePinnedNote('Bench', 'Seat on 4');
      expect((await StorageService.getExerciseLibrary()).owned, isEmpty);
      await StorageService.setFavorite('lib-pull-up', true);
      expect((await StorageService.getBarSetup(WeightUnit.kg)).bar, 20);
      await StorageService.saveEquipment({Equipment.cable});
      final library = await StorageService.getExerciseLibrary();
      expect([library.favorites, library.owned], [{'lib-pull-up'}, {Equipment.cable}]);
      expect([workout.exercises.single.superset, workout.exercises.single.sets.single.kind, ...template.exerciseSupersets], [false, null, false]);
      expect(await StorageService.getPinnedNotes(), {'bench': 'Seat on 4'});
      expect(await StorageService.wasUpdateChecked(), isFalse);
      await StorageService.saveUpdateCheck();
      expect(await StorageService.wasUpdateChecked(), isTrue);
      expect([workout.trainedSeconds, workout.lastSetAt], [null, null]);
      expect(await StorageService.getRest('Bench'), const Duration(minutes: 2));
      await StorageService.saveRest('Bench', const Duration(minutes: 3));
      expect((await StorageService.getTrainingPlan()).isEmpty, isTrue);
      await StorageService.saveTrainingPlan(TrainingPlan(rotates: true, rotation: [template]));
      expect((await StorageService.getPlanOfTheDay()).template?.name, 'Push');
      expect(await StorageService.getRest('bench'), const Duration(minutes: 3));
      expect(await StorageService.getCustomExercises(), hasLength(version == 1 ? 0 : 1));
      expect(await StorageService.getAiFeatures(), isTrue);
      expect(await StorageService.needsSetup(), isFalse);
      expect(await StorageService.getSolidCards(), isNull);
      final reminders = await StorageService.getReminders();
      expect([reminders.weighIn, reminders.meals, reminders.burn], [version >= 3 ? 450 : null, version >= 4, version >= 4 ? 600 : null]);
      expect(await StorageService.getMealTimes(), version >= 4 ? const [MealTime(MealKind.dinner, 1200)] : MealTime.recommended);
      final profile = await StorageService.getProfile();
      final measured = await StorageService.getMeasurements();
      if (version < 3) {
        expect(measured, isEmpty);
      } else {
        expect([DateUtils.isSameDay(measured.single.day, DateTime.now()), measured.single.values], [true, {BodyMeasure.waist: 88.5}]);
        expect((await StorageService.getProfile()).waistCm, 88.5);
      }
      expect([profile.gender, profile.heightCm, profile.dailyLife, profile.training],
          version >= 3 ? [Gender.male, 181, DailyLife.sitting, TrainingLevel.advanced] : [null, null, null, null]);
      await StorageService.saveMealTimes(const [MealTime(MealKind.lunch, 720)]);
      expect(await StorageService.getMealTimes(), const [MealTime(MealKind.lunch, 720)]);
      await StorageService.saveCustomExercise(const ExerciseInfo(id: 'new', name: 'New', muscle: 'Grip', isCustom: true));
      await StorageService.saveCalorieGoal(2200);
      await StorageService.saveCalories(CalorieEntry(DateTime(2026, 12, 10), 2000));
      await StorageService.saveProfile(const BodyProfile(heightCm: 180, dailyLife: DailyLife.standing));
      expect((await StorageService.getProfile()).dailyLife, DailyLife.standing);
      expect(await StorageService.getCalorieGoal(), 2200);
      await StorageService.saveTraining(TrainingEntry(activity: running, effort: running.usual!, timesPerWeek: 2, minutes: 30));
      await StorageService.saveActivity(ActivityEntry(day: DateTime(2026, 12, 9), activity: running, effort: running.usual, minutes: 30));
      await StorageService.saveActivity(ActivityEntry(
          day: DateTime(2026, 12, 9), activity: otherActivity, otherName: 'Golf', minutes: 90, kcal: 300, isMeasured: true));
      await StorageService.saveFoods([FoodEntry(day: DateTime(2026, 12, 10), name: 'egg', kcal: 78)]);
      expect((await StorageService.getCalories()).single.kcal, 2078, reason: 'on top of what was logged before');
      expect(await StorageService.getProteinGoal(), isNull);
      await StorageService.saveOwnDish((id: null, meals: {MealKind.snack}, dish: const Dish('Eggs', [Portion(Foods.egg, 100)])));
      await StorageService.hideDish('Popcorn');
      final choices = await StorageService.getMealChoices();
      expect([choices.leftOut, choices.hidden, choices.own.single.dish.kcal], [isEmpty, {'Popcorn'}, 155]);
      expect(await StorageService.getHomeOrder(), HomeCard.values);
      expect(await StorageService.getBurnGoal(), isNull);
      await StorageService.saveBurnGoal((kcal: 2000, weekly: true));
      expect(await StorageService.getBurnGoal(), (kcal: 2000, weekly: true));
      expect(await StorageService.getHealthApps(), isFalse);
      await StorageService.setHealthApps(true);
      await StorageService.saveHealthData(steps: {DateTime(2026, 12, 11): 9000}, sessions: [aSession(cycling, kcal: 200)]);
      final plan = await StorageService.getCaloriePlan();
      expect(
        plan.activities.map((entry) => entry.name),
        [if (version >= 5) 'Other', 'Running', 'Golf', 'Weight lifting', 'Walking', 'Cycling'],
        reason: 'the old workout counts too',
      );
      expect(plan.analysis.trainingWeek, hasLength(version >= 5 ? 2 : 1));
      final weeks = await StorageService.getTrainingWeeks(plan);
      expect(weeks.progressIn(mondayOf(plan.now)), hasLength(version >= 5 ? 2 : 1));
      expect(weeks.progressIn(mondayOf(plan.now, weeksAgo: 1)), isEmpty, reason: 'nobody knows what was planned then');
      await StorageService.setWeekOff(mondayOf(plan.now), true);
      expect((await StorageService.getTrainingWeeks(plan)).isOff(mondayOf(plan.now)), isTrue);
    });
  }

  Future<void> fill() async {
    await savePushTemplate();
    await logWorkout(DateTime(2026, 12, 10), name: 'My own name', [anExercise('Bench', [aSet(80, 8).copyWith(kind: SetKind.warmUp), aSet(100, 5)])]);
    await StorageService.saveProfile(const BodyProfile(heightCm: 180, dailyLife: DailyLife.standing));
    await StorageService.saveMeasurement(Measurement(DateTime(2026, 12, 1), const {BodyMeasure.waist: 88}));
    await StorageService.saveFoods([FoodEntry(day: DateTime(2026, 12, 10), name: 'egg', kcal: 78)]);
    await StorageService.savePinnedNote('Bench', 'Seat on 4');
    await StorageService.setSolidCards(true);
  }

  for (var version = 1; version < 13; version++) {
    test('a complete database that an app with database version $version opened still works', () async {
      final file = aDatabaseFile();
      useDatabase(file);
      await fill();
      await AppDatabase.reopen();
      useDatabase(file, setup: ['PRAGMA user_version = $version']);

      final workout = (await StorageService.getWorkoutInstancesForDate(DateTime(2026, 12, 10))).single;
      expect([workout.name, workout.exercises.single.sets.first.kind], ['My own name', SetKind.warmUp]);
      final profile = await StorageService.getProfile();
      expect([profile.heightCm, profile.dailyLife], [180, DailyLife.standing]);
      final measurement = (await StorageService.getMeasurements()).single;
      expect([measurement.day, measurement.values], [DateTime(2026, 12), {BodyMeasure.waist: 88}]);
      expect((await StorageService.getFoods()).single.name, 'egg');
      expect(await StorageService.getPinnedNotes(), {'bench': 'Seat on 4'});
      expect(await StorageService.getSolidCards(), isTrue);

      // and it stays repaired
      await AppDatabase.reopen();
      useDatabase(file);
      expect((await AppDatabase.instance.customSelect('PRAGMA user_version').getSingle()).data.values, [AppDatabase.instance.schemaVersion]);
      expect(await StorageService.getSolidCards(), isTrue);
    });
  }

  test('data from database version 12 is kept', () async {
    final file = aDatabaseFile();
    useDatabase(file);
    await fill();
    final before = await StorageService.getFingerprint();
    await AppDatabase.reopen();
    useDatabase(file, setup: ['DROP TABLE IF EXISTS backup_state', 'PRAGMA user_version = 12']);
    expect(await StorageService.getFingerprint(), before);
    expect((await StorageService.getBackupStatus()).reminds, isTrue);
    await StorageService.saveBackupFolder((location: '/backups', name: 'Backups'));
    await AppDatabase.reopen();
    useDatabase(file);
    expect((await StorageService.getBackupStatus()).folder?.name, 'Backups');
  });

  test('a database from a newer version is left exactly as it was', () async {
    final file = aDatabaseFile();
    useDatabase(file);
    await fill();
    await AppDatabase.reopen();
    final newer = AppDatabase.instance.schemaVersion + 1;
    useDatabase(file, setup: ['PRAGMA user_version = $newer']);
    await expectLater(StorageService.getDarkMode(), throwsStateError);
    await AppDatabase.reopen();

    final before = file.readAsBytesSync();
    useDatabase(file);
    await expectLater(StorageService.getDarkMode(), throwsStateError);
    await expectLater(StorageService.setDarkMode(false), throwsStateError);
    expect(AppDatabase.instance.isFromNewerApp, isTrue);
    await AppDatabase.reopen();
    expect(listEquals(file.readAsBytesSync(), before), isTrue);
    expect(file.parent.listSync(), hasLength(1), reason: 'nothing was left next to it');
  });

  test('the old activity levels only say something about daily life at both ends', () async {
    for (final (stored, expected) in [
      ('low', DailyLife.sitting),
      ('light', null),
      ('moderate', null),
      ('high', null),
      ('veryHigh', DailyLife.physicalWork),
    ]) {
      AppDatabase.instance = AppDatabase(NativeDatabase.memory(setup: (db) {
        _oldDatabase(4).forEach(db.execute);
        db.execute("UPDATE profiles SET activity = '$stored'");
      }));
      final profile = await StorageService.getProfile();
      expect([profile.dailyLife, profile.heightCm], [expected, 181], reason: stored);
    }
  });

  test('data from before the database is imported, unreadable entries are skipped', () async {
    final workout = WorkoutInstance(id: 'w', templateId: 'push', date: DateTime(2026, 9, 1), exercises: [
      anExercise('Bench', [aSet(80, 8)]),
    ]);
    SharedPreferences.setMockInitialValues({
      'isDarkMode': false,
      'useLbs': false,
      'weightGoal': 74.0,
      'datedWeights': ['2026-09-01T08:00:00.000,82.4', 'broken', '2026-09-02T08:00:00.000,81.9'],
      'workoutTemplates': [
        jsonEncode(WorkoutTemplate(id: 'push', name: 'Push', exerciseNames: ['Bench']).toJson()),
        '{broken',
      ],
      'workoutInstances_2026-09-01': [jsonEncode(workout.toJson())],
    });
    AppDatabase.instance = AppDatabase(NativeDatabase.memory());

    expect(await StorageService.getDarkMode(), isFalse);
    expect(await StorageService.getWeightGoal(), 74);
    expect((await StorageService.getWeights()).map((entry) => entry.weight), [82.4, 81.9]);
    expect((await StorageService.getWorkoutTemplates()).single.name, 'Push');
    expect((await StorageService.getWorkoutInstancesForDate(DateTime(2026, 9, 1))).single.exercises.single.sets.single.reps, 8);
  });
}
