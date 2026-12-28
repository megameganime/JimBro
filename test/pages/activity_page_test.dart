import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  late FakeNotifications notifications;
  setUpAll(loadFonts);
  setUp(() => notifications = useEmptyApp());

  Future<List<ActivityEntry>> saved() async => (await StorageService.getCaloriePlan()).activities;

  Future<void> choose(WidgetTester tester, String label, String option) async {
    await tap(tester, find.widgetWithText(InputDecorator, label));
    await tester.scrollUntilVisible(find.text(option), 60, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  testWidgets('an activity can be logged, changed and deleted', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(3), 80));
    await startApp(tester);
    await tap(tester, find.text('Activity'));
    await tap(tester, find.text('Log activity'));
    await tap(tester, find.text('Save'));
    expect(find.text('Enter the minutes'), findsOneWidget);
    await type(tester, field('Minutes'), '30');
    expect(find.text('About 300'), findsOneWidget, reason: 'running is the first suggestion');
    await choose(tester, 'Activity', 'Swimming');
    expect(find.text('About 192'), findsOneWidget);
    await choose(tester, 'Effort', 'Fast laps');
    expect(find.text('About 352'), findsOneWidget);
    await tap(tester, find.text('Save'));
    expect(find.text('352'), findsOneWidget);
    expect(find.text('352 kcal'), findsOneWidget);
    expect(find.text('Fast laps, 30 min'), findsOneWidget);

    await tap(tester, find.text('Swimming'));
    await type(tester, field('Burned (kcal)'), '410');
    await tap(tester, find.text('Save'));
    expect((await saved()).single.kcal, 410);

    // the same again is quicker
    await tap(tester, find.text('Log activity'));
    expect(find.text('Fast laps'), findsOneWidget);
    await tap(tester, find.text('Cancel'));

    await tap(tester, find.text('Swimming'));
    await tap(tester, find.text('Delete'));
    expect(find.text('Swimming'), findsNothing);
    expect(await saved(), isEmpty);
  });

  testWidgets('cardio has a score of its own, compared with the last time', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(9), 80));
    for (final (days, minutes) in [(7, 20), (0, 30)]) {
      await StorageService.saveActivity(
          ActivityEntry(day: daysAgo(days), activity: running, effort: running.usual, minutes: minutes));
    }
    await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(80, 8)])]);
    await startApp(tester, size: const Size(390, 1600));
    await tap(tester, find.text('Activity'));
    expect(find.text('Cardio score 255'), findsOneWidget);
    expect(find.text('85'), findsOneWidget, reason: 'better than last time');
    expect(find.text('Cardio score 170'), findsOneWidget);
    expect(find.textContaining('Cardio score'), findsNWidgets(2), reason: 'not for the workout');
    await tap(tester, find.text('Cardio score 255'));
    expect(find.textContaining("isn't part of the score of your workouts"), findsOneWidget);
  });

  testWidgets('something else needs its calories', (tester) async {
    await startApp(tester);
    await tap(tester, find.text('Activity'));
    await tap(tester, find.text('Log activity'));
    await type(tester, field('Minutes'), '30');
    expect(find.text('Log your weight to see the calories.'), findsOneWidget);
    await tap(tester, find.text('Save'));
    expect(find.text('Needs your weight'), findsOneWidget);
    await tap(tester, find.text('Log activity'));
    await choose(tester, 'Activity', 'Other');
    expect(find.text('Log your weight to see the calories.'), findsNothing);
    await type(tester, field('Minutes'), '40');
    await tap(tester, find.text('Save'));
    expect(find.text('Enter the calories'), findsOneWidget);
    await type(tester, field('Burned (kcal)'), '150');
    await tap(tester, find.text('Save'));
    expect(find.text('150 kcal'), findsOneWidget);

    // it can say what it was, which is suggested the next time
    await tap(tester, find.text('Other'));
    await type(tester, field('Name (optional)'), 'Paddling');
    await tap(tester, find.text('Save'));
    expect(find.text('Paddling'), findsOneWidget);
    await tap(tester, find.text('Log activity'));
    await type(tester, field('Name (optional)'), 'pad');
    await tap(tester, find.text('Paddling').last);
    await type(tester, field('Minutes'), '20');
    await type(tester, field('Burned (kcal)'), '80');
    await tap(tester, find.text('Save'));
    expect((await saved()).map((entry) => entry.name), containsAll(['Running', 'Paddling']));
    expect(find.text('Paddling'), findsNWidgets(2));
  });

  group('with data from other apps', () {
    setUp(() async {
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(40), 80));
      await StorageService.saveProfile(const BodyProfile(dailyLife: DailyLife.sitting));
      await StorageService.setHealthApps(true);
      healthApps.state = HealthAccess.allowed;
    });

    testWidgets('all steps count as burned, but only those above a usual day can be eaten', (tester) async {
      await StorageService.saveCalorieGoal(2000);
      healthApps.counted = {dayBefore(0): 1047};
      await HealthSync.instance.update();
      await startApp(tester);
      expect(find.text('28'), findsOneWidget, reason: 'on the home page');
      await tap(tester, find.text('What to eat'));
      expect(find.text('Goal 2000 kcal'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      healthApps.counted = {dayBefore(0): 8000};
      await HealthSync.instance.update();
      await startApp(tester);
      expect(find.text('213'), findsOneWidget);
      await tap(tester, find.text('What to eat'));
      expect(find.text('Goal 2000 + 80 of 213 burned'), findsOneWidget);
    });

    testWidgets('steps and activities are there without counting anything twice', (tester) async {
      healthApps
        ..counted = {dayBefore(0): 9000, dayBefore(1): 3000, dayBefore(2): 10800}
        ..recorded = [
          aSession(running, kcal: 250, steps: 3000),
          aSession(weightLifting, days: 1, minutes: 62, kcal: 327),
          aSession(walking, days: 2, minutes: 60, kcal: 300, steps: 6600),
        ];
      await logWorkout(daysAgo(1), [anExercise('Bench', [aSet(80, 8)])]);
      await startApp(tester, size: const Size(390, 1600));
      await tap(tester, find.text('Activity'));

      expect(find.text('9000 steps'), findsOneWidget);
      expect(find.text('160 kcal'), findsOneWidget, reason: '6000 steps, without those of the run');
      expect(find.text('410'), findsOneWidget, reason: 'burned today');
      expect(find.text('Samsung Health, 30 min'), findsOneWidget);
      expect(find.text('Your workout, Samsung Health, 1 h 2 min'), findsOneWidget);
      expect(find.text('327 kcal'), findsOneWidget);
      expect(find.text('3000 steps'), findsOneWidget);
      expect(find.text('10800 steps'), findsOneWidget);
      expect(find.text('412 kcal'), findsOneWidget);
      expect(find.text('In your steps'), findsOneWidget);
    });

    testWidgets('an activity can be completed, deleted and brought back', (tester) async {
      healthApps.recorded = [aSession(otherActivity, otherName: 'Golf', minutes: 90), aSession(running, hour: 18, kcal: 300)];
      await startApp(tester);
      await tap(tester, find.text('Activity'));
      expect(find.text('Calories unknown'), findsOneWidget);
      await tap(tester, find.text('Golf'));
      await type(tester, field('Burned (kcal)'), '350');
      await tap(tester, find.text('Save'));
      expect(find.text('Golf'), findsOneWidget);
      expect(find.text('350 kcal'), findsOneWidget);
      expect(find.text('650'), findsOneWidget);

      // saving without a change keeps following the other app
      await tap(tester, find.text('Running'));
      await tap(tester, find.text('Save'));
      expect((await saved()).last.healthId, isNotNull);

      await tap(tester, find.text('Running'));
      await tap(tester, find.text('Delete'));
      expect(find.text('Running'), findsNothing);
      expect(find.text('Deleted Running'), findsOneWidget);
      await tap(tester, find.text('Undo'));
      expect(find.text('Running'), findsOneWidget);
      expect(find.text('650'), findsOneWidget);
    });

    testWidgets('new steps appear on the home page too', (tester) async {
      await StorageService.saveCalorieGoal(2000);
      await startApp(tester);
      expect(find.text('213'), findsNothing);
      healthApps.counted = {dayBefore(0): 8000};
      await HealthSync.instance.update();
      await tester.pumpAndSettle();
      expect(find.text('213'), findsOneWidget);
      await tap(tester, find.text('Stats'));
      expect(find.textContaining('213 kcal'), findsWidgets);
    });
  });

  testWidgets('workouts count by themselves and can be corrected', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(3), 80));
    await logWorkout(daysAgo(0), [
      anExercise('Bench', [for (var i = 0; i < 10; i++) aSet(80, 8)]),
    ]);
    await startApp(tester);
    await tap(tester, find.text('Activity'));
    expect(find.text('Your workout, 30 min'), findsOneWidget);
    expect(find.text('100 kcal'), findsOneWidget);

    // saving without a change keeps following the workout
    await tap(tester, find.text('Weight lifting'));
    expect(find.byTooltip('Pick date'), findsNothing);
    await tap(tester, find.text('Save'));
    expect((await saved()).single.id, isNull);

    await tap(tester, find.text('Weight lifting'));
    await type(tester, field('Minutes'), '60');
    await choose(tester, 'Effort', 'Heavy squats or deadlifts');
    await tap(tester, find.text('Save'));
    expect(find.text('Your workout, 1 h'), findsOneWidget);
    expect(find.text('320 kcal'), findsOneWidget);

    await tap(tester, find.text('Weight lifting'));
    await tap(tester, find.text('Use estimate'));
    expect(find.text('100 kcal'), findsOneWidget);
  });

  testWidgets('earlier activities are listed by day', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(40), 80));
    for (final days in [0, 3, 30, 31]) {
      await StorageService.saveActivity(ActivityEntry(day: daysAgo(days), activity: running, effort: running.usual, minutes: 10 + days));
    }
    await startApp(tester, size: const Size(390, 1600));
    await tap(tester, find.text('Activity'));
    expect(find.text('100'), findsOneWidget, reason: 'burned today');
    for (final days in [0, 3, 30]) {
      expect(find.textContaining(', ${10 + days} min'), findsOneWidget);
    }
    expect(find.textContaining(', 41 min'), findsNothing);
  });

  testWidgets('going over the goal offers ways to burn it, which can be logged', (tester) async {
    await StorageService.saveCalorieGoal(2000);
    await StorageService.upsertDatedWeight(WeightEntry(DateTime.now(), 80));
    await StorageService.saveReminders(const ReminderSettings(burn: 600));
    await startApp(tester, size: const Size(390, 1600));
    expect(find.text('Burn it off'), findsNothing);
    await tap(tester, find.byTooltip('Log food'));
    await type(tester, field('Calories (kcal)'), '2300');
    await tap(tester, find.text('Save'));
    expect(find.text('What to eat'), findsNothing);
    expect(notifications.planned.single.title, startsWith('300 kcal over'));

    await tap(tester, find.text('Burn it off'));
    expect(find.text('300'), findsOneWidget);
    for (final activity in burnSuggestions) {
      expect(find.text(activity.name), findsOneWidget);
    }
    expect(find.text('2 × 45 min'), findsOneWidget, reason: 'weight lifting');
    expect(find.text('Estimated for 80.0 kg. Spread the sessions over several days.'), findsOneWidget);

    await tap(tester, find.byTooltip('Log Running'));
    expect(find.text('30'), findsOneWidget);
    await tap(tester, find.text('Save'));
    expect(find.text('Burn it off'), findsNothing);
    expect(notifications.planned, isEmpty, reason: 'there is nothing left to burn');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('300'), findsOneWidget, reason: 'burned today');
    expect(find.text('Activity'), findsOneWidget);
  });

  testWidgets('each period can be chosen', (tester) async {
    await StorageService.saveCalorieGoal(2000);
    await StorageService.upsertDatedWeight(WeightEntry(DateTime.now(), 80));
    await StorageService.saveCalories(CalorieEntry(DateTime.now(), 2300));
    await StorageService.saveCalories(CalorieEntry(daysAgo(1), 2600));
    await startApp(tester);
    await tap(tester, find.text('Burn it off'));
    expect(find.text('300'), findsOneWidget);
    await tap(tester, find.widgetWithText(ChoiceChip, 'Yesterday'));
    expect(find.text('600'), findsOneWidget);
  });

  testWidgets('ways to burn calories need a weight and follow the unit', (tester) async {
    await StorageService.saveCalorieGoal(2000);
    await StorageService.saveCalories(CalorieEntry(DateTime.now(), 2100));
    await StorageService.setUnit(WeightUnit.lb);
    await startApp(tester);
    await tap(tester, find.text('Burn it off'));
    expect(find.textContaining('Log your weight'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await StorageService.upsertDatedWeight(WeightEntry(DateTime.now(), 80));
    await tap(tester, find.text('Burn it off'));
    expect(find.text('Estimated for 176.4 lb.'), findsOneWidget);
    expect(find.text('3.5–3.9 mph'), findsOneWidget);
  });

  testWidgets('under 18 nobody is told to burn calories, but activities can be logged', (tester) async {
    await StorageService.saveCalorieGoal(2000);
    await StorageService.saveCalories(CalorieEntry(DateTime.now(), 2600));
    await StorageService.saveProfile(BodyProfile(birthDate: daysAgo(15 * 365)));
    await startApp(tester);
    expect(find.text('600 kcal over'), findsOneWidget);
    expect(find.text('Burn it off'), findsNothing);
    await tap(tester, find.text('Activity'));
    expect(find.text('Log activity'), findsOneWidget);
    expect(find.text('Burn it off'), findsNothing);
  });
}
