import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:jim_bro/data/preset_templates.dart';
import 'package:jim_bro/local_storage/database_file_web.dart' if (dart.library.io) 'package:jim_bro/local_storage/database_file_io.dart';
import 'package:jim_bro/local_storage/legacy_import.dart';
import 'package:jim_bro/models/exercise_info.dart' show Equipment, ExerciseKind;
import 'package:jim_bro/models/workout_models.dart' show SetKind;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

// Calendar days are stored as 'YYYY-MM-DD' text, so they sort by date and never
// shift when the time zone changes. All weights are stored in kilograms.

/// App settings, always exactly one row.
@DataClassName('SettingsRow')
class Settings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  BoolColumn get darkMode => boolean().withDefault(const Constant(true))();

  /// Whether the pages for new users were shown, or aren't needed.
  BoolColumn get setupDone => boolean().withDefault(const Constant(false))();

  /// Whether the cards are solid instead of glass. Null follows the device.
  BoolColumn get solidCards => boolean().nullable()();
  BoolColumn get useLbs => boolean().withDefault(const Constant(false))();
  RealColumn get weightGoalKg => real().nullable()();
  IntColumn get calorieGoal => integer().nullable()();
  // minutes after midnight, or null when the weigh-in reminder is off
  IntColumn get reminderMinutes => integer().nullable()();
  BoolColumn get aiFeatures => boolean().withDefault(const Constant(true))();
  BoolColumn get mealReminders => boolean().withDefault(const Constant(false))();
  // minutes after midnight, or null when the reminder to burn calories is off
  IntColumn get burnReminderMinutes => integer().nullable()();
  // whether steps and activities are read from other apps
  BoolColumn get healthApps => boolean().withDefault(const Constant(false))();
  // whether weights and body fat are read from other apps
  BoolColumn get healthWeight => boolean().withDefault(const Constant(false))();
  // the first day of what is shared with other apps, or null when it isn't
  TextColumn get shareWorkoutsFrom => text().nullable()();
  TextColumn get shareWeightsFrom => text().nullable()();
  // per day
  IntColumn get stepGoal => integer().nullable()();
  // calories to burn per day, or per week, or null without a goal
  IntColumn get burnGoal => integer().nullable()();
  BoolColumn get burnGoalWeekly => boolean().withDefault(const Constant(false))();
  // names of the cards on the home page, or null for the default order
  TextColumn get homeOrder => text().nullable()();
  // whether the planned workouts take turns instead of having a weekday
  BoolColumn get planRotates => boolean().withDefault(const Constant(false))();
  // minutes after midnight, or null when the reminder to train is off
  IntColumn get trainingReminderMinutes => integer().nullable()();
  // minutes after midnight, or null when the reminder to measure is off
  IntColumn get measureReminderMinutes => integer().nullable()();
  // the last day the app looked for a newer version of itself
  TextColumn get updateCheckDay => text().nullable()();
  // what the user can train with, separated by commas
  TextColumn get equipment => text().nullable()();
  // the bar and plates for each unit, see BarSetup
  TextColumn get platesKg => text().nullable()();
  TextColumn get platesLb => text().nullable()();
  // sets per muscle group and week to aim for, or null for the usual ones
  IntColumn get muscleSetsMin => integer().nullable()();
  IntColumn get muscleSetsMax => integer().nullable()();
  // grams per day, or null for the recommended ones
  IntColumn get proteinGoal => integer().nullable()();
  // what shouldn't be in suggested dishes, separated by commas
  TextColumn get leftOut => text().nullable()();
  // whether barcodes may be sent to Open Food Facts
  BoolColumn get productLookups => boolean().withDefault(const Constant(false))();
  // whether logged weights and calories say how much to eat, instead of a formula
  BoolColumn get measuredNeeds => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One body weight per day.
@DataClassName('WeightRow')
class Weights extends Table {
  TextColumn get day => text()();
  RealColumn get weightKg => real()();
  // the app that measured it, or null when the user typed it in
  TextColumn get app => text().nullable()();

  @override
  Set<Column> get primaryKey => {day};
}

