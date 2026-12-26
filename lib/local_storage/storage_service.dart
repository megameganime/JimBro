import 'package:drift/drift.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;
import 'package:shared_preferences/shared_preferences.dart';

/// Reads and writes all app data. Everything is stored in kilograms; workouts are
/// converted from and to the user's preferred unit here.
class StorageService {
  static AppDatabase get _db => AppDatabase.instance;

  /// The calendar day of [date] as 'YYYY-MM-DD', the way days are stored.
  static String dayKey(DateTime date) => date.toIso8601String().substring(0, 10);

  // ----- Settings -----
  static Future<bool> getDarkMode() async => (await _db.select(_db.settings).getSingle()).darkMode;

  static Future<void> setDarkMode(bool darkMode) =>
      _db.update(_db.settings).write(SettingsCompanion(darkMode: Value(darkMode)));

  /// The unit the user wants to see and enter weights in.
  static Future<WeightUnit> getUnit() async =>
      (await _db.select(_db.settings).getSingle()).useLbs ? WeightUnit.lb : WeightUnit.kg;

  static Future<void> setUnit(WeightUnit unit) =>
      _db.update(_db.settings).write(SettingsCompanion(useLbs: Value(unit == WeightUnit.lb)));

  /// The weight goal in kg, or null when none is set.
  static Future<double?> getWeightGoal() async => (await _db.select(_db.settings).getSingle()).weightGoalKg;

  static Future<void> saveWeightGoal(double weightKg) =>
      _db.update(_db.settings).write(SettingsCompanion(weightGoalKg: Value(weightKg)));

  /// Deletes all app data, including what older versions left in shared preferences.
  static Future<void> clearAll() async {
    await _db.clearAll();
    await (await SharedPreferences.getInstance()).clear();
  }

  // ----- Body weight -----
  /// Saves the weight for the day of [entry], replacing an earlier one.
  static Future<void> upsertDatedWeight(WeightEntry entry) => _db
      .into(_db.weights)
      .insertOnConflictUpdate(WeightsCompanion.insert(day: dayKey(entry.date), weightKg: entry.weight));

  static Future<void> deleteDatedWeight(DateTime date) =>
      (_db.delete(_db.weights)..where((w) => w.day.equals(dayKey(date)))).go();

  /// All logged weights, oldest first.
  static Future<List<WeightEntry>> getWeights() async {
    final rows = await (_db.select(_db.weights)..orderBy([(w) => OrderingTerm.asc(w.day)])).get();
    return rows.map(_toWeightEntry).toList();
  }

  /// The 7 most recent logged weights, oldest first.
  static Future<List<WeightEntry>> getWeeklyWeight() async {
    final query = _db.select(_db.weights)
      ..orderBy([(w) => OrderingTerm.desc(w.day)])
      ..limit(7);
    return (await query.get()).reversed.map(_toWeightEntry).toList();
  }

  /// Oldest logged weight in kg, the starting point for progress towards the goal.
  static Future<double?> getStartWeight() async {
    final query = _db.select(_db.weights)
      ..orderBy([(w) => OrderingTerm.asc(w.day)])
      ..limit(1);
    return (await query.getSingleOrNull())?.weightKg;
  }

  static WeightEntry _toWeightEntry(WeightRow row) => WeightEntry(DateTime.parse(row.day), row.weightKg);

  // ----- Workout templates -----
  /// Saves a workout template (only the names of its exercises), replacing one with the same id.
  static Future<void> saveWorkoutTemplate(WorkoutTemplate template) =>
      _db.transaction(() => writeTemplate(_db, template));

  static Future<List<WorkoutTemplate>> getWorkoutTemplates() async {
    final templates = await (_db.select(_db.templates)..orderBy([(t) => OrderingTerm.asc(t.rowId)])).get();
    final exercises = await (_db.select(_db.templateExercises)..orderBy([(e) => OrderingTerm.asc(e.position)])).get();
    return templates.map((template) {
      final own = exercises.where((e) => e.templateId == template.id);
      return WorkoutTemplate(
        id: template.id,
        name: template.name,
        exerciseNames: own.map((e) => e.name).toList(),
        exerciseIds: own.map((e) => e.exerciseId).toList(),
        exerciseTargets: own.map((e) => e.target).toList(),
        createdAt: template.createdAt,
      );
    }).toList();
  }

  static Future<void> deleteWorkoutTemplate(String id) =>
      (_db.delete(_db.templates)..where((t) => t.id.equals(id))).go();

