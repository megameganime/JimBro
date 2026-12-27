import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/health_session.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(useEmptyApp);

  Future<List<ActivityEntry>> activities() async => (await StorageService.getCaloriePlan()).activities;

  test('settings start with defaults and are kept', () async {
    expect(await StorageService.getDarkMode(), isTrue);
    expect(await StorageService.getSolidCards(), isNull);
    expect(await StorageService.getUnit(), WeightUnit.kg);
    expect(await StorageService.getWeightGoal(), isNull);
    expect(await StorageService.getCalorieGoal(), isNull);
    expect((await StorageService.getReminders()).isEmpty, isTrue);
    expect(await StorageService.getAiFeatures(), isTrue);

    await StorageService.setDarkMode(false);
    await StorageService.setSolidCards(true);
    await StorageService.setUnit(WeightUnit.lb);
    await StorageService.saveWeightGoal(75);
    await StorageService.saveCalorieGoal(2200);
    await StorageService.saveReminders(const ReminderSettings(weighIn: 450, meals: true, burn: 600));
    await StorageService.setAiFeatures(false);

    expect(await StorageService.getDarkMode(), isFalse);
    expect(await StorageService.getSolidCards(), isTrue);
    expect(await StorageService.getUnit(), WeightUnit.lb);
    expect(await StorageService.getWeightGoal(), 75);
    expect(await StorageService.getCalorieGoal(), 2200);
    final reminders = await StorageService.getReminders();
    expect([reminders.weighIn, reminders.meals, reminders.burn], [450, true, 600]);
    expect(await StorageService.getAiFeatures(), isFalse);
  });

  test('there is one weight per day, sorted by date', () async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 80));
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(3), 82));
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 79));
    expect((await StorageService.getWeights()).map((entry) => entry.weight), [82, 79]);
    expect((await StorageService.getWeights()).first.weight, 82);
    await StorageService.deleteDatedWeight(daysAgo(3));
    expect((await StorageService.getWeights()).single.weight, 79);
  });

  test('there is one calorie total per day, and zero removes it', () async {
    await StorageService.saveCalories(CalorieEntry(daysAgo(0), 1500));
    await StorageService.saveCalories(CalorieEntry(daysAgo(1), 2100));
    await StorageService.saveCalories(CalorieEntry(daysAgo(0), 1900));
    expect((await StorageService.getCalories()).map((entry) => entry.kcal), [2100, 1900]);
    await StorageService.saveCalories(CalorieEntry(daysAgo(1), 0));
    expect((await StorageService.getCalories()).single.kcal, 1900);
  });

  test('the body profile can be partly filled in, changed and emptied', () async {
    expect((await StorageService.getProfile()).isEmpty, isTrue);
    await StorageService.saveProfile(BodyProfile(
      birthDate: DateTime(1998, 3, 9),
      gender: Gender.female,
      heightCm: 168.5,
      dailyLife: DailyLife.standing,
      training: TrainingLevel.advanced,
    ));
    var profile = await StorageService.getProfile();
    expect(profile.birthDate, DateTime(1998, 3, 9));
    expect([profile.gender, profile.dailyLife, profile.training], [Gender.female, DailyLife.standing, TrainingLevel.advanced]);
    expect([profile.heightCm, profile.waistCm], [168.5, null]);

    await StorageService.saveProfile(const BodyProfile(waistCm: 71));
    profile = await StorageService.getProfile();
    expect([profile.waistCm, profile.heightCm, profile.gender], [71, null, null]);
    await StorageService.saveProfile(const BodyProfile());
    expect((await StorageService.getProfile()).isEmpty, isTrue);
  });

  test('AI features only get the body profile while they are turned on', () async {
    await StorageService.saveProfile(const BodyProfile(heightCm: 180));
    expect((await StorageService.getProfileForAi())?.heightCm, 180);
    await StorageService.setAiFeatures(false);
    expect(await StorageService.getProfileForAi(), isNull);
    expect((await StorageService.getProfile()).heightCm, 180, reason: 'the rest of the app still uses it');
  });

  test('templates keep their order, targets and place in the list when they change', () async {
    await savePushTemplate();
    await StorageService.saveWorkoutTemplate(WorkoutTemplate(id: 'legs', name: 'Legs', exerciseNames: ['Squat']));
    await StorageService.saveWorkoutTemplate(WorkoutTemplate(
      id: 'push',
      name: 'Push day',
      exerciseNames: ['Dips', 'Bench'],
      exerciseIds: ['dips', 'bench'],
      exerciseTargets: ['3 sets', null],
    ));
    final templates = await StorageService.getWorkoutTemplates();
    expect(templates.map((template) => template.name), ['Push day', 'Legs']);
    expect(templates.first.exerciseNames, ['Dips', 'Bench']);
    expect(templates.first.exerciseTargets, ['3 sets', null]);
  });

  test('a workout is stored in kg, whatever unit it was entered in', () async {
    await StorageService.setUnit(WeightUnit.lb);
    await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(220.46226218, 5)])]);
    expect((await StorageService.getWorkoutInstancesForDate(daysAgo(0))).single.exercises.single.sets.single.weightKg, closeTo(220.462, 0.001));
    await StorageService.setUnit(WeightUnit.kg);
    expect((await StorageService.getWorkoutInstancesForDate(daysAgo(0))).single.exercises.single.sets.single.weightKg, closeTo(100, 1e-6));
  });

  test('workouts outlive their template, and deleting one removes its sets', () async {
    await savePushTemplate();
    await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(80, 5)])], id: 'a');
    await logWorkout(daysAgo(0), [anExercise('Dips', [aSet(0, 9)])], id: 'b');
    await StorageService.deleteWorkoutTemplate('push');
    expect(await StorageService.getWorkoutInstancesForDate(daysAgo(0)), hasLength(2));
    await StorageService.deleteWorkoutInstance('a');
    expect((await StorageService.getWorkoutInstancesForDate(daysAgo(0))).single.id, 'b');
    expect(await StorageService.getWorkoutDays(), hasLength(1));
  });

  group('last time', () {
    test('is the newest earlier day of the same template', () async {
      await logWorkout(daysAgo(14), [anExercise('Bench', [aSet(50, 5)])]);
      await logWorkout(daysAgo(7), [anExercise('Bench', [aSet(60, 8)])]);
      await logWorkout(daysAgo(1), [anExercise('Bench', [aSet(90, 2)])], template: 'other');
      await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(99, 1)])]);
      await logWorkout(daysAgo(-3), [anExercise('Bench', [aSet(80, 3)])]);
      final previous = await StorageService.getPreviousExercises(templateId: 'push', before: daysAgo(0));
      expect(previous.map((exercise) => exercise.sets.single.weightKg), [60, 50]);
      expect((await StorageService.getPreviousWorkout(templateId: 'push', before: daysAgo(0)))?.exercises.single.sets.single.weightKg, 60);
    });

    test('skips exercises and workouts without sets', () async {
      await logWorkout(daysAgo(14), [anExercise('Dips', [aSet(5, 15)])]);
      await logWorkout(daysAgo(7), [anExercise('Dips', [])]);
      expect((await StorageService.getPreviousExercises(templateId: 'push', before: daysAgo(0))).single.sets.single.reps, 15);
      expect((await StorageService.getPreviousWorkout(templateId: 'push', before: daysAgo(0)))?.date.day, daysAgo(14).day);
      expect(await StorageService.getPreviousWorkout(templateId: null, before: daysAgo(0)), isNull);
    });

    test('can be found by name in any workout', () async {
      await logWorkout(daysAgo(9), [anExercise('Bench', [aSet(55, 5)]), anExercise('Squat', [aSet(100, 5)])], template: null);
      await logWorkout(daysAgo(4), [anExercise(' BENCH ', [aSet(60, 5)], id: 'x')], template: 'other');
      await logWorkout(daysAgo(2), [anExercise('Übung', [aSet(20, 5)])], template: null);
      final bench = await StorageService.getEarlierExercises(names: ['bench'], before: daysAgo(0));
      expect(bench.map((exercise) => exercise.sets.single.weightKg), [60, 55]);
      expect(await StorageService.getEarlierExercises(names: ['Übung'], before: daysAgo(0)), hasLength(1));
      expect(await StorageService.getEarlierExercises(names: ['', ' '], before: daysAgo(0)), isEmpty);
    });
  });

  group('suggestions', () {
    const target = '3 sets of 6–8 reps';
    Exercise bench(List<SetEntry> sets) => Exercise(id: 'bench', name: 'Bench', sets: sets, target: target);
    Future<List<Object>> suggested() async => [
          for (final (:exercise, kind: _, :set) in await StorageService.getSuggestions(await StorageService.getPlanOfTheDay()))
            [exercise, set.weightKg, set.reps],
        ];

    test('are for the exercises of the last workout that have a target', () async {
      expect(await suggested(), isEmpty);
      await logWorkout(daysAgo(7), [bench([aSet(60, 10), aSet(100, 8), aSet(100, 8)]), anExercise('Dips', [aSet(0, 12)])]);
      expect(await suggested(), [['Bench', 102.5, 6]]);
      await StorageService.saveWeightStep('bench', 1);
      expect(await suggested(), [['Bench', 101, 6]]);
      await logWorkout(daysAgo(0), [bench([aSet(60, 10)])]);
      expect(await suggested(), [['Bench', 101, 6]], reason: 'only the warm-up was done');
      await logWorkout(daysAgo(0), [bench([aSet(60, 10), aSet(101, 6)])], finished: true);
      expect(await suggested(), [['Bench', 101, 7]]);
    });

    test('are for the planned workout, with the target of its template', () async {
      final template = WorkoutTemplate(id: 't', name: 'T', exerciseNames: ['Dips', 'Bench'], exerciseTargets: [null, target]);
      await StorageService.saveWorkoutTemplate(template);
      await StorageService.saveTrainingPlan(TrainingPlan(rotates: true, rotation: [template]));
      expect(await suggested(), isEmpty, reason: 'without earlier sets');
      await logWorkout(daysAgo(7), [anExercise('Bench', [aSet(100, 7)])]);
      await logWorkout(daysAgo(2), [anExercise('Squat', [aSet(140, 7)])]);
      expect(await suggested(), [['Bench', 100, 8]]);
    });

    test('the weight step follows the unit and can be reset', () async {
      await StorageService.saveWeightStep('Bench', 5);
      await StorageService.saveRest('Bench', const Duration(minutes: 3));
      await StorageService.setUnit(WeightUnit.lb);
      expect(await StorageService.getWeightStep('bench'), closeTo(11.02, 0.01));
      await StorageService.saveWeightStep('Bench', null);
      expect(await StorageService.getWeightStep('Bench'), isNull);
      expect(await StorageService.getRest('Bench'), const Duration(minutes: 3));
    });
  });

  test('used exercise names are sorted by how often they are used', () async {
    await savePushTemplate();
    await logWorkout(daysAgo(2), [anExercise('Dips', []), anExercise('Squat', [])]);
    await logWorkout(daysAgo(1), [anExercise('Dips', [])]);
    final names = await StorageService.getUsedExerciseNames();
    expect(names.first, 'Dips');
    expect(names, unorderedEquals(['Dips', 'Squat', 'Bench']));
  });

  test('own exercises can be saved, changed and deleted', () async {
    ExerciseInfo own(String name) => ExerciseInfo(id: 'own', name: name, muscle: 'Grip', isCustom: true);
    await StorageService.saveCustomExercise(own('Plate pinch'));
    await StorageService.saveCustomExercise(own('Plate hold'));
    expect((await StorageService.getCustomExercises()).single.name, 'Plate hold');
    await StorageService.deleteCustomExercise('own');
    expect(await StorageService.getCustomExercises(), isEmpty);
  });

  group('activities', () {
    ActivityEntry run(DateTime day, {int? id, int minutes = 30, int? kcal, Effort? effort}) => ActivityEntry(
        id: id, day: day, activity: running, effort: effort ?? running.usual, minutes: minutes, kcal: kcal, isMeasured: kcal != null);

    test('are sorted by day, and can be changed and deleted', () async {
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(9), 80));
      await StorageService.saveActivity(run(daysAgo(0)));
      await StorageService.saveActivity(run(daysAgo(2), minutes: 20, effort: running.efforts.last));
      expect((await activities()).map((entry) => entry.kcal), [288, 300], reason: '10.8 x 80 kg / 3 and 7.5 x 80 kg / 2');
      final first = (await activities()).first;
      expect([first.activity, first.effort, first.isMeasured], [running, running.efforts.last, false]);

      await StorageService.saveActivity(run(daysAgo(0), id: first.id, minutes: 60));
      expect((await activities()).map((entry) => entry.kcal), [300, 600]);
      await StorageService.deleteActivity(first);
      expect((await activities()).single.kcal, 300);
    });

    test('follow the weight, unless the calories were entered', () async {
      await StorageService.saveActivity(run(daysAgo(0)));
      await StorageService.saveActivity(run(daysAgo(0), kcal: 345));
      await StorageService.saveActivity(ActivityEntry(day: daysAgo(0), activity: otherActivity, minutes: 40, kcal: 120, isMeasured: true));
      expect((await activities()).map((entry) => entry.kcal), [null, 345, 120]);
      expect((await StorageService.getCaloriePlan()).burnedToday, 465);
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 80));
      expect((await activities()).map((entry) => entry.kcal), [300, 345, 120]);
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 100));
      expect((await activities()).map((entry) => entry.kcal), [375, 345, 120]);
    });

    test('include workouts, by the sets that were done', () async {
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(9), 80));
      await logWorkout(daysAgo(3), [anExercise('Bench', [])]);
      await logWorkout(daysAgo(2), [
        anExercise('Bench', [for (var i = 0; i < 6; i++) aSet(80, 8), aSet(80, 0)]),
        anExercise('Dips', [for (var i = 0; i < 4; i++) aSet(0, 12)]),
      ]);
      // 165 seconds and 0 seconds, which counts like no time
      await logWorkout(daysAgo(1), [anExercise('Plank', [aSet(0, 0, 165), aSet(0, 1, 0)])]);
      final [long, short] = await activities();
      expect([long.activity, long.minutes, long.kcal], [weightLifting, 30, 100]);
      expect([short.minutes, short.kcal], [8, 27]);
      expect([long.id, long.workoutId], [null, isNotNull]);
    });

    test('correct the estimate of a workout until they are deleted', () async {
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(9), 80));
      final day = daysAgo(1), bench = anExercise('Bench', [aSet(80, 8), aSet(80, 8)]);
      await logWorkout(day, [bench], id: 'w');
      final estimate = (await activities()).single;
      expect([estimate.minutes, estimate.kcal], [6, 20]);

      await StorageService.saveActivity(ActivityEntry(
          day: estimate.day, activity: weightLifting, effort: weightLifting.efforts.last, minutes: 60, workoutId: 'w'));
      await logWorkout(day, [bench, bench], id: 'w'); // saved again with more sets
      final corrected = (await activities()).single;
      expect([corrected.minutes, corrected.kcal, corrected.workoutId], [60, 400, 'w']);

      await StorageService.deleteActivity(corrected);
      expect((await activities()).single.minutes, 12);
    });

    test('disappear together with their workout', () async {
      await logWorkout(daysAgo(1), [anExercise('Bench', [aSet(80, 8)])], id: 'w');
      await StorageService.saveActivity(ActivityEntry(
          day: daysAgo(1), activity: weightLifting, minutes: 60, kcal: 250, isMeasured: true, workoutId: 'w'));
      expect((await activities()).single.kcal, 250);
      await StorageService.deleteWorkoutInstance('w');
      expect(await activities(), isEmpty);
    });
  });

  group('data from other apps', () {
    setUp(() => StorageService.upsertDatedWeight(WeightEntry(daysAgo(40), 80)));

    test('is off at first', () async {
      expect(await StorageService.getHealthApps(), isFalse);
      await StorageService.setHealthApps(true);
      expect(await StorageService.getHealthApps(), isTrue);
      expect(await StorageService.getLastHealthDay(), isNull);
    });

    test('is added to what was logged', () async {
      await StorageService.saveActivity(ActivityEntry(day: daysAgo(1), activity: running, effort: running.usual, minutes: 30));
      await StorageService.saveHealthData(
        steps: {dayBefore(3): 9500, dayBefore(0): 400},
        sessions: [
          aSession(swimming, days: 2, minutes: 60, kcal: 400, includesRest: true),
          aSession(cycling, days: 2, hour: 15, minutes: 60, kcal: 400),
          aSession(otherActivity, days: 1, otherName: 'Golf', minutes: 90),
        ],
      );
      final all = await activities();
      expect(all.map((entry) => entry.name), ['Walking', 'Swimming', 'Cycling', 'Running', 'Golf', 'Walking']);
      expect(all.map((entry) => entry.kcal), [253, 320, 400, 300, null, 11],
          reason: '95 minutes of steps, and swimming without the 80 kcal of an hour at rest');
      expect(all.first.extraKcal, 53, reason: '2000 more steps than usual');
      expect([all[1].app, all[1].isMeasured, all[4].isMeasured], ['Samsung Health', true, false]);
      expect(StorageService.dayKey((await StorageService.getLastHealthDay())!), StorageService.dayKey(daysAgo(0)));
    });

    test('is replaced by what the user makes of it, also when it is read again', () async {
      final golf = aSession(otherActivity, otherName: 'Golf', minutes: 90);
      Future<bool> read() => StorageService.saveHealthData(sessions: [golf, aSession(running, hour: 18, kcal: 300)]);
      expect(await read(), isTrue);
      final [first, run] = await activities();
      await StorageService.saveActivity(ActivityEntry(
        day: first.day,
        activity: first.activity,
        otherName: first.otherName,
        minutes: 80,
        kcal: 350,
        isMeasured: true,
        healthId: first.healthId,
      ));
      expect(await read(), isFalse);
      final own = (await activities()).first;
      expect([own.name, own.minutes, own.kcal, own.id, own.app], ['Golf', 80, 350, isNotNull, null]);

      await StorageService.deleteActivity(run);
      expect(await read(), isFalse);
      expect((await activities()).map((entry) => entry.name), ['Golf']);
      await StorageService.restoreActivity(run);
      expect((await activities()).map((entry) => entry.name), ['Golf', 'Running']);
      await StorageService.deleteActivity(own);
      await StorageService.restoreActivity(own);
      expect((await activities()).map((entry) => entry.name), ['Golf', 'Running']);
    });

    test('is updated on the days that were read', () async {
      Future<bool> read(Map<DateTime, int>? steps, List<HealthSession>? sessions) =>
          StorageService.saveHealthData(steps: steps, sessions: sessions);
      final early = aSession(running, days: 5), late = aSession(running, days: 1), later = aSession(cycling, days: 1, hour: 18);
      expect(await read({dayBefore(5): 3000, dayBefore(1): 4000}, [early, late]), isTrue);
      expect(await read({dayBefore(1): 4000}, [late]), isFalse);
      expect(await read({dayBefore(1): 4100}, [late]), isTrue);
      expect(await read({dayBefore(1): 4100}, [late, later]), isTrue);
      expect((await activities()).map((entry) => entry.name), ['Walking', 'Running', 'Walking', 'Running', 'Cycling']);

      // deleted in the other app, while it still has steps of that day
      expect(await read({dayBefore(1): 4100}, [later]), isTrue);
      expect((await activities()).map((entry) => entry.name), ['Walking', 'Running', 'Walking', 'Cycling']);
      // not allowed any more
      expect(await read(null, null), isFalse);
      expect(await activities(), hasLength(4));
    });
  });

  test('weekly training can be saved, changed and deleted', () async {
    Future<List<TrainingEntry>> week() async => (await StorageService.getBodyAnalysis()).trainingWeek;
    await StorageService.saveTraining(TrainingEntry(activity: weightLifting, effort: weightLifting.usual!, timesPerWeek: 3, minutes: 60));
    await StorageService.saveTraining(TrainingEntry(activity: running, effort: running.usual!, timesPerWeek: 2, minutes: 30));
    final [lifting, jogging] = await week();
    expect([lifting.activity, lifting.effort, lifting.timesPerWeek, lifting.minutes], [weightLifting, weightLifting.usual, 3, 60]);
    await StorageService.saveTraining(
        TrainingEntry(id: jogging.id, activity: cycling, effort: cycling.efforts.first, timesPerWeek: 1, minutes: 90));
    expect((await week()).map((entry) => entry.activity), [weightLifting, cycling]);
    await StorageService.deleteTraining(lifting.id!);
    expect((await week()).single.minutes, 90);
  });

  test('clearing removes everything and restores the defaults', () async {
    await savePushTemplate();
    await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(80, 5)])]);
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 80));
    await StorageService.saveCalories(CalorieEntry(daysAgo(0), 2000));
    await StorageService.saveProfile(const BodyProfile(heightCm: 180));
    await StorageService.saveReminders(const ReminderSettings(weighIn: 480));
    await StorageService.saveMealTimes(const [MealTime(MealKind.lunch, 720)]);
    await StorageService.saveActivity(ActivityEntry(day: daysAgo(0), activity: running, effort: running.usual, minutes: 30));
    await StorageService.saveTraining(TrainingEntry(activity: running, effort: running.usual!, timesPerWeek: 2, minutes: 30));
    await StorageService.setHealthApps(true);
    await StorageService.saveHealthData(steps: {dayBefore(0): 9000}, sessions: [aSession(cycling)]);
    await StorageService.clearAll();
    expect(await activities(), isEmpty);
    expect(await StorageService.getHealthApps(), isFalse);
    expect(await StorageService.getLastHealthDay(), isNull);
    expect((await StorageService.getBodyAnalysis()).trainingWeek, isEmpty);
    expect(await StorageService.getWorkoutDays(), isEmpty);
    expect(await StorageService.getWorkoutTemplates(), isEmpty);
    expect(await StorageService.getWeights(), isEmpty);
    expect(await StorageService.getCalories(), isEmpty);
    expect((await StorageService.getProfile()).isEmpty, isTrue);
    expect((await StorageService.getReminders()).isEmpty, isTrue);
    expect(await StorageService.getMealTimes(), MealTime.recommended);
  });

  test('the recommended meals are used until there is an own schedule', () async {
    expect(await StorageService.getMealTimes(), MealTime.recommended);
    await StorageService.saveMealTimes(const [MealTime(MealKind.dinner, 1200), MealTime(MealKind.lunch, 720)]);
    expect(await StorageService.getMealTimes(), const [MealTime(MealKind.lunch, 720), MealTime(MealKind.dinner, 1200)]);
    await StorageService.saveMealTimes(const []);
    expect(await StorageService.getMealTimes(), MealTime.recommended);
  });

  group('undoing', () {
    /// Everything in the database, and the order in which the workouts are shown.
    Future<Map<String, List<String>>> dump() async {
      final db = AppDatabase.instance;
      return {
        for (final table in db.allTables)
          table.actualTableName: [
            for (final row in await db.customSelect('SELECT * FROM "${table.actualTableName}"').get()) '${row.data}',
          ]..sort(),
        'order': [for (final workout in await StorageService.getWorkoutInstancesForDate(daysAgo(0))) workout.id],
      };
    }

    setUp(() async {
      await StorageService.setUnit(WeightUnit.lb); // weights are converted when they are shown
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(3), 80));
      for (final id in ['first', 'second']) {
        await logWorkout(daysAgo(0), id: id, finished: id == 'first', [
          anExercise('Bench', [aSet(132.3, 5), aSet(137.8, 4)]),
          anExercise('Dips', []),
          anExercise('Plank', [SetEntry(weightKg: 0, reps: 1, durationSeconds: 60)]),
        ]);
      }
      // a time the user entered
      final entry = (await StorageService.getCaloriePlan()).activities.firstWhere((entry) => entry.workoutId == 'first');
      await StorageService.saveActivity(ActivityEntry(
        day: entry.day, activity: entry.activity, effort: entry.effort, minutes: 77, kcal: 345, isMeasured: true, workoutId: 'first'));
    });

    test('a deleted workout brings back everything', () async {
      final before = await dump();
      final undo = await StorageService.deleteWorkoutInstance('first');
      expect((await StorageService.getCaloriePlan()).activities, hasLength(1));
      await undo();
      expect(await dump(), before);
    });

    test('deleted exercises brings them back in their place', () async {
      final before = await dump();
      final undoBench = await StorageService.deleteWorkoutExercise('first', 0);
      final undoPlank = await StorageService.deleteWorkoutExercise('first', 1);
      final left = (await StorageService.getWorkoutInstancesForDate(daysAgo(0))).first;
      expect(left.exercises.single.name, 'Dips');
      await undoPlank();
      await undoBench();
      expect(await dump(), before);
    });
  });
}