/// Everything eaten, one row for each food. See also [Calories].
@DataClassName('FoodEntryRow')
class FoodEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get day => text()();
  // after midnight, or null when it was logged on another day
  IntColumn get minutes => integer().nullable()();
  TextColumn get meal => text().nullable()();
  // null when only the calories are known
  TextColumn get name => text().nullable()();
  RealColumn get grams => real().nullable()();
  IntColumn get kcal => integer()();
  RealColumn get protein => real().nullable()();
}

/// Packaged food the user scanned.
@DataClassName('ProductRow')
class FoodProducts extends Table {
  TextColumn get barcode => text()();
  TextColumn get name => text()();
  // per 100 g
  RealColumn get kcal => real().nullable()();
  RealColumn get protein => real().nullable()();
  RealColumn get servingGrams => real().nullable()();
  // whether it comes from Open Food Facts
  BoolColumn get lookedUp => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {barcode};
}

/// Dishes that shouldn't be suggested anymore.
@DataClassName('HiddenDishRow')
class HiddenDishes extends Table {
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {name};
}

/// Dishes the user added.
@DataClassName('OwnDishRow')
class OwnDishes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  // the kinds, separated by commas
  TextColumn get meals => text()();
}

@DataClassName('OwnDishFoodRow')
class OwnDishFoods extends Table {
  IntColumn get dishId => integer().references(OwnDishes, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  // the name of a food in the app
  TextColumn get food => text()();
  RealColumn get grams => real()();

  @override
  Set<Column> get primaryKey => {dishId, position};
}

/// Calories of days that were logged as a single number, before there were [FoodEntries]. Both are
/// added up.
@DataClassName('CaloriesRow')
class Calories extends Table {
  TextColumn get day => text()();
  IntColumn get kcal => integer()();

  @override
  Set<Column> get primaryKey => {day};
}

/// The user's own meal schedule, empty while they use the recommended one.
@DataClassName('MealTimeRow')
class MealTimes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();
  // after midnight
  IntColumn get minutes => integer()();
}

/// What was measured on a day. Lengths are in centimetres.
@DataClassName('MeasurementRow')
class Measurements extends Table {
  TextColumn get day => text()();
  RealColumn get neckCm => real().nullable()();
  RealColumn get chestCm => real().nullable()();
  RealColumn get waistCm => real().nullable()();
  RealColumn get hipsCm => real().nullable()();
  RealColumn get armCm => real().nullable()();
  RealColumn get thighCm => real().nullable()();
  RealColumn get bodyFatPercent => real().nullable()();

  @override
  Set<Column> get primaryKey => {day};
}

/// What the user told about their body, at most one row. Lengths are in centimetres.
@DataClassName('ProfileRow')
class Profiles extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get birthDay => text().nullable()();
  TextColumn get gender => text().nullable()();
  RealColumn get heightCm => real().nullable()();
  // only filled in backups from before there were Measurements, see dateMeasurements
  RealColumn get neckCm => real().nullable()();
  RealColumn get chestCm => real().nullable()();
  RealColumn get waistCm => real().nullable()();
  RealColumn get hipsCm => real().nullable()();
  RealColumn get armCm => real().nullable()();
  RealColumn get thighCm => real().nullable()();
  RealColumn get bodyFatPercent => real().nullable()();
  TextColumn get dailyLife => text().nullable()();
  TextColumn get training => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TemplateRow')