  /// Writes [template] to [db]. Call inside a transaction.
  static Future<void> writeTemplate(AppDatabase db, WorkoutTemplate template) async {
    await db.into(db.templates).insertOnConflictUpdate(
        TemplatesCompanion.insert(id: template.id, name: template.name, createdAt: template.createdAt));
    await (db.delete(db.templateExercises)..where((e) => e.templateId.equals(template.id))).go();
    for (final (i, name) in template.exerciseNames.indexed) {
      await db.into(db.templateExercises).insert(TemplateExercisesCompanion.insert(
          templateId: template.id, position: i, exerciseId: template.exerciseIds[i], name: name, target: Value(template.exerciseTargets[i])));
    }
  }

  // ----- Exercise library -----
  /// Exercises the user created, sorted by name.
  static Future<List<ExerciseInfo>> getCustomExercises() async {
    final rows = await (_db.select(_db.customExercises)
          ..orderBy([(e) => OrderingTerm.asc(e.name.collate(Collate.noCase))]))
        .get();
    return [
      for (final row in rows)
        ExerciseInfo(
          id: row.id,
          name: row.name,
          muscle: row.muscle,
          description: row.description,
          videoUrl: row.videoUrl,
          isCustom: true,
        ),
    ];
  }

  /// Saves an exercise the user created, replacing one with the same id.
  static Future<void> saveCustomExercise(ExerciseInfo exercise) =>
      _db.into(_db.customExercises).insertOnConflictUpdate(CustomExercisesCompanion.insert(
            id: exercise.id,
            name: exercise.name,
            muscle: exercise.muscle,
            description: Value(exercise.description),
            videoUrl: Value(exercise.videoUrl),
          ));

  /// Removes an exercise from the library. Logged workouts keep it.
  static Future<void> deleteCustomExercise(String id) =>
      (_db.delete(_db.customExercises)..where((e) => e.id.equals(id))).go();

  // ----- Workouts -----
  /// Saves a workout, replacing one with the same id. Weights are expected in the user's
  /// preferred unit.
  static Future<void> saveWorkoutInstance(WorkoutInstance instance) => _db.transaction(() async {
        await writeWorkout(_db, _convertWeights(instance, (await getUnit()).toKg));
      });

  /// Days that have at least one workout, finished or not.
  static Future<Set<DateTime>> getWorkoutDays() async {
    final day = _db.workouts.day;
    final rows = await (_db.selectOnly(_db.workouts, distinct: true)..addColumns([day])).get();
    return {for (final row in rows) DateTime.parse(row.read(day)!)};
  }

  /// Workouts on the day of [date], with weights in the user's preferred unit.
  static Future<List<WorkoutInstance>> getWorkoutInstancesForDate(DateTime date) async {
    final query = _db.select(_db.workouts)
      ..where((w) => w.day.equals(dayKey(date)))
      ..orderBy([(w) => OrderingTerm.asc(w.rowId)]);
    return _load(await query.get());
  }

  static Future<void> deleteWorkoutInstance(String id) =>
      (_db.delete(_db.workouts)..where((w) => w.id.equals(id))).go();

  /// Exercises with logged sets from workouts of [templateId] on days before [before],
  /// newest first. Workouts on the same day are excluded, so an unfinished workout never
  /// hides what was done last time. Weights are returned in the user's preferred unit.
  static Future<List<Exercise>> getPreviousExercises({required String? templateId, required DateTime before}) async {
    if (templateId == null) return [];
    final query = _db.select(_db.workouts)
      ..where((w) => w.templateId.equals(templateId) & w.day.isSmallerThanValue(dayKey(before)))
      ..orderBy([(w) => OrderingTerm.desc(w.day), (w) => OrderingTerm.desc(w.rowId)]);
    final workouts = await _load(await query.get());
    return workouts.expand((workout) => workout.exercises).where((exercise) => exercise.sets.isNotEmpty).toList();
  }

