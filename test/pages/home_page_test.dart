import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/home_card.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  testWidgets('the weight card says how fast it goes', (tester) async {
    for (var days = 28; days >= 0; days -= 7) {
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(days), 80 + days / 14));
    }
    await StorageService.saveWeightGoal(75);
    await StorageService.saveProfile(BodyProfile(birthDate: DateTime(1990), gender: Gender.male, heightCm: 180));
    await startApp(tester);
    expect(find.text('-0.5 kg per week'), findsOneWidget);
    LineChartData chart() => tester.widget<LineChart>(find.byType(LineChart).first).data;
    expect(chart().extraLinesData.horizontalLines, isEmpty, reason: 'it would press the trend flat');
    await StorageService.saveWeightGoal(78);
    await tester.pumpWidget(const SizedBox());
    await startApp(tester);
    expect(chart().extraLinesData.horizontalLines.single.y, 78);
    await StorageService.saveWeightGoal(75);
    await tester.pumpWidget(const SizedBox());
    await startApp(tester);
    final inTenWeeks = DateTime(daysAgo(0).year, daysAgo(0).month, daysAgo(0).day + 70);
    expect(find.text('75.0 kg around ${Formats.date(inTenWeeks)}'), findsOneWidget);
  });

  testWidgets('a new user can enter a weight and a goal', (tester) async {
    await startApp(tester);
    expect(find.textContaining('Log exercises that have a target'), findsOneWidget);
    await tap(tester, find.text('Input Weight & Goal'));
    await tap(tester, find.text('Save'));
    expect(find.text('Enter your weight'), findsOneWidget);
    await type(tester, field('Current Weight (kg)'), '80,5');
    await type(tester, field('Weight Goal (kg)'), '75');
    await tap(tester, find.text('Save'));
    expect((await StorageService.getWeights()).single.weight, 80.5);
    expect(await StorageService.getWeightGoal(), 75);
    expect(find.text('80.5'), findsWidgets, reason: 'on the card, and next to the chart');
    expect(find.text('0% to goal'), findsOneWidget);
  });

  testWidgets('the goal stays when only a weight is logged', (tester) async {
    await StorageService.setUnit(WeightUnit.lb);
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(1), 80));
    await StorageService.saveWeightGoal(75);
    await startApp(tester);
    expect(find.text('Goal 165.3 lb'), findsOneWidget);
    await tap(tester, find.byTooltip('Log weight or change goal'));
    await type(tester, field('Current Weight (lb)'), '174');
    await tap(tester, find.text('Save'));
    expect((await StorageService.getWeights()).last.weight, closeTo(78.93, 0.01));
    expect(await StorageService.getWeightGoal(), 75);
  });

  testWidgets('calories are added up during the day and can be corrected', (tester) async {
    await startApp(tester);
    expect(find.text('Nothing logged yet'), findsOneWidget);
    final log = find.byTooltip('Log food');

    await tap(tester, log);
    await tap(tester, find.text('Save'));
    expect(find.text('Enter a valid number'), findsOneWidget);
    await type(tester, field('Calories (kcal)'), '600');
    await tap(tester, find.text('Save'));
    expect(find.text('600'), findsWidgets);

    await tap(tester, log);
    await type(tester, field('Calories (kcal)'), '850');
    await tap(tester, find.text('Save'));
    expect((await StorageService.getCalories()).single.kcal, 1450);

    await tap(tester, find.text('1450').first);
    await tap(tester, find.text('850 kcal'));
    await type(tester, field('Calories (kcal)'), '800');
    await tap(tester, find.text('Save'));
    expect((await StorageService.getCalories()).single.kcal, 1400);
  });

  testWidgets('the calorie goal shows what is left', (tester) async {
    await StorageService.saveCalories(CalorieEntry(DateTime.now(), 1800));
    await startApp(tester);
    await tap(tester, find.byTooltip('Goal for eating'));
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

  testWidgets('the recommendation is based on the last sets and the target', (tester) async {
    await logWorkout(daysAgo(1), [
      Exercise(id: 'bench', name: 'Bench', sets: [aSet(60, 10), aSet(80, 8)], target: '2 sets of 6–8 reps'),
      anExercise('Dips', [aSet(0, 12)]),
    ]);
    await startApp(tester);
    final card = find.byKey(const ValueKey(HomeCard.recommendation));
    Finder inCard(String text) => find.descendant(of: card, matching: find.text(text));
    expect(inCard('6 reps • 82.5 kg'), findsOneWidget);
    expect(inCard('Dips'), findsNothing);
    await tap(tester, inCard('Bench'));
    expect(find.text('Weight step: 2.5 kg'), findsOneWidget);
  });

  group('cards', () {
    List<HomeCard> shown(WidgetTester tester) {
      double top(HomeCard card) => tester.getTopLeft(find.byKey(ValueKey(card))).dy;
      return [...HomeCard.values]..sort((a, b) => top(a).compareTo(top(b)));
    }

    testWidgets('start with calories burned, calories eaten and weight', (tester) async {
      await startApp(tester);
      expect(shown(tester).take(3), [HomeCard.burned, HomeCard.eaten, HomeCard.weight]);
    });

    testWidgets('can be moved, and stay there', (tester) async {
      await startApp(tester);
      await tap(tester, find.text('Change order'));
      final handles = find.byIcon(Icons.drag_handle);
      final gesture = await tester.startGesture(tester.getCenter(handles.at(2)));
      await tester.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, -14));
        await tester.pump(const Duration(milliseconds: 20));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Done'));
      const moved = [HomeCard.weight, HomeCard.burned, HomeCard.eaten, HomeCard.plan, HomeCard.recommendation];
      expect(shown(tester), moved);
      expect(await StorageService.getHomeOrder(), moved);

      await tap(tester, find.text('Stats'));
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(shown(tester), moved);
    });

    test('that are new come last', () {
      expect(HomeCard.decode('weight,removed,eaten'),
          [HomeCard.weight, HomeCard.eaten, HomeCard.burned, HomeCard.plan, HomeCard.recommendation]);
      expect(HomeCard.decode(''), HomeCard.values);
    });
  });

  group('without opening the settings', () {
    Future<void> logWeight() async {
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 80));
      await StorageService.saveWeightGoal(75);
    }

    testWidgets('a tap on the unit switches it', (tester) async {
      await logWeight();
      await startApp(tester);
      await tap(tester, find.byTooltip('Units: kg (tap to switch to lb)'));
      expect(await StorageService.getUnit(), WeightUnit.lb);
      expect(find.text('176.4'), findsOneWidget);
      expect(find.text('Goal 165.3 lb'), findsOneWidget);
    });

    testWidgets('the first weight can be in pounds', (tester) async {
      await startApp(tester);
      await tap(tester, find.text('Input Weight & Goal'));
      await tap(tester, find.text('lb'));
      await type(tester, field('Current Weight (lb)'), '176.4');
      await tap(tester, find.text('Save'));
      expect((await StorageService.getWeights()).single.weight, closeTo(80, 0.1));
      expect(await StorageService.getUnit(), WeightUnit.lb);
    });

    testWidgets('a tap on a number logs or lists it, and one on the bar changes the goal', (tester) async {
      await logWeight();
      await StorageService.saveCalories(CalorieEntry(DateTime.now(), 1234));
      await StorageService.saveCalorieGoal(2000);
      await StorageService.saveBurnGoal((kcal: 500, weekly: false));
      await startApp(tester);
      for (final (shown, dialog) in [
        ('766 kcal left', 'Per day (kcal)'),
        ('500 kcal left', 'Per day (kcal)'),
        ('80.0', 'Current Weight (kg)'),
        ('0% to goal', 'Weight Goal (kg)'),
      ]) {
        await tap(tester, find.text(shown).first); // charts can show the same number
        expect(field(dialog), findsOneWidget, reason: shown);
        await tap(tester, find.text('Cancel'));
      }
      await tap(tester, find.text('1234').first);
      expect(find.text('Without a meal'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, find.text('0').first);
      expect(find.text('Log activity'), findsOneWidget);
    });

    testWidgets('reminders open from the card they are about', (tester) async {
      await logWeight();
      await startApp(tester);
      await tap(tester, find.byTooltip('Weigh-in reminder'));
      expect(find.text('Burn calories'), findsNothing);
      await tap(tester, find.text('Daily weigh-in'));
      expect(find.byTooltip('Weigh-in time'), findsOneWidget);
      await tap(tester, find.text('Done'));
      expect((await StorageService.getReminders()).weighIn, 8 * 60);

      await tap(tester, find.byTooltip('Meal reminders'));
      expect(find.text('Daily weigh-in'), findsNothing);
      await tap(tester, find.text('Meals'));
      await tap(tester, find.text('Done'));
      final reminders = await StorageService.getReminders();
      expect((reminders.weighIn, reminders.meals), (8 * 60, true), reason: 'the other one stays');
      expect(find.byIcon(Icons.notifications_active), findsNWidgets(2));
    });

    testWidgets('logged weights and the theme can be changed', (tester) async {
      await logWeight();
      await startApp(tester);
      await tap(tester, find.byTooltip('Light theme'));
      expect(await StorageService.getDarkMode(), isFalse);
      expect(find.byTooltip('Dark theme'), findsOneWidget);
      await tap(tester, find.byTooltip('Edit logged weights'));
      expect(find.byTooltip('Edit selected'), findsOneWidget);
    });
  });
}
