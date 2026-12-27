import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

Future<void> _burn(int kcal, {int days = 0}) => StorageService.saveActivity(
    ActivityEntry(day: daysAgo(days), activity: running, effort: running.usual, minutes: 30, kcal: kcal, isMeasured: true));

void main() {
  setUp(useEmptyApp);

  testWidgets('a workout counts with every set, before it is finished', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(3), 80));
    await logWorkout(daysAgo(0), [
      anExercise('Bench', [for (var i = 0; i < 10; i++) aSet(80, 8)]),
      anExercise('Dips', []),
    ]);
    await startApp(tester);
    expect(find.text('100'), findsOneWidget);

    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text('2 exercise(s)'));
    await tap(tester, find.text('Edit'));
    await tap(tester, find.text('Add Set').last);
    await type(tester, field('Reps').last, '12');
    await tap(tester, find.text('Save Changes'));
    expect((await StorageService.getWorkoutInstancesForDate(DateTime.now())).single.isFinished, isFalse);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('110'), findsOneWidget, reason: '11 sets');
  });

  testWidgets('the goal can be for a day', (tester) async {
    await _burn(300);
    await startApp(tester);
    await tap(tester, find.byTooltip('Goal for burning'));
    await tap(tester, find.text('Save'));
    expect(find.text('Enter a valid number'), findsOneWidget);
    await type(tester, field('Per day (kcal)'), '400');
    await tap(tester, find.text('Save'));
    expect(await StorageService.getBurnGoal(), (kcal: 400, weekly: false));
    for (final text in ['400 kcal a day', '75% of goal', '100 kcal left', 'Goal 400 kcal']) {
      expect(find.text(text), findsOneWidget);
    }

    await _burn(100);
    await tap(tester, find.text('Stats'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Goal reached'), findsOneWidget, reason: 'updated when coming back');
  });

  testWidgets('the goal can be for a week, and be removed', (tester) async {
    await _burn(300);
    await _burn(5000, days: 7);
    await StorageService.saveBurnGoal((kcal: 500, weekly: false));
    await startApp(tester);
    await tap(tester, find.text('500 kcal a day'));
    await tap(tester, find.text('Week'));
    await type(tester, field('Per week (kcal)'), '2000');
    await tap(tester, find.text('Save'));
    expect(await StorageService.getBurnGoal(), (kcal: 2000, weekly: true));
    for (final text in ['300', '300 kcal this week', '1700 kcal left', 'Goal 2000 kcal']) {
      expect(find.text(text), findsOneWidget);
    }

    await tap(tester, find.text('2000 kcal a week'));
    await tap(tester, find.text('Remove goal'));
    expect(await StorageService.getBurnGoal(), isNull);
    expect(find.text('1700 kcal left'), findsNothing);
    expect(find.byTooltip('Goal for burning'), findsOneWidget);
  });

  testWidgets('without a weight it says what is missing', (tester) async {
    await startApp(tester);
    expect(find.textContaining('Log your weight'), findsNothing);
    await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(80, 8)])]);
    await tap(tester, find.text('Stats'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Log your weight to see what you burned'));
    await type(tester, field('Current Weight (kg)'), '80');
    await tap(tester, find.text('Save'));
    expect(find.textContaining('Log your weight'), findsNothing);
    expect(find.text('10'), findsOneWidget, reason: 'updated right away');
  });

  testWidgets('the card opens its own settings', (tester) async {
    healthApps.state = HealthAccess.denied;
    await startApp(tester);
    await tap(tester, find.byTooltip('Reminder to burn calories'));
    expect(find.text('Meals'), findsNothing, reason: 'only what belongs to the card');
    await tap(tester, find.text('Burn calories'));
    await tap(tester, find.text('Done'));
    expect((await StorageService.getReminders()).burn, isNotNull);
    expect(find.byIcon(Icons.notifications_active), findsOneWidget);

    await tap(tester, find.byTooltip('Steps and activities from other apps'));
    healthApps.state = HealthAccess.allowed;
    await tap(tester, find.text('Health Connect'));
    await tap(tester, find.text('Done'));
    expect(await StorageService.getHealthApps(), isTrue);
    expect(find.byIcon(Icons.watch), findsOneWidget);
  });

  testWidgets('other apps are not offered where there are none', (tester) async {
    await startApp(tester);
    expect(find.byTooltip('Steps and activities from other apps'), findsNothing);
  });

  testWidgets('underweight people get no goal', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 50));
    await StorageService.saveProfile(BodyProfile(birthDate: daysAgo(30 * 366), heightCm: 180));
    await StorageService.saveBurnGoal((kcal: 500, weekly: false));
    await startApp(tester);
    expect(find.text('Calories burned'), findsOneWidget);
    expect(find.byTooltip('Goal for burning'), findsNothing);
    expect(find.textContaining('500 kcal'), findsNothing);
  });
}