  /// The heaviest set of the most recent workout that has weights, with the weight in the
  /// user's preferred unit, or null when there is none.
  static Future<({String exercise, SetEntry set})?> getLatestTopSet() async {
    final query = _db.select(_db.workoutSets).join([
      innerJoin(_db.workoutExercises, _db.workoutExercises.id.equalsExp(_db.workoutSets.workoutExerciseId)),
      innerJoin(_db.workouts, _db.workouts.id.equalsExp(_db.workoutExercises.workoutId)),
    ])
      ..where(_db.workoutSets.weightKg.isBiggerThanValue(0) &
          _db.workouts.day.isSmallerOrEqualValue(dayKey(DateTime.now())))
      ..orderBy([
        OrderingTerm.desc(_db.workouts.day),
        OrderingTerm.desc(_db.workouts.rowId),
        OrderingTerm.desc(_db.workoutSets.weightKg),
        OrderingTerm.desc(_db.workoutSets.reps),
      ])
      ..limit(1);
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    final set = row.readTable(_db.workoutSets);
    return (
      exercise: row.readTable(_db.workoutExercises).name,
      set: SetEntry(
        weightKg: (await getUnit()).fromKg(set.weightKg),
        reps: set.reps,
        durationSeconds: set.durationSeconds,
      ),
    );
  }

  /// Writes [workout], with weights in kg, to [db]. Call inside a transaction.
  static Future<void> writeWorkout(AppDatabase db, WorkoutInstance workout) async {
    await db.into(db.workouts).insertOnConflictUpdate(WorkoutsCompanion.insert(
          id: workout.id,
          templateId: Value(workout.templateId),
          day: dayKey(workout.date),
          createdAt: workout.createdAt,
          finished: Value(workout.finished),
        ));
    // removes the old sets too
    await (db.delete(db.workoutExercises)..where((e) => e.workoutId.equals(workout.id))).go();
    for (final (i, exercise) in workout.exercises.indexed) {
      final exerciseRow = await db.into(db.workoutExercises).insert(WorkoutExercisesCompanion.insert(
            workoutId: workout.id,
            position: i,
            exerciseId: exercise.id,
            name: exercise.name,
            createdAt: exercise.createdAt,
            target: Value(exercise.target),
          ));
      for (final (j, set) in exercise.sets.indexed) {
        await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
              workoutExerciseId: exerciseRow,
              position: j,
              weightKg: set.weightKg,
              reps: set.reps,
              durationSeconds: Value(set.durationSeconds),
            ));
      }
    }
  }

  /// Loads the exercises and sets of [rows], keeping their order, in the user's preferred unit.
  static Future<List<WorkoutInstance>> _load(List<WorkoutRow> rows) async {
    if (rows.isEmpty) return [];
    final query = _db.select(_db.workoutExercises).join([
      leftOuterJoin(_db.workoutSets, _db.workoutSets.workoutExerciseId.equalsExp(_db.workoutExercises.id)),
    ])
      ..where(_db.workoutExercises.workoutId.isIn(rows.map((row) => row.id)))
      ..orderBy([OrderingTerm.asc(_db.workoutExercises.position), OrderingTerm.asc(_db.workoutSets.position)]);

    final exercises = <String, Map<int, Exercise>>{};
    for (final result in await query.get()) {
      final row = result.readTable(_db.workoutExercises);
      final set = result.readTableOrNull(_db.workoutSets);
      final exercise = exercises
          .putIfAbsent(row.workoutId, () => {})
          .putIfAbsent(row.id, () => Exercise(id: row.exerciseId, name: row.name, sets: [], createdAt: row.createdAt, target: row.target));
      if (set != null) {
        exercise.sets.add(SetEntry(weightKg: set.weightKg, reps: set.reps, durationSeconds: set.durationSeconds));
      }
    }

    final unit = await getUnit();
    return rows.map((row) {
      final workout = WorkoutInstance(
        id: row.id,
        templateId: row.templateId,
        date: DateTime.parse(row.day),
        exercises: exercises[row.id]?.values.toList() ?? [],
        createdAt: row.createdAt,
        finished: row.finished,
      );
      return _convertWeights(workout, unit.fromKg);
    }).toList();
  }

  static WorkoutInstance _convertWeights(WorkoutInstance workout, double Function(double) convert) => WorkoutInstance(
        id: workout.id,
        templateId: workout.templateId,
        date: workout.date,
        createdAt: workout.createdAt,
        finished: workout.finished,
        exercises: [
          for (final exercise in workout.exercises)
            Exercise(id: exercise.id, name: exercise.name, createdAt: exercise.createdAt, target: exercise.target, sets: [
              for (final set in exercise.sets)
                SetEntry(weightKg: convert(set.weightKg), reps: set.reps, durationSeconds: set.durationSeconds),
            ]),
        ],
      );
}
