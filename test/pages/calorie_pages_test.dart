import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  late FakeNotifications notifications;
  setUp(() => notifications = useEmptyApp());

  Future<int> eatenToday() async => (await StorageService.getCaloriePlan()).eatenToday;

  testWidgets('a suggested dish can be logged and taken back', (tester) async {
    await StorageService.saveCalorieGoal(2400);
    await StorageService.saveCalories(CalorieEntry(DateTime.now(), 600));
    await StorageService.saveReminders(const ReminderSettings(meals: true));
    await startApp(tester);
    await tap(tester, find.text('What to eat'));
    expect(find.text('1800'), findsOneWidget);
    expect(find.text('Goal 2400 kcal'), findsOneWidget);

    await tap(tester, find.byIcon(Icons.add_circle_outline).first);
    final eaten = await eatenToday();
    expect(eaten, greaterThan(650));
    expect(find.text('Logged ${eaten - 600} kcal'), findsOneWidget);
    expect(find.text('${2400 - eaten}'), findsOneWidget);
    expect(notifications.planned, isNotEmpty, reason: 'the reminders were planned again');
    await tap(tester, find.text('Undo'));
    expect(await eatenToday(), 600);

    await tap(tester, find.byIcon(Icons.add_circle_outline).first);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('$eaten'), findsOneWidget, reason: 'the home page shows it too');
  });

  testWidgets('without a goal it asks for one and recommends one', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(DateTime.now(), 80));
    await startApp(tester);
    await tap(tester, find.text('What to eat'));
    expect(find.textContaining('Set a calorie goal'), findsOneWidget);
    await tap(tester, find.text('Set calorie goal'));
    expect(find.textContaining('Recommended'), findsNothing, reason: 'body details are missing');
    await type(tester, field('Per day (kcal)'), '2100');
    await tap(tester, find.text('Save'));
    expect(find.text('2100'), findsOneWidget);

    await StorageService.saveProfile(BodyProfile(
        birthDate: daysAgo(30 * 366), gender: Gender.male, heightCm: 180, activity: ActivityLevel.moderate));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.text('2100 kcal'));
    await tap(tester, find.text('Recommended: 2750 kcal'));
    await tap(tester, find.text('Save'));
    expect(await StorageService.getCalorieGoal(), 2750);
  });

  testWidgets('going over the goal offers ways to burn it', (tester) async {
    await StorageService.saveCalorieGoal(2000);
    await StorageService.upsertDatedWeight(WeightEntry(DateTime.now(), 80));
    await startApp(tester);
    expect(find.text('Burn it off'), findsNothing);
    await tap(tester, find.byTooltip('Log calories'));
    await type(tester, field('Calories eaten (kcal)'), '2300');
    await tap(tester, find.text('Save'));
    expect(find.text('What to eat'), findsNothing);
    await tap(tester, find.text('Burn it off'));
    expect(find.text('300'), findsOneWidget);
    for (final activity in activities) {
      expect(find.text(activity.name), findsOneWidget);
    }
    expect(find.text('30 min'), findsOneWidget, reason: 'jogging');
    expect(find.text('Estimated for 80.0 kg. Spread the sessions over several days.'), findsOneWidget);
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

  testWidgets('under 18 nobody is told to burn calories', (tester) async {
    await StorageService.saveCalorieGoal(2000);
    await StorageService.saveCalories(CalorieEntry(DateTime.now(), 2600));
    await StorageService.saveProfile(BodyProfile(birthDate: daysAgo(15 * 365)));
    await startApp(tester);
    expect(find.text('600 kcal over'), findsOneWidget);
    expect(find.text('Burn it off'), findsNothing);
  });
}
