import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/meal.dart';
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
    ],
    'INSERT INTO settings (id, dark_mode, use_lbs, weight_goal_kg) VALUES (1, 0, 1, 75.5)',
    if (version >= 3) 'UPDATE settings SET reminder_minutes = 450',
    "INSERT INTO weights VALUES ('2026-12-01', 82.4), ('2026-12-08', 81.3)",
    "INSERT INTO templates VALUES ('push', 'Push', '2026-12-01T10:00:00.000')",
    "INSERT INTO template_exercises (template_id, position, exercise_id, name) VALUES ('push', 0, 'bench', 'Bench')",
    "INSERT INTO workouts VALUES ('w', 'push', '2026-12-10', '2026-12-10T10:00:00.000', 1)",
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

  for (final version in [1, 2, 3]) {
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
      expect(workout.exercises.single.sets.single.weightKg, 82.5);

      // everything added since then works on the old data
      expect(await StorageService.getCustomExercises(), hasLength(version == 1 ? 0 : 1));
      expect(await StorageService.getAiFeatures(), isTrue);
      final reminders = await StorageService.getReminders();
      expect([reminders.weighIn, reminders.meals, reminders.burn], [version == 3 ? 450 : null, false, null]);
      expect(await StorageService.getMealTimes(), MealTime.recommended);
      await StorageService.saveMealTimes(const [MealTime(MealKind.lunch, 720)]);
      expect(await StorageService.getMealTimes(), const [MealTime(MealKind.lunch, 720)]);
      await StorageService.saveCustomExercise(const ExerciseInfo(id: 'new', name: 'New', muscle: 'Grip', isCustom: true));
      await StorageService.saveCalorieGoal(2200);
      await StorageService.saveCalories(CalorieEntry(DateTime(2026, 12, 10), 2000));
      await StorageService.saveProfile(const BodyProfile(heightCm: 180));
      expect((await StorageService.getProfile()).heightCm, 180);
      expect(await StorageService.getCalorieGoal(), 2200);
    });
  }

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
