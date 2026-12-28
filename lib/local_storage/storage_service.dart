import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show listEquals, mergeSort;
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/data/foods.dart';
import 'package:jim_bro/local_storage/backup.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/photo_database.dart';
import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/logic/burn_rate.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/exercise_history.dart';
import 'package:jim_bro/logic/health_data.dart';
import 'package:jim_bro/logic/muscle_sets.dart';
import 'package:jim_bro/logic/plates.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/logic/suggestion.dart';
import 'package:jim_bro/logic/training.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/logic/training_weeks.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/backup_status.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/food.dart';
import 'package:jim_bro/models/food_entry.dart';
import 'package:jim_bro/models/health_feature.dart';
import 'package:jim_bro/models/health_session.dart';
import 'package:jim_bro/models/home_card.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/meal_choices.dart';
import 'package:jim_bro/models/measurement.dart';
import 'package:jim_bro/models/rep_target.dart';
import 'package:jim_bro/models/product.dart';
import 'package:jim_bro/models/shared_template.dart';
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

  /// Whether this is the first start, with nothing entered yet.
  static Future<bool> needsSetup() async =>
      !(await _db.select(_db.settings).getSingle()).setupDone && !await _db.hasData();

  static Future<void> finishSetup() => _db.update(_db.settings).write(const SettingsCompanion(setupDone: Value(true)));

  /// Whether the cards are solid instead of glass. Null when the device decides.
  static Future<bool?> getSolidCards() async => (await _db.select(_db.settings).getSingle()).solidCards;

  static Future<void> setSolidCards(bool solidCards) =>
      _db.update(_db.settings).write(SettingsCompanion(solidCards: Value(solidCards)));

  /// The unit the user wants to see and enter weights in.
  static Future<WeightUnit> getUnit() async =>
      (await _db.select(_db.settings).getSingle()).useLbs ? WeightUnit.lb : WeightUnit.kg;

  static Future<void> setUnit(WeightUnit unit) =>
      _db.update(_db.settings).write(SettingsCompanion(useLbs: Value(unit == WeightUnit.lb)));

  /// The weight goal in kg, or null when none is set.
  static Future<double?> getWeightGoal() async => (await _db.select(_db.settings).getSingle()).weightGoalKg;

  static Future<void> saveWeightGoal(double weightKg) =>
      _db.update(_db.settings).write(SettingsCompanion(weightGoalKg: Value(weightKg)));

  /// The daily calorie goal, or null when none is set.
  static Future<int?> getCalorieGoal() async => (await _db.select(_db.settings).getSingle()).calorieGoal;

  static Future<void> saveCalorieGoal(int kcal) =>
      _db.update(_db.settings).write(SettingsCompanion(calorieGoal: Value(kcal)));

  /// How much the user wants to burn, or null without a goal.
  static Future<BurnGoal?> getBurnGoal() async {
    final row = await _db.select(_db.settings).getSingle(), kcal = row.burnGoal;
    return kcal == null ? null : (kcal: kcal, weekly: row.burnGoalWeekly);
  }

  /// Removes the goal when [goal] is null.
  static Future<void> saveBurnGoal(BurnGoal? goal) => _db.update(_db.settings).write(SettingsCompanion(
        burnGoal: Value(goal?.kcal),
        burnGoalWeekly: Value(goal?.weekly ?? false),
      ));

  /// The cards of the home page from top to bottom.
  static Future<List<HomeCard>> getHomeOrder() async =>
      HomeCard.decode((await _db.select(_db.settings).getSingle()).homeOrder);

  static Future<void> saveHomeOrder(List<HomeCard> order) =>
      _db.update(_db.settings).write(SettingsCompanion(homeOrder: Value(HomeCard.encode(order))));

  /// Which reminders are on, and when they come.
  static Future<ReminderSettings> getReminders() async {
    final row = await _db.select(_db.settings).getSingle();
    return ReminderSettings(weighIn: row.reminderMinutes, meals: row.mealReminders, burn: row.burnReminderMinutes, training: row.trainingReminderMinutes, measure: row.measureReminderMinutes);
  }

  static Future<void> saveReminders(ReminderSettings reminders) => _db.update(_db.settings).write(SettingsCompanion(
        reminderMinutes: Value(reminders.weighIn),
        mealReminders: Value(reminders.meals),
        burnReminderMinutes: Value(reminders.burn),
        trainingReminderMinutes: Value(reminders.training), measureReminderMinutes: Value(reminders.measure),
      ));

  /// The meals of a day by time: the user's own schedule, or the recommended one.
  static Future<List<MealTime>> getMealTimes() async {
    final rows = await (_db.select(_db.mealTimes)..orderBy([(row) => OrderingTerm(expression: row.minutes)])).get();
    if (rows.isEmpty) return MealTime.recommended;
    return [
      for (final row in rows) MealTime(MealKind.values.asNameMap()[row.kind] ?? MealKind.snack, row.minutes),
    ];
  }

  /// Saves the user's own schedule, or goes back to the recommended one when [meals] is empty.
  static Future<void> saveMealTimes(List<MealTime> meals) => _db.transaction(() async {
        await _db.delete(_db.mealTimes).go();
        for (final meal in meals) {
          await _db.into(_db.mealTimes).insert(MealTimesCompanion.insert(kind: meal.kind.name, minutes: meal.minutes));
        }
      });

  /// Whether the user wants AI features. Check this before showing or running any of them.
  static Future<bool> getAiFeatures() async => (await _db.select(_db.settings).getSingle()).aiFeatures;

  static Future<void> setAiFeatures(bool enabled) =>
      _db.update(_db.settings).write(SettingsCompanion(aiFeatures: Value(enabled)));

  // ----- Body profile -----
  static Future<BodyProfile> getProfile() async {
    final row = await _db.select(_db.profiles).getSingleOrNull();
    final latest = {for (final entry in await getMeasurements()) ...entry.values};
    return BodyProfile(
      birthDate: row?.birthDay == null ? null : DateTime.parse(row!.birthDay!),
      gender: Gender.values.asNameMap()[row?.gender],
      heightCm: row?.heightCm,
      neckCm: latest[BodyMeasure.neck],
      chestCm: latest[BodyMeasure.chest],
      waistCm: latest[BodyMeasure.waist],
      hipsCm: latest[BodyMeasure.hips],
      armCm: latest[BodyMeasure.arm],
      thighCm: latest[BodyMeasure.thigh],
      bodyFatPercent: latest[BodyMeasure.bodyFat],
      dailyLife: DailyLife.values.asNameMap()[row?.dailyLife],
      training: TrainingLevel.values.asNameMap()[row?.training],
    );
  }

  /// Saves the body details. Measurements that changed count as measured today, and one that was
  /// removed is deleted from the last day that has it.
  static Future<void> saveProfile(BodyProfile profile) => _db.transaction(() async {
        final before = (await getProfile()).measures, now = profile.measures;
        await _db.into(_db.profiles).insertOnConflictUpdate(ProfilesCompanion.insert(
              id: const Value(1),
              birthDay: Value(profile.birthDate == null ? null : dayKey(profile.birthDate!)),
              gender: Value(profile.gender?.name),
              heightCm: Value(profile.heightCm),
              dailyLife: Value(profile.dailyLife?.name),
              training: Value(profile.training?.name),
            ));
        for (final measure in before.keys.where((measure) => !now.containsKey(measure))) {
          final last = (await getMeasurements()).lastWhere((entry) => entry.values.containsKey(measure));
          await saveMeasurement(Measurement(last.day, {...last.values}..remove(measure)), instead: last.day);
        }
        final changed = {
          for (final MapEntry(key: measure, :value) in now.entries)
            if (value != before[measure]) measure: value,
        };
        if (changed.isNotEmpty) await saveMeasurement(Measurement(DateTime.now(), changed));
      });

  /// Everything that was measured, oldest first.
  static Future<List<Measurement>> getMeasurements() async => [
        for (final row in await (_db.select(_db.measurements)..orderBy([(m) => OrderingTerm.asc(m.day)])).get())
          Measurement(DateTime.parse(row.day), {
            BodyMeasure.neck: ?row.neckCm,
            BodyMeasure.chest: ?row.chestCm,
            BodyMeasure.waist: ?row.waistCm,
            BodyMeasure.hips: ?row.hipsCm,
            BodyMeasure.arm: ?row.armCm,
            BodyMeasure.thigh: ?row.thighCm,
            BodyMeasure.bodyFat: ?row.bodyFatPercent,
          }),
      ];

  /// Adds [entry] to what was measured on its day, or replaces what was saved for the day [instead].
  static Future<void> saveMeasurement(Measurement entry, {DateTime? instead}) => _db.transaction(() async {
        if (instead != null) await deleteMeasurement(instead);
        final sameDay = (await getMeasurements()).where((other) => dayKey(other.day) == dayKey(entry.day)).firstOrNull;
        final values = {...?sameDay?.values, ...entry.values};
        if (values.isEmpty) return;
        await _db.into(_db.measurements).insertOnConflictUpdate(MeasurementsCompanion.insert(
              day: dayKey(entry.day),
              neckCm: Value(values[BodyMeasure.neck]),
              chestCm: Value(values[BodyMeasure.chest]),
              waistCm: Value(values[BodyMeasure.waist]),
              hipsCm: Value(values[BodyMeasure.hips]),
              armCm: Value(values[BodyMeasure.arm]),
              thighCm: Value(values[BodyMeasure.thigh]),
              bodyFatPercent: Value(values[BodyMeasure.bodyFat]),
            ));
      });

  static Future<void> deleteMeasurement(DateTime day) => _db.transaction(() async {
        await (_db.delete(_db.measurements)..where((m) => m.day.equals(dayKey(day)))).go();
        await _rememberDeleted(day, ScaleValue.bodyFat);
      });

  /// The body profile for AI features, or null when the user turned those off.
  static Future<BodyProfile?> getProfileForAi() async => await getAiFeatures() ? getProfile() : null;

  // ----- Calories -----
  /// Saves the calories of the day of [entry] that aren't logged as foods, replacing earlier ones.
  /// Zero removes them.
  static Future<void> saveCalories(CalorieEntry entry) => entry.kcal > 0
      ? _db.into(_db.calories).insertOnConflictUpdate(CaloriesCompanion.insert(day: dayKey(entry.date), kcal: entry.kcal))
      : (_db.delete(_db.calories)..where((c) => c.day.equals(dayKey(entry.date)))).go();

  /// The calories of each logged day, oldest first.
  static Future<List<CalorieEntry>> getCalories() async => _sumUp(await getFoods());

  static List<CalorieEntry> _sumUp(List<FoodEntry> foods) {
    final days = <DateTime, int>{};
    for (final food in foods) {
      days[food.day] = (days[food.day] ?? 0) + food.kcal;
    }
    return [for (final MapEntry(key: day, value: kcal) in days.entries) CalorieEntry(day, kcal)];
  }

  /// Everything that was eaten, oldest first.
  static Future<List<FoodEntry>> getFoods() async {
    final rows = await (_db.select(_db.foodEntries)..orderBy([(f) => OrderingTerm.asc(f.id)])).get();
    final foods = [
      for (final row in await _db.select(_db.calories).get())
        FoodEntry(day: DateTime.parse(row.day), kcal: row.kcal, isTotal: true),
      for (final row in rows)
        FoodEntry(
          id: row.id,
          day: DateTime.parse(row.day),
          minutes: row.minutes,
          meal: MealKind.values.asNameMap()[row.meal],
          name: row.name,
          grams: row.grams,
          kcal: row.kcal,
          protein: row.protein,
        ),
    ];
    // keeps the order within a day
    mergeSort(foods, compare: (a, b) => a.day.compareTo(b.day));
    return foods;
  }

  /// Saves [entries], replacing the ones with the same id. Returns the ids.
  static Future<List<int>> saveFoods(List<FoodEntry> entries) => _db.transaction(() async => [
        for (final entry in entries)
          (await _db.into(_db.foodEntries).insertReturning(
                FoodEntriesCompanion.insert(
                  id: Value.absentIfNull(entry.id),
                  day: dayKey(entry.day),
                  minutes: Value(entry.minutes),
                  meal: Value(entry.meal?.name),
                  name: Value(textOrNull(entry.name)),
                  grams: Value(entry.grams),
                  kcal: entry.kcal,
                  protein: Value(entry.protein),
                ),
                mode: InsertMode.insertOrReplace,
              ))
              .id,
      ]);

  static Future<void> deleteFoods(List<int> ids) => (_db.delete(_db.foodEntries)..where((f) => f.id.isIn(ids))).go();

  /// What is known about a scanned [barcode], or null.
  static Future<Product?> getProduct(String barcode) async {
    final row = await (_db.select(_db.foodProducts)..where((p) => p.barcode.equals(barcode))).getSingleOrNull();
    return row == null
        ? null
        : Product(
            barcode: row.barcode,
            name: row.name,
            kcal: row.kcal,
            protein: row.protein,
            serving: row.servingGrams,
            isLookedUp: row.lookedUp,
          );
  }

  static Future<void> saveProduct(Product product) =>
      _db.into(_db.foodProducts).insertOnConflictUpdate(FoodProductsCompanion.insert(
            barcode: product.barcode,
            name: product.name,
            kcal: Value(product.kcal),
            protein: Value(product.protein),
            servingGrams: Value(product.serving),
            lookedUp: Value(product.isLookedUp),
          ));

  /// Whether the user agreed to send barcodes to Open Food Facts.
  static Future<bool> mayLookUpProducts() async => (await _db.select(_db.settings).getSingle()).productLookups;

  static Future<void> allowProductLookups() =>
      _db.update(_db.settings).write(const SettingsCompanion(productLookups: Value(true)));

  /// Grams of protein per day set by the user, or null for the recommended ones.
  static Future<int?> getProteinGoal() async => (await _db.select(_db.settings).getSingle()).proteinGoal;

  static Future<void> saveProteinGoal(int? grams) =>
      _db.update(_db.settings).write(SettingsCompanion(proteinGoal: Value(grams)));

  /// What the user wants to get suggested, and what not.
  static Future<MealChoices> getMealChoices() async {
    final marks = FoodMark.values.asNameMap(), kinds = MealKind.values.asNameMap();
    final foods = await (_db.select(_db.ownDishFoods)..orderBy([(f) => OrderingTerm.asc(f.position)])).get();
    return MealChoices(
      leftOut: {...?(await _db.select(_db.settings).getSingle()).leftOut?.split(',').map((name) => marks[name]).nonNulls},
      hidden: {for (final row in await _db.select(_db.hiddenDishes).get()) row.name},
      own: [
        for (final row in await _db.select(_db.ownDishes).get())
          (
            id: row.id,
            meals: {...row.meals.split(',').map((name) => kinds[name]).nonNulls},
            dish: Dish(row.name, [
              for (final food in foods)
                // a food the app doesn't know could contain anything
                if (food.dishId == row.id) Portion(Foods.find(food.food) ?? Food(food.food, 0, 0), food.grams),
            ]),
          ),
      ],
    );
  }

  static Future<void> saveLeftOut(Set<FoodMark> marks) => _db
      .update(_db.settings)
      .write(SettingsCompanion(leftOut: Value(textOrNull(marks.map((mark) => mark.name).join(',')))));

  static Future<void> hideDish(String name) =>
      _db.into(_db.hiddenDishes).insertOnConflictUpdate(HiddenDishesCompanion.insert(name: name));

  static Future<void> showDish(String name) => (_db.delete(_db.hiddenDishes)..where((d) => d.name.equals(name))).go();

  /// Saves [own], replacing the one with the same id.
  static Future<void> saveOwnDish(OwnDish own) => _db.transaction(() async {
        if (own.id case final id?) await deleteOwnDish(id);
        final row = await _db.into(_db.ownDishes).insertReturning(OwnDishesCompanion.insert(
              id: Value.absentIfNull(own.id),
              name: own.dish.name,
              meals: own.meals.map((kind) => kind.name).join(','),
            ));
        for (final (i, portion) in own.dish.portions.indexed) {
          await _db.into(_db.ownDishFoods).insert(
              OwnDishFoodsCompanion.insert(dishId: row.id, position: i, food: portion.food.name, grams: portion.grams));
        }
      });

  static Future<void> deleteOwnDish(int id) => (_db.delete(_db.ownDishes)..where((d) => d.id.equals(id))).go();

  // ----- Activity -----
  /// Saves what the user did, replacing the entry with the same id, or what another app measured.
  /// The calories are only stored when they are known, so estimates follow the weight.
  static Future<void> saveActivity(ActivityEntry entry) => _db.transaction(() async {
        await _db.into(_db.activities).insertOnConflictUpdate(ActivitiesCompanion.insert(
              id: Value.absentIfNull(entry.id),
              workoutId: Value(entry.workoutId),
              day: dayKey(entry.day),
              activity: entry.activity.id,
              name: Value(entry.otherName),
              met: Value(entry.effort?.met),
              minutes: entry.minutes,
              kcal: Value(entry.isMeasured ? entry.kcal : null),
            ));
        await _hideMeasured(entry, true);
      });

  /// Removes an activity. For a workout, that brings back the estimate or what was measured.
  static Future<void> deleteActivity(ActivityEntry entry) async {
    if (entry.id case final id?) await (_db.delete(_db.activities)..where((a) => a.id.equals(id))).go();
    await _hideMeasured(entry, true);
  }

  /// Brings back an activity that was just deleted.
  static Future<void> restoreActivity(ActivityEntry entry) async {
    if (entry.healthId == null) await saveActivity(entry);
    await _hideMeasured(entry, false);
  }

  /// What another app measured is only hidden, because it would come back the next time that app's
  /// data is read.
  static Future<void> _hideMeasured(ActivityEntry entry, bool hidden) async {
    final id = entry.healthId;
    if (id == null) return;
    await (_db.update(_db.healthActivities)..where((a) => a.id.equals(id)))
        .write(HealthActivitiesCompanion(hidden: Value(hidden)));
  }

  /// All activities, oldest first, together with what other apps measured. Workouts are included
  /// with an estimate, unless the user corrected it.
  static Future<List<ActivityEntry>> _getActivities(BurnRate burnRate) async {
    int? estimate(Effort? effort, int minutes, DateTime day) =>
        effort == null ? null : burnRate.kcal(effort, minutes, day)?.round();

    final rows = await (_db.select(_db.activities)..orderBy([(a) => OrderingTerm.asc(a.id)])).get();
    final corrected = {for (final row in rows) ?row.workoutId};
    final entries = <ActivityEntry>[];
    for (final (:id, :day, :minutes) in await _getWorkoutTimes()) {
      if (corrected.contains(id)) continue;
      final effort = weightLifting.usual;
      entries.add(ActivityEntry(
        day: day,
        activity: weightLifting,
        effort: effort,
        minutes: minutes,
        kcal: estimate(effort, minutes, day),
        workoutId: id,
      ));
    }
    for (final row in rows) {
      final day = DateTime.parse(row.day), activity = findActivity(row.activity);
      final effort = activity.effortFor(row.met);
      entries.add(ActivityEntry(
        id: row.id,
        day: day,
        activity: activity,
        effort: effort,
        minutes: row.minutes,
        kcal: row.kcal ?? estimate(effort, row.minutes, day),
        isMeasured: row.kcal != null,
        workoutId: row.workoutId,
        otherName: row.name,
      ));
    }

    final measured = <ActivityEntry>[];
    final healthRows = await (_db.select(_db.healthActivities)
          ..where((a) => a.hidden.not())
          ..orderBy([(a) => OrderingTerm.asc(a.rowId)]))
        .get();
    for (final row in healthRows) {
      final day = DateTime.parse(row.day), activity = findActivity(row.activity);
      final kcal = row.kcal, rest = row.includesRest ? burnRate.atRest(row.minutes, day) : 0;
      final burned = kcal == null || rest == null ? null : max(0, (kcal - rest).round());
      measured.add(ActivityEntry(
        day: day,
        activity: activity,
        effort: activity.usual,
        minutes: row.minutes,
        kcal: burned ?? estimate(activity.usual, row.minutes, day),
        isMeasured: burned != null,
        healthId: row.id,
        app: row.app,
        otherName: row.name,
        steps: row.steps,
      ));
    }
    return mergeActivities(
      logged: entries,
      measured: measured,
      steps: {for (final row in await _db.select(_db.steps).get()) DateTime.parse(row.day): row.steps},
      burnRate: burnRate,
    );
  }

  /// How long each workout with sets that were done probably took.
  static Future<List<({String id, DateTime day, int minutes})>> _getWorkoutTimes() async {
    final id = _db.workouts.id, day = _db.workouts.day, duration = _db.workoutSets.durationSeconds;
    final sets = countAll();
    final seconds = coalesce([duration.nullIf(const Constant(0)), const Constant(secondsPerSet)]).sum();
    final query = _db.selectOnly(_db.workouts).join([
      innerJoin(_db.workoutExercises, _db.workoutExercises.workoutId.equalsExp(id), useColumns: false),
      innerJoin(_db.workoutSets, _db.workoutSets.workoutExerciseId.equalsExp(_db.workoutExercises.id), useColumns: false),
    ])
      ..addColumns([id, day, sets, seconds, _db.workouts.trainedSeconds])
      ..where(_db.workoutSets.reps.isBiggerThanValue(0) | duration.isBiggerThanValue(0))
      ..groupBy([id])
      ..orderBy([OrderingTerm.asc(_db.workouts.rowId)]);
    return [
      for (final row in await query.get())
        (
          id: row.read(id)!,
          day: DateTime.parse(row.read(day)!),
          minutes: workoutMinutes(
            sets: row.read(sets)!,
            seconds: row.read(seconds)!,
            trainedSeconds: row.read(_db.workouts.trainedSeconds),
          ),
        ),
    ];
  }

  // ----- Updates -----
  /// Whether the app already looked for a newer version of itself today.
  static Future<bool> wasUpdateChecked() async =>
      (await _db.select(_db.settings).getSingle()).updateCheckDay == dayKey(DateTime.now());

  static Future<void> saveUpdateCheck([DateTime? day]) =>
      _db.update(_db.settings).write(SettingsCompanion(updateCheckDay: Value(dayKey(day ?? DateTime.now()))));

  // ----- Data from other apps -----
  /// Whether the user wants steps and activities from other apps to count.
  static Future<bool> getHealthApps() async => (await _db.select(_db.settings).getSingle()).healthApps;

  static Future<void> setHealthApps(bool enabled) =>
      _db.update(_db.settings).write(SettingsCompanion(healthApps: Value(enabled)));

  static Future<bool> isHealthOn(HealthFeature feature) async {
    final settings = await _db.select(_db.settings).getSingle();
    return switch (feature) {
      HealthFeature.activities => settings.healthApps,
      HealthFeature.weight => settings.healthWeight,
      HealthFeature.shareWorkouts => settings.shareWorkoutsFrom != null,
      HealthFeature.shareWeights => settings.shareWeightsFrom != null,
    };
  }

  /// Only what is logged from today on is shared.
  static Future<void> setHealthFeature(HealthFeature feature, bool enabled) {
    final today = Value(enabled ? dayKey(DateTime.now()) : null);
    return _db.update(_db.settings).write(switch (feature) {
          HealthFeature.activities => SettingsCompanion(healthApps: Value(enabled)),
          HealthFeature.weight => SettingsCompanion(healthWeight: Value(enabled)),
          HealthFeature.shareWorkouts => SettingsCompanion(shareWorkoutsFrom: today),
          HealthFeature.shareWeights => SettingsCompanion(shareWeightsFrom: today),
        });
  }

  /// Steps the user wants to make per day.
  static Future<int?> getStepGoal() async => (await _db.select(_db.settings).getSingle()).stepGoal;

  static Future<void> saveStepGoal(int? steps) =>
      _db.update(_db.settings).write(SettingsCompanion(stepGoal: Value(steps)));

  /// Saves what a scale measured on each day, unless the user typed in something else or deleted
  /// it. Returns whether anything changed.
  static Future<bool> saveScaleReadings(ScaleValue kind, Map<DateTime, ScaleReading> readings) =>
      _db.transaction(() async {
        final deleted = {
          for (final row in await (_db.select(_db.deletedScaleDays)..where((d) => d.kind.equals(kind.name))).get()) row.day,
        };
        final weights = {for (final row in await _db.select(_db.weights).get()) row.day: row};
        final measured = {
          for (final entry in await getMeasurements())
            if (entry.values.containsKey(BodyMeasure.bodyFat)) dayKey(entry.day),
        };
        var changed = false;
        for (final MapEntry(key: day, value: reading) in readings.entries) {
          final key = dayKey(day), before = weights[key];
          if (deleted.contains(key)) continue;
          switch (kind) {
            case ScaleValue.weight:
              if (before != null && (before.app == null || before.weightKg == reading.value)) continue;
              await _db
                  .into(_db.weights)
                  .insertOnConflictUpdate(WeightsCompanion.insert(day: key, weightKg: reading.value, app: Value(reading.app)));
            case ScaleValue.bodyFat:
              if (measured.contains(key)) continue;
              await saveMeasurement(Measurement(day, {BodyMeasure.bodyFat: reading.value}));
          }
          changed = true;
        }
        return changed;
      });

  static Future<void> _rememberDeleted(DateTime day, ScaleValue kind) => _db
      .into(_db.deletedScaleDays)
      .insertOnConflictUpdate(DeletedScaleDaysCompanion.insert(day: dayKey(day), kind: kind.name));

  /// The workouts and weights of the last week that other apps may see, and the ones they
  /// shouldn't have any longer.
  static Future<({List<SharedRecord> records, Set<String> gone})> getRecordsToShare(HealthFeature feature) async {
    final settings = await _db.select(_db.settings).getSingle();
    final from = feature == HealthFeature.shareWorkouts ? settings.shareWorkoutsFrom : settings.shareWeightsFrom;
    if (from == null) return (records: const <SharedRecord>[], gone: const <String>{});
    final now = DateTime.now(), weekAgo = dayKey(DateTime(now.year, now.month, now.day - 7));
    final first = from.compareTo(weekAgo) > 0 ? from : weekAgo;
    final shared = (await getSharedRecords(feature)).keys.toSet();
    if (feature == HealthFeature.shareWeights) {
      final typed = await (_db.select(_db.weights)..where((w) => w.app.isNull())).get();
      return (
        records: [
          for (final row in typed)
            if (row.day.compareTo(first) >= 0) _shareWeight(row, now),
        ],
        gone: shared.difference({for (final row in typed) row.day}),
      );
    }
    final plan = await getCaloriePlan(), rows = await _db.select(_db.workouts).get();
    final entries = {for (final entry in plan.activities) ?entry.workoutId: entry};
    // a watch already told the other apps
    final measured = {for (final MapEntry(key: id, value: entry) in entries.entries) if (entry.app != null) id};
    final records = <SharedRecord>[];
    for (final row in rows) {
      final entry = entries[row.id], end = row.lastSetAt;
      final isDone = row.finished || isWorkoutOver(DateTime.parse(row.day), end, now);
      // without the time of a set, nobody knows when it was
      if (row.day.compareTo(first) < 0 || !isDone || entry == null || entry.minutes <= 0 || end == null || end.isAfter(now)) continue;
      if (measured.contains(row.id)) continue;
      final active = entry.kcal, rest = plan.analysis.burnRate.atRest(entry.minutes, entry.day);
      records.add(SharedRecord(
        item: row.id,
        start: end.subtract(Duration(minutes: entry.minutes)),
        end: end,
        title: row.name ?? 'Workout',
        kcal: active == null || rest == null ? null : (active: active, total: (active + rest).round()),
      ));
    }
    return (records: records, gone: shared.difference({for (final row in rows) if (!measured.contains(row.id)) row.id}));
  }

  static SharedRecord _shareWeight(WeightRow row, DateTime now) {
    // the time of day isn't known
    final day = DateTime.parse(row.day), noon = DateTime(day.year, day.month, day.day, 12);
    final time = noon.isAfter(now) ? now : noon;
    return SharedRecord(item: row.day, start: time, end: time, weightKg: row.weightKg);
  }

  /// What other apps got so far, by the id of the workout or the day of the weight.
  static Future<Map<String, ({String recordId, String content})>> getSharedRecords(HealthFeature feature) async => {
        for (final row in await (_db.select(_db.sharedRecords)..where((r) => r.kind.equals(feature.name))).get())
          row.item: (recordId: row.recordId, content: row.content),
      };

  static Future<void> saveSharedRecord(HealthFeature feature, SharedRecord record, String recordId) =>
      _db.into(_db.sharedRecords).insertOnConflictUpdate(SharedRecordsCompanion.insert(
            kind: feature.name,
            item: record.item,
            recordId: recordId,
            content: record.content,
          ));

  static Future<void> deleteSharedRecord(HealthFeature feature, String item) =>
      (_db.delete(_db.sharedRecords)..where((r) => r.kind.equals(feature.name) & r.item.equals(item))).go();

  /// The last day with data from other apps, or null while there is none.
  static Future<DateTime?> getLastHealthDay() async {
    final steps = _db.steps.day.max(), activities = _db.healthActivities.day.max();
    final days = [
      (await (_db.selectOnly(_db.steps)..addColumns([steps])).getSingle()).read(steps),
      (await (_db.selectOnly(_db.healthActivities)..addColumns([activities])).getSingle()).read(activities),
    ].nonNulls;
    return days.isEmpty ? null : DateTime.parse(days.reduce((a, b) => a.compareTo(b) > 0 ? a : b));
  }

  /// Saves what other apps recorded. Null means that it can't be read, which leaves what is stored
  /// as it is, just like days without any data. Returns whether anything changed.
  static Future<bool> saveHealthData({Map<DateTime, int>? steps, List<HealthSession>? sessions}) =>
      _db.transaction(() async {
        final counted = {for (final MapEntry(key: day, value: count) in (steps ?? const {}).entries) dayKey(day): count};
        final before = {for (final row in await _db.select(_db.steps).get()) row.day: row.steps};
        final newSteps = [
          for (final MapEntry(key: day, value: count) in counted.entries)
            if (before[day] != count) StepsRow(day: day, steps: count),
        ];
        await _db.batch((batch) => batch.insertAllOnConflictUpdate(_db.steps, newSteps));
        return await _replaceSessions(sessions, counted.keys) || newSteps.isNotEmpty;
      });

  /// Replaces the activities on the days of [sessions] and on [otherDays].
  static Future<bool> _replaceSessions(List<HealthSession>? sessions, Iterable<String> otherDays) async {
    if (sessions == null) return false;
    final days = {...otherDays, for (final session in sessions) dayKey(session.start)};
    final before = await (_db.select(_db.healthActivities)
          ..where((a) => a.day.isIn(days))
          ..orderBy([(a) => OrderingTerm.asc(a.rowId)]))
        .get();
    final hidden = {for (final row in before) if (row.hidden) row.id};
    final after = [
      for (final session in sessions)
        HealthActivityRow(
          id: session.id,
          day: dayKey(session.start),
          activity: session.activity.id,
          name: session.otherName,
          minutes: session.minutes,
          kcal: session.kcal,
          includesRest: session.includesRest,
          steps: session.steps,
          app: session.app,
          hidden: hidden.contains(session.id),
        ),
    ];
    if (listEquals(before, after)) return false;
    await (_db.delete(_db.healthActivities)..where((a) => a.day.isIn(days))).go();
    await _db.batch((batch) => batch.insertAll(_db.healthActivities, after, mode: InsertMode.insertOrReplace));
    return true;
  }

  // ----- Usual training -----
  static Future<void> saveTraining(TrainingEntry entry) => _db.transaction(() async {
        await _db.into(_db.trainingWeek).insertOnConflictUpdate(TrainingWeekCompanion.insert(
              id: Value.absentIfNull(entry.id),
              activity: entry.activity.id,
              met: entry.effort.met,
              timesPerWeek: entry.timesPerWeek,
              minutes: entry.minutes,
            ));
        await _saveTrainingGoals();
      });

  static Future<void> deleteTraining(int id) => _db.transaction(() async {
        await (_db.delete(_db.trainingWeek)..where((t) => t.id.equals(id))).go();
        await _saveTrainingGoals();
      });

  /// Remembers the current training as what is planned from this week on.
  static Future<void> _saveTrainingGoals() async {
    final week = dayKey(mondayOf(DateTime.now()));
    await (_db.delete(_db.trainingGoals)..where((g) => g.week.equals(week))).go();
    final training = await _getTrainingWeek();
    await _db.batch((batch) => batch.insertAll(_db.trainingGoals, [
          if (training.isEmpty) TrainingGoalsCompanion.insert(week: week),
          for (final entry in training)
            TrainingGoalsCompanion.insert(
              week: week,
              activity: Value(entry.activity.id),
              timesPerWeek: Value(entry.timesPerWeek),
              minutes: Value(entry.minutes),
            ),
        ]));
  }

  /// The training of each week next to what was planned for it.
  static Future<TrainingWeeks> getTrainingWeeks(CaloriePlan plan) async {
    final training = plan.analysis.trainingWeek;
    Future<List<TrainingGoalRow>> read() => (_db.select(_db.trainingGoals)..orderBy([(g) => OrderingTerm.asc(g.id)])).get();
    var rows = await read();
    if (rows.isEmpty && training.isNotEmpty) {
      // it was entered in a version that didn't remember it
      await _db.transaction(_saveTrainingGoals);
      rows = await read();
    }
    final goals = <DateTime, List<TrainingGoal>>{};
    for (final row in rows) {
      final week = goals[DateTime.parse(row.week)] ??= [];
      if (row.activity case final id?) {
        week.add((activity: findActivity(id), timesPerWeek: row.timesPerWeek, minutes: row.minutes));
      }
    }
    return TrainingWeeks(
      goals: goals,
      weeksOff: {for (final row in await _db.select(_db.weeksOff).get()) DateTime.parse(row.week)},
      training: training,
      activities: plan.activities,
      now: plan.now,
    );
  }

  static Future<void> setWeekOff(DateTime monday, bool isOff) async {
    final week = dayKey(monday);
    await (_db.delete(_db.weeksOff)..where((w) => w.week.equals(week))).go();
    if (isOff) await _db.into(_db.weeksOff).insert(WeekOffRow(week: week));
  }

  static Future<List<TrainingEntry>> _getTrainingWeek() async {
    final rows = await (_db.select(_db.trainingWeek)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    final week = <TrainingEntry>[];
    for (final row in rows) {
      final activity = findActivity(row.activity), effort = activity.effortFor(row.met);
      if (effort == null) continue; // only "Other" has none
      week.add(TrainingEntry(id: row.id, activity: activity, effort: effort, timesPerWeek: row.timesPerWeek, minutes: row.minutes));
    }
    return week;
  }

  // ----- Estimates -----
  /// What can be estimated from the user's body details, weights and training today.
  static Future<BodyAnalysis> getBodyAnalysis() async {
    final weights = await getWeights(), profile = await getProfile(), goalKg = await getWeightGoal();
    final trainingWeek = await _getTrainingWeek(), now = DateTime.now();
    BodyAnalysis analyse({int? measuredSteps}) => BodyAnalysis(
          profile: profile,
          weightKg: weights.lastOrNull?.weight,
          goalKg: goalKg,
          history: [for (final entry in weights) (day: entry.date, weightKg: entry.weight)],
          trainingWeek: trainingWeek,
          measuredSteps: measuredSteps,
          now: now,
        );
    final analysis = analyse();
    if (!await getHealthApps()) return analysis;
    return analyse(measuredSteps: findUsualSteps(await _getActivities(analysis.burnRate), now));
  }

  /// What was eaten and burned, compared with the goal.
  static Future<CaloriePlan> getCaloriePlan() async {
    final analysis = await getBodyAnalysis(), foods = await getFoods();
    final plan = CaloriePlan(
      analysis: analysis,
      goal: await getCalorieGoal(),
      burnGoal: await getBurnGoal(),
      ownProteinGoal: await getProteinGoal(),
      choices: await getMealChoices(),
      foods: foods,
      entries: _sumUp(foods),
      activities: await _getActivities(analysis.burnRate),
      meals: await getMealTimes(),
      now: DateTime.now(),
    );
    return await getMeasuredNeeds() ? plan.withNeeds() : plan;
  }

  /// Whether logged weights and calories say how much to eat, instead of a formula.
  static Future<bool> getMeasuredNeeds() async => (await _db.select(_db.settings).getSingle()).measuredNeeds;

  static Future<void> setMeasuredNeeds(bool enabled) =>
      _db.update(_db.settings).write(SettingsCompanion(measuredNeeds: Value(enabled)));

  /// Deletes all app data, including what older versions left in shared preferences.
  static Future<void> clearAll() async {
    await _db.clearAll();
    await finishSetup(); // the user knows the app
    await PhotoDatabase.instance.clear();
    await (await SharedPreferences.getInstance()).clear();
  }

  // ----- Backup -----
  static Future<String> exportBackup({bool withPhotos = false}) async =>
      Backup.write(_db, photos: withPhotos ? await PhotoDatabase.instance.copy() : const []);

  /// Throws a [BackupException] when [content] isn't a backup the app can restore.
  static Backup readBackup(String content) => Backup.read(content, _db);

  /// Replaces everything, except that photos which aren't in the backup stay.
  static Future<void> restoreBackup(Backup backup) async {
    await backup.restore(_db, now: DateTime.now(), tryOut: () async {
      // what the pages show
      await getCaloriePlan();
      await getPlanOfTheDay();
      await getReminders();
      await getHomeOrder();
      await _load(await _db.select(_db.workouts).get());
    });
    await PhotoDatabase.instance.restore(backup.photos);
    // all of it is in that file
    await _changeBackups(BackupStateCompanion(content: Value(await Backup.fingerprint(_db))));
  }

  static Future<BackupStatus> getBackupStatus() async {
    final row = await _db.select(_db.backupState).getSingleOrNull();
    if (row == null) return const BackupStatus();
    final folder = row.folder;
    return BackupStatus(
      savedAt: row.savedAt,
      content: row.content,
      folder: folder == null ? null : (location: folder, name: row.folderName ?? folder, tag: row.tag!),
      folderSavedAt: row.folderSavedAt,
      folderContent: row.folderContent,
      failed: row.failed,
      reminds: row.reminds,
      remindedAt: row.remindedAt,
    );
  }

  static Future<void> _changeBackups(BackupStateCompanion change) => _db.transaction(() async {
        await _db.into(_db.backupState).insert(const BackupStateCompanion(id: Value(1)), mode: InsertMode.insertOrIgnore);
        await _db.update(_db.backupState).write(change);
      });

  /// Stands for everything the user entered so far.
  static Future<String> getFingerprint() => Backup.fingerprint(_db);

  /// Remembers that a backup with the [content] was saved.
  static Future<void> saveBackupDone(DateTime now, String content, {bool inFolder = false}) =>
      _changeBackups(BackupStateCompanion(
        savedAt: Value(now),
        content: Value(content),
        folderSavedAt: inFolder ? Value(now) : const Value.absent(),
        folderContent: inFolder ? Value(content) : const Value.absent(),
        failed: inFolder ? const Value(false) : const Value.absent(),
      ));

  static Future<void> saveBackupFailed() => _changeBackups(const BackupStateCompanion(failed: Value(true)));

  /// Saves a backup in this folder every week from now on, or in none.
  static Future<void> saveBackupFolder(({String location, String name})? folder) async {
    const letters = 'abcdefghjkmnpqrstuvwxyz23456789';
    final random = Random(), tag = (await _db.select(_db.backupState).getSingleOrNull())?.tag;
    await _changeBackups(BackupStateCompanion(
      folder: Value(folder?.location),
      folderName: Value(folder?.name),
      // stays the same, so files from before are still known
      tag: Value(tag ?? [for (var i = 0; i < 6; i++) letters[random.nextInt(letters.length)]].join()),
      folderSavedAt: const Value(null),
      folderContent: const Value(null),
      failed: const Value(false),
    ));
  }

  static Future<void> setBackupReminder(bool reminds) => _changeBackups(BackupStateCompanion(reminds: Value(reminds)));

  static Future<void> saveBackupReminded(DateTime now) => _changeBackups(BackupStateCompanion(remindedAt: Value(now)));

  /// The first day the user logged something for.
  static Future<DateTime?> getFirstDay() async {
    final days = <String>[];
    for (final table in ['workouts', 'weights', 'food_entries', 'calories', 'activities', 'measurements']) {
      final row = await _db.customSelect('SELECT min(day) AS day FROM $table').getSingle();
      if (row.data['day'] case final String day) days.add(day);
    }
    return days.isEmpty ? null : DateTime.parse(days.reduce((a, b) => a.compareTo(b) < 0 ? a : b));
  }

  /// When a backup was restored, or null when that can't be undone.
  static Future<DateTime?> getRestoreDate() => Backup.undoableSince(_db);

  static Future<void> undoRestore() async {
    await Backup.undo(_db);
    await PhotoDatabase.instance.undoRestore();
  }

  /// Every logged set for a spreadsheet, oldest first, below a row with titles.
  static Future<List<List<Object?>>> getWorkoutTable() async {
    final unit = await getUnit();
    final rows = await (_db.select(_db.workouts)
          ..orderBy([(w) => OrderingTerm.asc(w.day), (w) => OrderingTerm.asc(w.rowId)]))
        .get();
    return [
      ['Date', 'Workout', 'Exercise', 'Set', 'Reps', 'Weight (${unit.label})', 'Seconds', 'Type'],
      for (final workout in await _load(rows))
        for (final exercise in workout.exercises)
          for (final (i, set) in exercise.sets.indexed)
            [
              dayKey(workout.date),
              workout.name,
              exercise.name,
              i + 1,
              set.reps,
              set.weightKg.toStringAsFixed(1),
              set.durationSeconds,
              set.kind?.label,
            ],
    ];
  }

  /// Every logged weight for a spreadsheet, oldest first, below a row with titles.
  static Future<List<List<Object?>>> getWeightTable() async {
    final unit = await getUnit();
    return [
      ['Date', 'Weight (${unit.label})'],
      for (final entry in await getWeights()) [dayKey(entry.date), unit.fromKg(entry.weight).toStringAsFixed(1)],
    ];
  }

  // ----- Body weight -----
  /// Saves the weight for the day of [entry], replacing an earlier one.
  static Future<void> upsertDatedWeight(WeightEntry entry) => _db
      .into(_db.weights)
      .insertOnConflictUpdate(
          WeightsCompanion.insert(day: dayKey(entry.date), weightKg: entry.weight, app: const Value(null)));

  static Future<void> deleteDatedWeight(DateTime date) => _db.transaction(() async {
        await (_db.delete(_db.weights)..where((w) => w.day.equals(dayKey(date)))).go();
        await _rememberDeleted(date, ScaleValue.weight);
      });

  /// All logged weights, oldest first.
  static Future<List<WeightEntry>> getWeights() async {
    final rows = await (_db.select(_db.weights)..orderBy([(w) => OrderingTerm.asc(w.day)])).get();
    return rows.map(_toWeightEntry).toList();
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
        exerciseSupersets: own.map((e) => e.superset).toList(),
        createdAt: template.createdAt,
      );
    }).toList();
  }

  static Future<void> deleteWorkoutTemplate(String id) => _db.transaction(() async {
        await (_db.delete(_db.templates)..where((t) => t.id.equals(id))).go();
        await (_db.delete(_db.plannedWorkouts)..where((p) => p.templateId.equals(id))).go();
      });

  /// The user's own templates, followed by the built-in ones.
  static Future<List<WorkoutTemplate>> getAllTemplates() async => [...await getWorkoutTemplates(), ...builtInTemplates];

  static Future<TrainingPlan> getTrainingPlan() async {
    final templates = {for (final template in await getAllTemplates()) template.id: template};
    final rows = await (_db.select(_db.plannedWorkouts)..orderBy([(p) => OrderingTerm.asc(p.position)])).get();
    final week = List<WorkoutTemplate?>.filled(7, null), rotation = <WorkoutTemplate>[];
    for (final row in rows) {
      final template = templates[row.templateId];
      if (template == null) continue;
      row.rotation ? rotation.add(template) : week[row.position] = template;
    }
    return TrainingPlan(
      rotates: (await _db.select(_db.settings).getSingle()).planRotates,
      week: week,
      rotation: rotation,
    );
  }

  static Future<void> saveTrainingPlan(TrainingPlan plan) => _db.transaction(() async {
        await _db.update(_db.settings).write(SettingsCompanion(planRotates: Value(plan.rotates)));
        await _db.delete(_db.plannedWorkouts).go();
        for (final (rotation, templates) in [(false, plan.week), (true, plan.rotation)]) {
          for (final (i, template) in templates.indexed) {
            if (template == null) continue;
            await _db.into(_db.plannedWorkouts).insert(
                PlannedWorkoutsCompanion.insert(rotation: rotation, position: i, templateId: template.id));
          }
        }
      });

  /// What the training plan says about the day of [now], which is today unless a test changes it.
  static Future<PlanOfTheDay> getPlanOfTheDay({DateTime? now}) async {
    final plan = await getTrainingPlan(), today = now ?? DateTime.now(), day = dayKey(today);
    final sets = _db.select(_db.workoutSets).join([
      innerJoin(_db.workoutExercises, _db.workoutExercises.id.equalsExp(_db.workoutSets.workoutExerciseId)),
    ])
      ..where(_db.workoutExercises.workoutId.equalsExp(_db.workouts.id));
    // earlier workouts only count with sets, but today's may just have been started
    final done = _db.select(_db.workouts)
      ..where((w) =>
          w.templateId.isIn(plan.rotation.map((template) => template.id)) &
          (w.day.equals(day) | (w.day.isSmallerThanValue(day) & existsQuery(sets))))
      ..orderBy([(w) => OrderingTerm.desc(w.day), (w) => OrderingTerm.desc(w.rowId)])
      ..limit(max(1, plan.rotation.length));
    return PlanOfTheDay(
      plan,
      today,
      done: [for (final workout in await done.get()) workout.templateId!],
      workouts: await getWorkoutInstancesForDate(today),
    );
  }

  /// Writes [template] to [db]. Call inside a transaction.
  static Future<void> writeTemplate(AppDatabase db, WorkoutTemplate template) async {
    await db.into(db.templates).insertOnConflictUpdate(
        TemplatesCompanion.insert(id: template.id, name: template.name, createdAt: template.createdAt));
    await (db.delete(db.templateExercises)..where((e) => e.templateId.equals(template.id))).go();
    for (final (i, name) in template.exerciseNames.indexed) {
      await db.into(db.templateExercises).insert(TemplateExercisesCompanion.insert(
            templateId: template.id,
            position: i,
            exerciseId: template.exerciseIds[i],
            name: name,
            target: Value(template.exerciseTargets[i]),
            superset: Value(template.exerciseSupersets[i]),
          ));
    }
  }

  // ----- Exercise library -----
  static Future<ExerciseLibrary> getExerciseLibrary() async => ExerciseLibrary(
        await getCustomExercises(),
        {for (final row in await _db.select(_db.favoriteExercises).get()) row.exerciseId},
        await _getEquipment(),
      );

  static Future<void> setFavorite(String exerciseId, bool favorite) => favorite
      ? _db.into(_db.favoriteExercises).insertOnConflictUpdate(FavoriteExercisesCompanion.insert(exerciseId: exerciseId))
      : (_db.delete(_db.favoriteExercises)..where((f) => f.exerciseId.equals(exerciseId))).go();

  static Future<Set<Equipment>> _getEquipment() async {
    final names = (await _db.select(_db.settings).getSingle()).equipment?.split(',') ?? const [];
    return {for (final name in names) ?Equipment.values.asNameMap()[name]};
  }

  /// Saves what the user can train with. Nothing means that they didn't say it.
  static Future<void> saveEquipment(Set<Equipment> equipment) => _db.update(_db.settings).write(
      SettingsCompanion(equipment: Value(equipment.isEmpty ? null : equipment.map((item) => item.name).join(','))));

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
          equipment: row.equipment,
          kind: row.kind,
          isCustom: true,
        ),
    ];
  }

  /// Names of all exercises in the user's workouts and templates, the most used first.
  static Future<List<String>> getUsedExerciseNames() async {
    final counts = <String, int>{};
    Future<void> add(JoinedSelectStatement<Table, Object?> query, Expression<String> name) async {
      final count = countAll();
      query
        ..addColumns([name, count])
        ..groupBy([name]);
      for (final row in await query.get()) {
        counts[row.read(name)!] = (counts[row.read(name)!] ?? 0) + row.read(count)!;
      }
    }

    await add(_db.selectOnly(_db.workoutExercises), _db.workoutExercises.name);
    await add(_db.selectOnly(_db.templateExercises), _db.templateExercises.name);
    return counts.keys.toList()..sort((a, b) => counts[b]!.compareTo(counts[a]!));
  }

  /// Saves an exercise the user created, replacing one with the same id.
  /// Adds a template from someone else, with the exercises that aren't in the library yet. Nothing
  /// the user has is changed.
  static Future<WorkoutTemplate> addSharedTemplate(SharedTemplate shared) => _db.transaction(() async {
        final ids = <String>[];
        for (final exercise in shared.exercises) {
          final library = await getExerciseLibrary();
          var info = library.find(exercise.name);
          if (info == null) {
            final muscle = exercise.details?.muscle ?? 'Other';
            info = ExerciseInfo(
              id: Exercise.create(exercise.name).id,
              name: exercise.name,
              // 'chest' joins the existing 'Chest' group
              muscle: library.muscles.firstWhere((other) => other.toLowerCase() == muscle.toLowerCase(), orElse: () => muscle),
              kind: exercise.details?.kind ?? ExerciseKind.weight,
              equipment: exercise.details?.equipment,
              videoUrl: exercise.details?.videoUrl,
              isCustom: true,
            );
            await saveCustomExercise(info);
          }
          ids.add(info.id);
        }
        final names = {for (final template in await getAllTemplates()) template.name.toLowerCase()};
        var name = shared.name;
        for (var number = 2; names.contains(name.toLowerCase()); number++) {
          name = '${shared.name} ($number)';
        }
        final template = WorkoutTemplate.create(
          name,
          [for (final exercise in shared.exercises) exercise.name],
          ids,
          [for (final exercise in shared.exercises) exercise.target],
          [for (final exercise in shared.exercises) exercise.superset],
        );
        await saveWorkoutTemplate(template);
        return template;
      });

  static Future<void> saveCustomExercise(ExerciseInfo exercise) => _db.transaction(() async {
        final old = await (_db.select(_db.customExercises)..where((e) => e.id.equals(exercise.id))).getSingleOrNull();
        if (old != null && old.name != exercise.name) await _renameExercise(old.name, exercise.name);
        await _db.into(_db.customExercises).insertOnConflictUpdate(CustomExercisesCompanion.insert(
            id: exercise.id,
            name: exercise.name,
            muscle: exercise.muscle,
            description: Value(exercise.description),
            videoUrl: Value(exercise.videoUrl),
            equipment: Value(exercise.equipment),
            kind: Value(exercise.kind),
          ));
      });

  /// Keeps what was logged for an exercise together with it.
  static Future<void> _renameExercise(String from, String to) async {
    final names = [from, from.toLowerCase()];
    await (_db.update(_db.workoutExercises)..where((e) => e.name.trim().lower().isIn(names) | e.name.isIn(names)))
        .write(WorkoutExercisesCompanion(name: Value(to)));
    await (_db.update(_db.templateExercises)..where((e) => e.name.trim().lower().isIn(names) | e.name.isIn(names)))
        .write(TemplateExercisesCompanion(name: Value(to)));
    if (exerciseKey(from) == exerciseKey(to)) return;
    await (_db.delete(_db.exerciseOptions)..where((o) => o.name.equals(exerciseKey(to)))).go();
    await (_db.update(_db.exerciseOptions)..where((o) => o.name.equals(exerciseKey(from))))
        .write(ExerciseOptionsCompanion(name: Value(exerciseKey(to))));
  }

  /// Removes an exercise from the library. Logged workouts keep it.
  static Future<void> deleteCustomExercise(String id) => _db.transaction(() async {
        await (_db.delete(_db.customExercises)..where((e) => e.id.equals(id))).go();
        await setFavorite(id, false);
      });

  // ----- Workouts -----
  /// Saves a workout, replacing one with the same id. Weights are expected in the user's
  /// preferred unit.
  static Future<void> saveWorkoutInstance(WorkoutInstance instance) => _db.transaction(() async {
        await writeWorkout(_db, _convertWeights(instance, (await getUnit()).toKg));
      });

  /// How long the user rests after a set of [exercise].
  static Future<Duration> getRest(String exercise) async {
    final row = await (_db.select(_db.exerciseOptions)..where((o) => o.name.equals(exerciseKey(exercise)))).getSingleOrNull();
    return Duration(seconds: row?.restSeconds ?? defaultRest.inSeconds);
  }

  static Future<void> saveRest(String exercise, Duration rest) => _db.into(_db.exerciseOptions).insertOnConflictUpdate(
      ExerciseOptionsCompanion.insert(name: exerciseKey(exercise), restSeconds: Value(rest.inSeconds)));

  /// How much weight to add to [exercise] at a time, in the user's preferred unit. Null for the
  /// usual step.
  static Future<double?> getWeightStep(String exercise) async {
    final row = await (_db.select(_db.exerciseOptions)..where((o) => o.name.equals(exerciseKey(exercise)))).getSingleOrNull();
    final step = row?.weightStepKg;
    return step == null ? null : (await getUnit()).fromKg(step);
  }

  static Future<void> saveWeightStep(String exercise, double? step) async {
    final kg = step == null ? null : (await getUnit()).toKg(step);
    await _db.into(_db.exerciseOptions).insertOnConflictUpdate(
        ExerciseOptionsCompanion.insert(name: exerciseKey(exercise), weightStepKg: Value(kg)));
  }

  /// The bar and plates the user has in [unit].
  static Future<BarSetup> getBarSetup(WeightUnit unit) async {
    final settings = await _db.select(_db.settings).getSingle();
    return BarSetup.tryParse(unit == WeightUnit.kg ? settings.platesKg : settings.platesLb) ?? BarSetup.usual(unit);
  }

  static Future<void> saveBarSetup(WeightUnit unit, BarSetup setup) => _db.update(_db.settings).write(
      unit == WeightUnit.kg ? SettingsCompanion(platesKg: Value('$setup')) : SettingsCompanion(platesLb: Value('$setup')));

  /// The notes that are shown every time, by [exerciseKey] of their exercise.
  static Future<Map<String, String>> getPinnedNotes() async {
    final rows = await (_db.select(_db.exerciseOptions)..where((o) => o.note.isNotNull())).get();
    return {for (final row in rows) row.name: row.note!};
  }

  static Future<void> savePinnedNote(String exercise, String? note) => _db.into(_db.exerciseOptions).insertOnConflictUpdate(
      ExerciseOptionsCompanion.insert(name: exerciseKey(exercise), note: Value(textOrNull(note))));

  /// Notes that were used before, those of the exercise called [exercise] first and then the newest.
  static Future<List<String>> getExerciseNotes(String exercise) async {
    final rows = await _db.customSelect(
      'SELECT note FROM workout_exercises WHERE note IS NOT NULL GROUP BY note '
      'ORDER BY max(lower(trim(name)) = ? OR name = ?) DESC, max(id) DESC LIMIT 100',
      variables: [Variable(exerciseKey(exercise)), Variable(exercise)],
    ).get();
    return [for (final row in rows) row.read<String>('note')];
  }

  /// Notes about whole workouts that were used before, the newest first.
  static Future<List<String>> getWorkoutNotes() async {
    final rows = await _db
        .customSelect('SELECT note FROM workouts WHERE note IS NOT NULL GROUP BY note ORDER BY max(day) DESC LIMIT 100')
        .get();
    return [for (final row in rows) row.read<String>('note')];
  }

  /// Options of an exercise belong to its name, because one that was typed by hand gets a new id
  /// every time.
  static String exerciseKey(String exercise) => exercise.trim().toLowerCase();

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

  /// The workout from yesterday that the user is still doing after midnight, or null.
  static Future<WorkoutInstance?> getLateWorkout() async {
    final now = DateTime.now(), yesterday = DateTime(now.year, now.month, now.day - 1);
    return (await getWorkoutInstancesForDate(yesterday)).where((workout) => !workout.isFinished).lastOrNull;
  }

  /// Workouts from the day of [start] up to, but not including, the day of [end].
  static Future<List<WorkoutInstance>> getWorkoutsBetween(DateTime start, DateTime end) async {
    final query = _db.select(_db.workouts)
      ..where((w) => w.day.isBiggerOrEqualValue(dayKey(start)) & w.day.isSmallerThanValue(dayKey(end)))
      ..orderBy([(w) => OrderingTerm.asc(w.day), (w) => OrderingTerm.asc(w.rowId)]);
    return _load(await query.get());
  }

  /// How many sets the user wants to do per muscle group and week.
  static Future<SetRange> getSetRange() async {
    final settings = await _db.select(_db.settings).getSingle();
    final min = settings.muscleSetsMin, max = settings.muscleSetsMax;
    return min == null || max == null ? usualSetRange : (min: min, max: max);
  }

  static Future<void> saveSetRange(SetRange range) => _db
      .update(_db.settings)
      .write(SettingsCompanion(muscleSetsMin: Value(range.min), muscleSetsMax: Value(range.max)));

  /// Deletes a workout. Returns what brings it back exactly as it was, with the time and calories
  /// that were entered for it.
  static Future<Future<void> Function()> deleteWorkoutInstance(String id) => _db.transaction(() async {
        final undo = await _undoWorkout(id);
        await (_db.delete(_db.workouts)..where((w) => w.id.equals(id))).go();
        return undo;
      });

  /// Removes the exercise at [index] of a workout. Returns what brings it back.
  static Future<Future<void> Function()> deleteWorkoutExercise(String workoutId, int index) => _db.transaction(() async {
        final undo = await _undoWorkout(workoutId);
        final exercise = await (_db.select(_db.workoutExercises)
              ..where((e) => e.workoutId.equals(workoutId))
              ..orderBy([(e) => OrderingTerm.asc(e.position)])
              ..limit(1, offset: index))
            .getSingle();
        await _db.delete(_db.workoutExercises).delete(exercise);
        // the one before it has nothing to take turns with anymore
        if (!exercise.superset) {
          final previous = _db.selectOnly(_db.workoutExercises)
            ..addColumns([_db.workoutExercises.position.max()])
            ..where(_db.workoutExercises.workoutId.equals(workoutId) &
                _db.workoutExercises.position.isSmallerThanValue(exercise.position));
          final position = (await previous.getSingle()).read(_db.workoutExercises.position.max());
          await (_db.update(_db.workoutExercises)
                ..where((e) => e.workoutId.equals(workoutId) & e.position.equalsNullable(position)))
              .write(const WorkoutExercisesCompanion(superset: Value(false)));
        }
        return undo;
      });

  /// Remembers a workout with everything that belongs to it. Returns what puts it back.
  static Future<Future<void> Function()> _undoWorkout(String id) async {
    final workout = await (_db.select(_db.workouts)..where((w) => w.id.equals(id))).getSingle();
    final place = await _db.customSelect('SELECT rowid AS place FROM workouts WHERE id = ?', variables: [Variable(id)]).getSingle();
    final exercises = await (_db.select(_db.workoutExercises)..where((e) => e.workoutId.equals(id))).get();
    final sets =
        await (_db.select(_db.workoutSets)..where((s) => s.workoutExerciseId.isIn(exercises.map((e) => e.id)))).get();
    final measured = await (_db.select(_db.activities)..where((a) => a.workoutId.equals(id))).get();
    return () => _db.transaction(() async {
          await (_db.delete(_db.workouts)..where((w) => w.id.equals(id))).go();
          await _db.into(_db.workouts).insert(workout);
          // the workouts of a day are shown in this order
          await _db.customStatement('UPDATE OR IGNORE workouts SET rowid = ? WHERE id = ?', [place.read<int>('place'), id]);
          await _db.batch((batch) => batch
            ..insertAll(_db.workoutExercises, exercises)
            ..insertAll(_db.workoutSets, sets)
            ..insertAll(_db.activities, measured));
        });
  }

  /// What was done last time with a template. Without one, or when it's new, the exercises with the
  /// same [names] from any other workout.
  static Future<List<Exercise>> getLastTime(String? templateId, Iterable<String> names, {required DateTime before}) async {
    final previous = await getPreviousExercises(templateId: templateId, before: before);
    return previous.isNotEmpty ? previous : getEarlierExercises(names: names, before: before);
  }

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

  /// Exercises called one of [names] with logged sets on days before [before], from any
  /// workout, newest first. Weights are returned in the user's preferred unit.
  static Future<List<Exercise>> getEarlierExercises({required Iterable<String> names, required DateTime before}) async {
    final wanted = {for (final name in names) name.trim().toLowerCase()}..remove('');
    if (wanted.isEmpty) return [];
    final query = _db.select(_db.workouts)
      ..where((w) =>
          w.day.isSmallerThanValue(dayKey(before)) &
          existsQuery(_db.select(_db.workoutExercises)
            // SQLite only changes the case of plain letters, so also look for the exact names
            ..where((e) => e.workoutId.equalsExp(w.id) & (e.name.trim().lower().isIn(wanted) | e.name.isIn(names)))))
      ..orderBy([(w) => OrderingTerm.desc(w.day), (w) => OrderingTerm.desc(w.rowId)]);
    final workouts = await _load(await query.get());
    return [
      for (final exercise in workouts.expand((workout) => workout.exercises))
        if (exercise.sets.isNotEmpty && wanted.contains(exercise.name.trim().toLowerCase())) exercise,
    ];
  }

  /// Every time the exercise called [name] was done, newest first. Weights are returned in the
  /// user's preferred unit.
  static Future<List<ExerciseSession>> getExerciseHistory(String name) async {
    final key = name.trim().toLowerCase(), exercises = _db.workoutExercises;
    final query = _db.select(_db.workoutSets).join([
      innerJoin(exercises, exercises.id.equalsExp(_db.workoutSets.workoutExerciseId)),
      innerJoin(_db.workouts, _db.workouts.id.equalsExp(exercises.workoutId)),
    ])
      // SQLite only changes the case of plain letters, so also look for the exact name
      ..where(exercises.name.trim().lower().equals(key) | exercises.name.trim().equals(name.trim()))
      ..orderBy([
        OrderingTerm.desc(_db.workouts.day),
        OrderingTerm.desc(_db.workouts.rowId),
        OrderingTerm.asc(exercises.position),
        OrderingTerm.asc(_db.workoutSets.position),
      ]);
    final unit = await getUnit(), weightOn = await _getBodyWeights(_db), sessions = <String, ExerciseSession>{};
    for (final row in await query.get()) {
      final workout = row.readTable(_db.workouts), set = row.readTable(_db.workoutSets);
      if (!sessions.containsKey(workout.id)) {
        final bodyWeight = workout.bodyWeightKg ?? weightOn(workout.day);
        sessions[workout.id] = ExerciseSession(
          workoutId: workout.id,
          day: DateTime.parse(workout.day),
          workoutName: workout.name,
          note: row.readTable(exercises).note,
          bodyWeight: bodyWeight == null ? null : unit.fromKg(bodyWeight),
          isEasy: easyTemplateIds.contains(workout.templateId),
          sets: [],
        );
      }
      sessions[workout.id]!.sets.add(_toSet(set, weight: unit.fromKg(set.weightKg)));
    }
    return sessions.values.toList();
  }

  /// The last workout of [templateId] with logged sets before the day of [before], or null
  /// when there is none. Weights are returned in the user's preferred unit.
  static Future<WorkoutInstance?> getPreviousWorkout({required String? templateId, required DateTime before}) async {
    if (templateId == null) return null;
    final sets = _db.select(_db.workoutSets).join([
      innerJoin(_db.workoutExercises, _db.workoutExercises.id.equalsExp(_db.workoutSets.workoutExerciseId)),
    ])
      ..where(_db.workoutExercises.workoutId.equalsExp(_db.workouts.id));
    final query = _db.select(_db.workouts)
      ..where((w) => w.templateId.equals(templateId) & w.day.isSmallerThanValue(dayKey(before)) & existsQuery(sets))
      ..orderBy([(w) => OrderingTerm.desc(w.day), (w) => OrderingTerm.desc(w.rowId)])
      ..limit(1);
    return (await _load(await query.get())).firstOrNull;
  }

  /// What to try next in each exercise of the planned workout, or of the last one without a plan.
  static Future<List<({String exercise, ExerciseKind kind, SetEntry set})>> getSuggestions(PlanOfTheDay plan) async {
    final template = plan.template == null || plan.isDone ? plan.next?.template : plan.template;
    if (easyTemplateIds.contains(template?.id)) return []; // not the time for more weight
    final List<(String, String?)> exercises;
    // so far it may only have warm-up sets
    WorkoutInstance? unfinished = await getLateWorkout();
    if (template != null) {
      exercises = [for (final (i, name) in template.exerciseNames.indexed) (name, template.exerciseTargets[i])];
      if (!plan.isDone) unfinished ??= plan.workout;
    } else {
      final latest = _db.select(_db.workouts)
        ..where((w) =>
            w.day.isSmallerOrEqualValue(dayKey(plan.today)) &
            (w.templateId.isNull() | w.templateId.isNotIn(easyTemplateIds)))
        ..orderBy([(w) => OrderingTerm.desc(w.day), (w) => OrderingTerm.desc(w.rowId)])
        ..limit(1);
      final workout = (await _load(await latest.get())).firstOrNull;
      exercises = [for (final exercise in workout?.exercises ?? const <Exercise>[]) (exercise.name, exercise.target)];
      if (!(workout?.isFinished ?? true)) unfinished = workout;
    }
    final unit = await getUnit(), library = await getExerciseLibrary();
    return [
      for (final (name, target) in exercises)
        if (RepTarget.tryParse(target) case final target?)
          if (suggestSet(
            target,
            setsToImprove([
              for (final session in await getExerciseHistory(name))
                if (session.workoutId != unfinished?.id) session,
            ]),
            unit: unit,
            step: await getWeightStep(name),
            kind: library.kindOf(name),
          )
              case final set?)
            (exercise: name, kind: library.kindOf(name), set: set),
    ];
  }

  /// Finds what the user weighed on a day in kg: the last weight up to then, or else the first one
  /// after it.
  static Future<double? Function(String day)> _getBodyWeights(AppDatabase db) async {
    final weights = await (db.select(db.weights)..orderBy([(w) => OrderingTerm.asc(w.day)])).get();
    return (day) =>
        (weights.where((weight) => weight.day.compareTo(day) <= 0).lastOrNull ?? weights.firstOrNull)?.weightKg;
  }

  /// Writes [workout], with weights in kg, to [db]. Call inside a transaction.
  static Future<void> writeWorkout(AppDatabase db, WorkoutInstance workout) async {
    await db.into(db.workouts).insertOnConflictUpdate(WorkoutsCompanion.insert(
          id: workout.id,
          templateId: Value(workout.templateId),
          name: Value(workout.name),
          day: dayKey(workout.date),
          createdAt: workout.createdAt,
          finished: Value(workout.finished),
          trainedSeconds: Value(workout.trainedSeconds),
          lastSetAt: Value(workout.lastSetAt),
          note: Value(workout.note),
          bodyWeightKg: Value(workout.bodyWeightKg ?? (await _getBodyWeights(db))(dayKey(workout.date))),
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
            note: Value(exercise.note),
            superset: Value(exercise.superset),
          ));
      for (final (j, set) in exercise.sets.indexed) {
        await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
              workoutExerciseId: exerciseRow,
              position: j,
              weightKg: set.weightKg,
              reps: set.reps,
              durationSeconds: Value(set.durationSeconds),
              kind: Value(set.kind),
              repsLeft: Value(set.repsLeft),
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

    // workouts from before it was saved with them
    final weightOn = await _getBodyWeights(_db);
    final bodyWeights = {for (final row in rows) row.id: row.bodyWeightKg ?? weightOn(row.day)};
    final exercises = <String, Map<int, Exercise>>{};
    for (final result in await query.get()) {
      final row = result.readTable(_db.workoutExercises);
      final set = result.readTableOrNull(_db.workoutSets);
      final exercise = exercises
          .putIfAbsent(row.workoutId, () => {})
          .putIfAbsent(
              row.id,
              () => Exercise(
                    id: row.exerciseId,
                    name: row.name,
                    sets: [],
                    createdAt: row.createdAt,
                    target: row.target,
                    note: row.note,
                    superset: row.superset,
                    bodyWeightKg: bodyWeights[row.workoutId],
                  ));
      if (set != null) {
        exercise.sets.add(_toSet(set, weight: set.weightKg));
      }
    }

    final unit = await getUnit();
    return rows.map((row) {
      final workout = WorkoutInstance(
        id: row.id,
        templateId: row.templateId,
        name: row.name,
        date: DateTime.parse(row.day),
        exercises: exercises[row.id]?.values.toList() ?? [],
        createdAt: row.createdAt,
        finished: row.finished,
        trainedSeconds: row.trainedSeconds,
        lastSetAt: row.lastSetAt,
        note: row.note,
        bodyWeightKg: bodyWeights[row.id],
      );
      return _convertWeights(workout, unit.fromKg);
    }).toList();
  }

  static SetEntry _toSet(WorkoutSetRow row, {required double weight}) => SetEntry(
        weightKg: weight,
        reps: row.reps,
        durationSeconds: row.durationSeconds,
        kind: row.kind,
        repsLeft: row.repsLeft,
      );

  static WorkoutInstance _convertWeights(WorkoutInstance workout, double Function(double) convert) => workout.copyWith(
        exercises: [
          for (final exercise in workout.exercises)
            exercise.copyWith(sets: [for (final set in exercise.sets) set.copyWith(weightKg: convert(set.weightKg))]),
        ],
      );
}