class Templates extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TemplateExerciseRow')
class TemplateExercises extends Table {
  TextColumn get templateId => text().references(Templates, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get exerciseId => text()();
  TextColumn get name => text()();
  TextColumn get target => text().nullable()();
  // whether it's done in turns with the next one
  BoolColumn get superset => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {templateId, position};
}

/// Exercises the user added to the library.
@DataClassName('CustomExerciseRow')
class CustomExercises extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get muscle => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get videoUrl => text().nullable()();
  TextColumn get equipment => textEnum<Equipment>().nullable()();
  TextColumn get kind => textEnum<ExerciseKind>().withDefault(const Constant('weight'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Exercises the user marked with a star. The built-in ones aren't in the database.
@DataClassName('FavoriteRow')
class FavoriteExercises extends Table {
  TextColumn get exerciseId => text()();

  @override
  Set<Column> get primaryKey => {exerciseId};
}

@DataClassName('WorkoutRow')
@TableIndex(name: 'workouts_by_day', columns: {#day})
@TableIndex(name: 'workouts_by_template', columns: {#templateId, #day})
class Workouts extends Table {
  TextColumn get id => text()();
  // not a foreign key: logged workouts outlive the template they were made from
  TextColumn get templateId => text().nullable()();
  // of the template at that time, or the user's own
  TextColumn get name => text().nullable()();
  TextColumn get day => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get finished => boolean().withDefault(const Constant(false))();
  // how long it took up to the last set, or null when it wasn't logged while training
  IntColumn get trainedSeconds => integer().nullable()();
  DateTimeColumn get lastSetAt => dateTime().nullable()();
  TextColumn get note => text().nullable()();
  // of the user at that time
  RealColumn get bodyWeightKg => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WorkoutExerciseRow')
class WorkoutExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get workoutId => text().references(Workouts, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  // shared by the same exercise across all workouts of a template
  TextColumn get exerciseId => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get target => text().nullable()();
  TextColumn get note => text().nullable()();
  // whether it's done in turns with the next one
  BoolColumn get superset => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {workoutId, position},
      ];
}

/// The training plan: a template per weekday, and the ones that take turns.
@DataClassName('PlannedWorkoutRow')
class PlannedWorkouts extends Table {
  BoolColumn get rotation => boolean()();
  // 0 is Monday, or the first one of the rotation
  IntColumn get position => integer()();
  // not a foreign key: the built-in templates aren't in the database
  TextColumn get templateId => text()();

  @override
  Set<Column> get primaryKey => {rotation, position};
}

/// Everything that was in the app before a backup was restored, at most one row.
@DataClassName('PreviousDataRow')
class PreviousData extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  DateTimeColumn get savedAt => dateTime()();
  TextColumn get content => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// What is known about the backups of this device, at most one row. It stays out of them, because
/// another device has other folders.
@DataClassName('BackupStateRow')
class BackupState extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  // the last one of any kind, and a fingerprint of what the user had entered by then
  DateTimeColumn get savedAt => dateTime().nullable()();
  TextColumn get content => text().nullable()();
  // where one is saved every week: a path, or a URI on Android
  TextColumn get folder => text().nullable()();
  TextColumn get folderName => text().nullable()();
  // part of the names of its files, because other devices may use the same folder
  TextColumn get tag => text().nullable()();
  DateTimeColumn get folderSavedAt => dateTime().nullable()();
  TextColumn get folderContent => text().nullable()();
  // whether the last try didn't work
  BoolColumn get failed => boolean().withDefault(const Constant(false))();
  BoolColumn get reminds => boolean().withDefault(const Constant(true))();
  DateTimeColumn get remindedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// What the user changed for an exercise, by its name in lower case.
@DataClassName('ExerciseOptionsRow')
class ExerciseOptions extends Table {
  TextColumn get name => text()();
  IntColumn get restSeconds => integer().nullable()();
  // how much weight to add at a time, or null for the usual step of the unit
  RealColumn get weightStepKg => real().nullable()();
  // shown every time, for the settings of a machine
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {name};
}

@DataClassName('WorkoutSetRow')
class WorkoutSets extends Table {
  IntColumn get workoutExerciseId => integer().references(WorkoutExercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  RealColumn get weightKg => real()();
  IntColumn get reps => integer()();
  IntColumn get durationSeconds => integer().nullable()();
  // null when it was logged before sets had a kind
  TextColumn get kind => textEnum<SetKind>().nullable()();
  // how many more reps would have been possible
  IntColumn get repsLeft => integer().nullable()();

  @override
  Set<Column> get primaryKey => {workoutExerciseId, position};
}

/// Activities the user logged. One with a [workoutId] replaces the estimate for that workout.
@DataClassName('ActivityRow')
@TableIndex(name: 'activities_by_day', columns: {#day})
class Activities extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get workoutId => text().nullable().unique().references(Workouts, #id, onDelete: KeyAction.cascade)();
  TextColumn get day => text()();
  TextColumn get activity => text()();
  // what it was when the activity is "other"
  TextColumn get name => text().nullable()();
  // how hard it was, or null when only the calories are known
  RealColumn get met => real().nullable()();
  IntColumn get minutes => integer()();
  // null when they are estimated
  IntColumn get kcal => integer().nullable()();
}

/// Steps per day, counted by other apps on this device.
@DataClassName('StepsRow')
class Steps extends Table {
  TextColumn get day => text()();
  IntColumn get steps => integer()();

  @override
  Set<Column> get primaryKey => {day};
}

/// Activities that other apps on this device recorded.
@DataClassName('HealthActivityRow')
class HealthActivities extends Table {
  // of the record in Health Connect or Apple Health
  TextColumn get id => text()();
  TextColumn get day => text()();
  TextColumn get activity => text()();
  // what it is when the activity doesn't say it exactly
  TextColumn get name => text().nullable()();
  IntColumn get minutes => integer()();
  // null when the app doesn't know them
  IntColumn get kcal => integer().nullable()();
  // whether the calories include what the body uses anyway
  BoolColumn get includesRest => boolean()();
  IntColumn get steps => integer().nullable()();
  TextColumn get app => text()();
  // removed by the user
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// What the user deleted, so it isn't read from other apps again.
@DataClassName('DeletedScaleDayRow')
class DeletedScaleDays extends Table {
  TextColumn get day => text()();
  // see ScaleValue
  TextColumn get kind => text()();

  @override
  Set<Column> get primaryKey => {day, kind};
}

/// What was shared with other apps, to change or remove it there too.
@DataClassName('SharedRecordRow')
class SharedRecords extends Table {
  // see HealthFeature
  TextColumn get kind => text()();
  // the id of the workout, or the day of the weight
  TextColumn get item => text()();
  // of the record in Health Connect or Apple Health
  TextColumn get recordId => text()();
  // everything that was shared, to notice changes
  TextColumn get content => text()();

  @override
  Set<Column> get primaryKey => {kind, item};
}

/// What the user does in a usual week.
@DataClassName('TrainingRow')
class TrainingWeek extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get activity => text()();
  RealColumn get met => real()();
  IntColumn get timesPerWeek => integer()();
  IntColumn get minutes => integer()();
}

/// What was planned for each week, from the week on in which that changed. A week without an
/// activity has a single row that says so.
@DataClassName('TrainingGoalRow')
class TrainingGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  // its Monday
  TextColumn get week => text()();
  TextColumn get activity => text().nullable()();
  IntColumn get timesPerWeek => integer().withDefault(const Constant(0))();
  IntColumn get minutes => integer().withDefault(const Constant(0))();
}

/// Weeks without training because of a holiday or an illness.
@DataClassName('WeekOffRow')
class WeeksOff extends Table {
  // its Monday
  TextColumn get week => text()();

  @override
  Set<Column> get primaryKey => {week};
}

@DriftDatabase(tables: [
  Settings,
  Weights,
  Templates,
  TemplateExercises,
  Workouts,
  WorkoutExercises,
  WorkoutSets,
  CustomExercises,
  Calories,
  FoodEntries,
  FoodProducts,
  HiddenDishes,
  OwnDishes,
  OwnDishFoods,
  Profiles,
  Measurements,
  MealTimes,
  Activities,
  TrainingWeek,
  TrainingGoals,
  WeeksOff,
  Steps,
  HealthActivities,
  DeletedScaleDays,
  SharedRecords,
  ExerciseOptions,
  PlannedWorkouts,
  PreviousData,
  BackupState,
  FavoriteExercises,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? openAppDatabase('jim_bro'));

  /// Opens a separate database, so tests on a real device leave the user's data alone.
  AppDatabase.named(String name) : super(openAppDatabase(name));

  static AppDatabase? _instance;

  /// Opens the database of the app. Tests replace it.
  static AppDatabase Function() open = AppDatabase.new;

  /// The database used by the whole app, opened on first use.
  static AppDatabase get instance => _instance ??= open();

  /// Replaces the shared database, for example with an in-memory one.
  static set instance(AppDatabase database) => _instance = database;

  /// Opens the file again on next use. A database that couldn't be opened never tries it again.
  static Future<void> reopen() async {
    final old = _instance;
    _instance = null;
    try {
      await old?.close();
    } catch (error) {
      debugPrint('Database not closed: $error');
    }
  }

  /// Reads the file of the app's database as it is, also when it can't be opened. Null when there is
  /// none. Tests replace it.
  static Future<Uint8List?> Function() readFile = () => readDatabaseFile('jim_bro');

  /// Whether a newer version of the app saved the data. This one can't open it.
  bool isFromNewerApp = false;

  @override
  int get schemaVersion => 13;

  // keeps sub-second precision
  @override
  DriftDatabaseOptions get options => const DriftDatabaseOptions(storeDateTimeAsText: true);

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await _enforceForeignKeys();
          // All or nothing, version number included: if the first launch is interrupted,
          // the next one starts over.
          await transaction(() async {
            await m.createAll();
            await importLegacyData(this);
            await customStatement('PRAGMA user_version = $schemaVersion');
          });
        },
        onUpgrade: (m, from, to) {
          if (from > to) {
            // nothing may be written, not even the version number
            isFromNewerApp = true;
            throw StateError('The database has version $from, but this app only knows $to.');
          }
          return _upgrade(m, from);
        },
        beforeOpen: (details) => _enforceForeignKeys(),
      );

  /// Up to 1.3.0, the app wrote its own, lower version number into newer databases. So everything
  /// may be there already, and only what is missing is added.
  Future<void> _upgrade(Migrator m, int from) => transaction(() async {
        Future<bool> has(TableInfo table, String column) async => (await customSelect(
              'SELECT 1 FROM pragma_table_info(?) WHERE name = ?',
              variables: [Variable(table.actualTableName), Variable(column)],
            ).get())
                .isNotEmpty;
        // returns whether the column was missing
        Future<bool> add(TableInfo table, GeneratedColumn column) async {
          if (await has(table, column.name)) return false;
          await m.addColumn(table, column);
          return true;
        }

        if (from < 2) {
          await m.createTable(customExercises);
          await add(templateExercises, templateExercises.target);
          await add(workoutExercises, workoutExercises.target);
        }
        if (from < 3) {
          await m.createTable(calories);
          await m.createTable(profiles);
          await add(settings, settings.calorieGoal);
          await add(settings, settings.reminderMinutes);
          await add(settings, settings.aiFeatures);
        }
        if (from < 4) {
          await m.createTable(mealTimes);
          await add(settings, settings.mealReminders);
          await add(settings, settings.burnReminderMinutes);
        }
        if (from < 5) {
          await m.createTable(activities);
          await customStatement('CREATE INDEX IF NOT EXISTS activities_by_day ON activities (day)');
          await m.createTable(trainingWeek);
          // was about daily life and training together
          if (await has(profiles, 'activity')) {
            await m.renameColumn(profiles, 'activity', profiles.dailyLife);
            await customStatement("UPDATE profiles SET daily_life = CASE daily_life "
                "WHEN 'low' THEN 'sitting' WHEN 'veryHigh' THEN 'physicalWork' END");
          }
        }
        if (from < 6) {
          await m.createTable(steps);
          await m.createTable(healthActivities);
          await add(settings, settings.healthApps);
          await add(activities, activities.name);
        }
        if (from < 7) {
          await add(settings, settings.burnGoal);
          await add(settings, settings.burnGoalWeekly);
        }
        if (from < 8) await add(settings, settings.homeOrder);
        if (from < 9) {
          if (await add(workouts, workouts.name)) {
            await customStatement(
                'UPDATE workouts SET name = (SELECT name FROM templates WHERE templates.id = workouts.template_id)');
            for (final template in presetTemplates) {
              await customStatement('UPDATE workouts SET name = ? WHERE template_id = ?', [template.name, template.id]);
            }
          }
        }
        if (from < 10) {
          await add(workouts, workouts.trainedSeconds);
          await add(workouts, workouts.lastSetAt);
          await m.createTable(exerciseOptions);
          await m.createTable(plannedWorkouts);
          await m.createTable(previousData);
          await add(settings, settings.planRotates);
          await add(settings, settings.trainingReminderMinutes);
        }
        if (from < 11) await add(settings, settings.updateCheckDay);
        if (from < 12) {
          await m.createTable(favoriteExercises);
          await m.createTable(trainingGoals);
          await m.createTable(foodEntries);
          await m.createTable(foodProducts);
          await m.createTable(deletedScaleDays);
          await m.createTable(sharedRecords);
          await m.createTable(measurements);
          await dateMeasurements();
          await m.createTable(hiddenDishes);
          await m.createTable(ownDishes);
          await m.createTable(ownDishFoods);
          await m.createTable(weeksOff);
          await add(settings, settings.solidCards);
          // whoever has an older version knows the app
          if (await add(settings, settings.setupDone)) await customStatement('UPDATE settings SET setup_done = 1');
          await add(settings, settings.equipment);
          await add(settings, settings.platesKg);
          await add(settings, settings.platesLb);
          await add(settings, settings.muscleSetsMin);
          await add(settings, settings.muscleSetsMax);
          await add(settings, settings.measuredNeeds);
          await add(settings, settings.proteinGoal);
          await add(settings, settings.leftOut);
          await add(settings, settings.productLookups);
          await add(settings, settings.healthWeight);
          await add(settings, settings.shareWorkoutsFrom);
          await add(settings, settings.shareWeightsFrom);
          await add(settings, settings.stepGoal);
          await add(weights, weights.app);
          await add(settings, settings.measureReminderMinutes);
          await add(customExercises, customExercises.equipment);
          await add(customExercises, customExercises.kind);
          await add(workouts, workouts.bodyWeightKg);
          await add(workouts, workouts.note);
          await add(workoutExercises, workoutExercises.note);
          await add(workoutExercises, workoutExercises.superset);
          await add(templateExercises, templateExercises.superset);
          await add(workoutSets, workoutSets.kind);
          await add(workoutSets, workoutSets.repsLeft);
          await add(exerciseOptions, exerciseOptions.note);
        }
        if (from < 13) await m.createTable(backupState);
        await customStatement('PRAGMA user_version = $schemaVersion');
      });

  Future<void> _enforceForeignKeys() => customStatement('PRAGMA foreign_keys = ON');

  /// Moves measurements that were saved without a day to today.
  Future<void> dateMeasurements() async {
    const columns = 'neck_cm, chest_cm, waist_cm, hips_cm, arm_cm, thigh_cm, body_fat_percent';
    final now = DateTime.now();
    final today = '${now.year}-${'${now.month}'.padLeft(2, '0')}-${'${now.day}'.padLeft(2, '0')}';
    await customStatement(
      'INSERT OR IGNORE INTO measurements (day, $columns) SELECT ?, $columns FROM profiles WHERE coalesce($columns) IS NOT NULL',
      [today],
    );
    await customStatement('UPDATE profiles SET ${columns.replaceAll(',', ' = NULL,')} = NULL');
  }

  /// Deletes everything and restores the default settings.
  Future<void> clearAll() => transaction(() async {
        for (final table in allTables.toList().reversed) {
          await delete(table).go();
        }
        await into(settings).insert(const SettingsCompanion());
      });

  /// Whether the user entered anything.
  Future<bool> hasData() async {
    for (final table in allTables.where((table) => table != settings && table != backupState)) {
      if ((await (select(table)..limit(1)).get()).isNotEmpty) return true;
    }
    return false;
  }
}

/// Opens the database file [name] of the app.
QueryExecutor openAppDatabase(String name) => driftDatabase(
      name: name,
      native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
      // both files live in web/ and come from the drift release matching pubspec.lock
      web: DriftWebOptions(sqlite3Wasm: Uri.parse('sqlite3.wasm'), driftWorker: Uri.parse('drift_worker.js')),
    );
