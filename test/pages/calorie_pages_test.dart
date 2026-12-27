import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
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

  testWidgets('says when a meal is too big for one dish', (tester) async {
    await StorageService.saveCalorieGoal(9000);
    await startApp(tester);
    await tap(tester, find.text('What to eat'));
    expect(find.text('No single dish has that many calories.'), findsOneWidget);
    expect(find.text('No dish fits your choices.'), findsNothing);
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
        birthDate: daysAgo(30 * 366), gender: Gender.male, heightCm: 180, dailyLife: DailyLife.someWalking));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.text('2100 kcal'));
    await tap(tester, find.text('Recommended: 2950 kcal'));
    await tap(tester, find.text('Save'));
    expect(await StorageService.getCalorieGoal(), 2950);
  });

  testWidgets('what was burned can be eaten too', (tester) async {
    await StorageService.saveCalorieGoal(2000);
    await StorageService.saveCalories(CalorieEntry(DateTime.now(), 1000));
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(3), 80));
    await logWorkout(daysAgo(0), [
      anExercise('Bench', [for (var i = 0; i < 10; i++) aSet(80, 8)]),
    ]);
    await startApp(tester);
    expect(find.text('1000 kcal left'), findsOneWidget, reason: 'this card is only about eating');
    expect(find.text('Goal 2000 kcal'), findsOneWidget);
    await tap(tester, find.text('What to eat'));
    expect(find.text('1100'), findsOneWidget);
    expect(find.text('Goal 2000 + 100 burned'), findsOneWidget);
  });
}
