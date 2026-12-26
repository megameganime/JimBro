import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/exercise_info.dart';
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
    expect(await StorageService.getUnit(), WeightUnit.kg);
    expect(await StorageService.getWeightGoal(), isNull);
    expect(await StorageService.getCalorieGoal(), isNull);
    expect((await StorageService.getReminders()).isEmpty, isTrue);
    expect(await StorageService.getAiFeatures(), isTrue);

    await StorageService.setDarkMode(false);
    await StorageService.setUnit(WeightUnit.lb);
    await StorageService.saveWeightGoal(75);
    await StorageService.saveCalorieGoal(2200);
    await StorageService.saveReminders(const ReminderSettings(weighIn: 450, meals: true, burn: 600));
    await StorageService.setAiFeatures(false);

    expect(await StorageService.getDarkMode(), isFalse);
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
    expect(await StorageService.getStartWeight(), 82);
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
    expect((await StorageService.getLatestTopSet()), isNull);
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

  test('the best set is the heaviest of the latest workout with weights', () async {
    await logWorkout(daysAgo(3), [anExercise('Squat', [aSet(140, 5)])]);
    await logWorkout(daysAgo(1), [anExercise('Bench', [aSet(80, 8), aSet(85, 5), aSet(85, 6)])]);
    await logWorkout(daysAgo(0), [anExercise('Dips', [aSet(0, 12)])]);
    final top = await StorageService.getLatestTopSet();
    expect([top?.exercise, top?.set.weightKg, top?.set.reps], ['Bench', 85, 6]);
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
      await StorageService.deleteActivity(first.id!);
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

      await StorageService.deleteActivity(corrected.id!);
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
    await StorageService.clearAll();
    expect(await activities(), isEmpty);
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
}
