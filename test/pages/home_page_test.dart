import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  testWidgets('a new user can enter a weight and a goal', (tester) async {
    await startApp(tester);
    expect(find.textContaining('Log a workout with weights'), findsOneWidget);
    await tap(tester, find.text('Input Weight & Goal'));
    await tap(tester, find.text('Save'));
    expect(find.text('Enter your weight'), findsOneWidget);
    await type(tester, field('Current Weight (kg)'), '80,5');
    await type(tester, field('Weight Goal (kg)'), '75');
    await tap(tester, find.text('Save'));
    expect((await StorageService.getWeights()).single.weight, 80.5);
    expect(await StorageService.getWeightGoal(), 75);
    expect(find.text('80.5'), findsOneWidget);
    expect(find.text('0% to goal'), findsOneWidget);
  });

  testWidgets('the goal stays when only a weight is logged', (tester) async {
    await StorageService.setUnit(WeightUnit.lb);
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(1), 80));
    await StorageService.saveWeightGoal(75);
    await startApp(tester);
    expect(find.text('Goal 165.3 lb'), findsOneWidget);
    await tap(tester, find.byTooltip('Log weight'));
    expect(find.text('Leave empty to keep 165.3 lb.'), findsOneWidget);
    await type(tester, field('Current Weight (lb)'), '174');
    await tap(tester, find.text('Save'));
    expect((await StorageService.getWeights()).last.weight, closeTo(78.93, 0.01));
    expect(await StorageService.getWeightGoal(), 75);
  });

  testWidgets('calories are added up during the day and can be corrected', (tester) async {
    await startApp(tester);
    expect(find.text('Nothing logged yet'), findsOneWidget);
    final log = find.byTooltip('Log calories');

    await tap(tester, log);
    await tap(tester, find.text('Save'));
    expect(find.text('Enter a valid number'), findsOneWidget);
    await type(tester, field('Calories eaten (kcal)'), '600');
    await tap(tester, find.text('Save'));
    expect(find.text('600'), findsWidgets);

    await tap(tester, log);
    await type(tester, field('Add (kcal)'), '850');
    await tap(tester, find.text('Save'));
    expect((await StorageService.getCalories()).single.kcal, 1450);

    await tap(tester, log);
    await type(tester, field('Eaten so far (kcal)'), '1400');
    await tap(tester, find.text('Save'));
    expect((await StorageService.getCalories()).single.kcal, 1400);
  });

  testWidgets('the calorie goal shows what is left', (tester) async {
    await StorageService.saveCalories(CalorieEntry(DateTime.now(), 1800));
    await startApp(tester);
    await tap(tester, find.text('Set goal').first);
    await type(tester, field('Per day (kcal)'), '2400');
    await tap(tester, find.text('Save'));
    expect(await StorageService.getCalorieGoal(), 2400);
    expect(find.text('600 kcal left'), findsOneWidget);
    expect(find.text('75% of goal'), findsOneWidget);

    await StorageService.saveCalories(CalorieEntry(DateTime.now(), 2500));
    await tap(tester, find.text('Stats'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('100 kcal over'), findsOneWidget, reason: 'updated when coming back');
  });

  testWidgets('calories can be shown as days or weekly averages', (tester) async {
    for (var days = 0; days < 21; days++) {
      await StorageService.saveCalories(CalorieEntry(daysAgo(days), 2000));
    }
    await startApp(tester);
    String label(DateTime date) => '${date.month}/${date.day}';
    final monday = daysAgo(DateTime.now().weekday - 1 + 7);
    expect(find.text(label(daysAgo(6))), findsOneWidget);
    await tap(tester, find.text('Weeks'));
    expect(find.text(label(monday)), findsOneWidget);
  });

  testWidgets('the menu opens every page', (tester) async {
    for (final size in const [Size(390, 844), Size(1200, 800)]) {
      await startApp(tester, size: size);
      for (final page in ['Workouts', 'Stats', 'Settings']) {
        final settingsIcon = find.byTooltip('Settings');
        await tap(tester, page == 'Settings' && size.width < 800 ? settingsIcon : find.text(page));
        expect(find.descendant(of: find.byType(AppBar), matching: find.text(page)), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('the recommendation is based on the best set', (tester) async {
    await logWorkout(daysAgo(1), [anExercise('Bench', [aSet(60, 10), aSet(80, 6)])]);
    await startApp(tester);
    expect(find.textContaining('6 reps with 80.0 kg. Try 82.5 kg next.'), findsOneWidget);
  });
}
