import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  testWidgets('logged weights and calories can say how much to eat', (tester) async {
    Future<int?> target() async => (await StorageService.getCaloriePlan()).target;
    await StorageService.saveProfile(
        BodyProfile(birthDate: DateTime(1990), gender: Gender.male, heightCm: 180, dailyLife: DailyLife.sitting));
    await StorageService.saveCalories(CalorieEntry(daysAgo(1), 2400));
    for (var days = 28; days >= 0; days -= 2) {
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(days), 80 + 0.3 * days / 7));
    }
    await startApp(tester);
    await tap(tester, find.text('Stats'));
    await tester.scrollUntilVisible(find.text('From your logs'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('needs calories on 14 of 28 days, now 1'), findsOneWidget);

    for (var days = 1; days <= 20; days++) {
      await StorageService.saveCalories(CalorieEntry(daysAgo(days), 2400));
    }
    final formula = await target();
    await tester.pumpWidget(const SizedBox());
    await startApp(tester);
    await tap(tester, find.text('Stats'));
    await tester.scrollUntilVisible(find.text('From your logs of 20 days'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('2550–2950 kcal'), findsOneWidget);
    await tap(tester, find.text('Go by my logs'));
    expect(await target(), 2750);
    await tap(tester, find.text('Go by my logs'));
    expect(await target(), formula);
  });

  Future<void> open(WidgetTester tester) async {
    await startApp(tester, size: const Size(390, 3200));
    await tap(tester, find.text('Stats'));
  }

  testWidgets('without details it says what is needed', (tester) async {
    await open(tester);
    expect(find.text('EVERYTHING IS OPTIONAL'), findsOneWidget);
    expect(find.text('Add your weight and height to see this.'), findsOneWidget);
    expect(find.textContaining('not medical advice'), findsOneWidget);
  });

  testWidgets('entering details shows the estimates', (tester) async {
    await open(tester);
    await tap(tester, find.text('Add details'));
    await type(tester, field('Height (cm)'), '180');
    await type(tester, field('Weight (kg)'), '81');
    await type(tester, field('Neck (cm)'), '38');
    await type(tester, field('Waist (cm)'), '85');
    Future<void> choose(String label, String option) async {
      await tap(tester, find.widgetWithText(InputDecorator, label));
      await tester.tap(find.text(option).last);
      await tester.pumpAndSettle();
    }

    await choose('Gender', 'Male');
    await choose('Daily life, without training', 'Mostly sitting');
    await choose('Lifting experience', '1-3 years');
    await tap(tester, find.text('Save'));

    expect((await StorageService.getWeights()).single.weight, 81);
    final profile = await StorageService.getProfile();
    expect([profile.gender, profile.dailyLife, profile.training], [Gender.male, DailyLife.sitting, TrainingLevel.intermediate]);
    expect(find.text('25.0'), findsOneWidget);
    expect(find.text('59.9–81.0 kg'), findsOneWidget);
    expect(find.text('Body fat from your measurements'), findsOneWidget);
    expect(find.text('Keep your weight'), findsOneWidget);
    expect(find.text('Possible muscle gain per month'), findsOneWidget);
    expect(find.textContaining('Add your'), findsNothing);
  });

  testWidgets('steps from other apps replace the daily life', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(1), 80));
    await StorageService.saveProfile(const BodyProfile(bodyFatPercent: 15, dailyLife: DailyLife.physicalWork));
    await StorageService.saveHealthData(steps: {for (final days in [1, 2, 3]) dayBefore(days): 6250});
    final life = find.widgetWithText(InputDecorator, 'Daily life, without training');

    await StorageService.setHealthApps(true);
    await open(tester);
    expect(find.text('6250 steps'), findsOneWidget);
    // 370 + 21.6 x 68 kg without fat, x 1.55
    expect(find.text('2850 kcal'), findsOneWidget);
    await tap(tester, find.text('Edit details'));
    expect(life, findsNothing);
    await tap(tester, find.text('Save'));
    expect((await StorageService.getProfile()).dailyLife, DailyLife.physicalWork, reason: 'for when they are turned off');

    await StorageService.setHealthApps(false);
    await tester.pumpWidget(const SizedBox());
    await open(tester);
    expect(find.text('6250 steps'), findsNothing);
    expect(find.text('4045 kcal'), findsOneWidget, reason: 'x 2.2');
    await tap(tester, find.text('Edit details'));
    expect(life, findsOneWidget);
  });

  testWidgets('weekly training changes how much to eat', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(1), 80));
    await StorageService.saveProfile(const BodyProfile(bodyFatPercent: 15, dailyLife: DailyLife.sitting));
    await open(tester);
    // 370 + 21.6 x 68 kg without fat, x 1.45
    expect(find.text('2666 kcal'), findsOneWidget);
    expect(find.text('Without training'), findsNothing);

    await tap(tester, find.text('Add training'));
    await tap(tester, find.text('Save'));
    expect(find.text('Enter how often'), findsOneWidget);
    await type(tester, field('Times per week'), '3');
    await type(tester, field('Minutes'), '60');
    expect(find.text('+86 kcal per day'), findsOneWidget);
    await tap(tester, find.text('Save'));
    expect(find.text('Weight lifting, 3 × 60 min a week'), findsOneWidget);

    await tap(tester, find.text('Add training'));
    await type(tester, field('Times per week'), '3');
    await type(tester, field('Minutes'), '60');
    expect(find.text('+257 kcal per day'), findsOneWidget, reason: 'the same time of running');
    await tap(tester, find.text('Save'));
    expect(find.text('Without training'), findsOneWidget);
    expect(find.text('2666 kcal'), findsOneWidget);
    expect(find.text('3009 kcal'), findsOneWidget);

    await tap(tester, find.text('Running, 3 × 60 min a week'));
    await tap(tester, find.text('Delete'));
    expect(find.text('2752 kcal'), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(find.text('3009 kcal'), findsOneWidget);
  });

  testWidgets('burned calories are shown for lifting and cardio', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(60), 80));
    await logWorkout(daysAgo(1), [anExercise('Bench', [for (var i = 0; i < 20; i++) aSet(80, 8)])]);
    for (final days in [0, 1, 14]) {
      await StorageService.saveActivity(ActivityEntry(day: daysAgo(days), activity: running, effort: running.usual, minutes: 30));
    }
    await open(tester);
    expect(find.text('Weight lifting'), findsOneWidget);
    expect(find.text('200 kcal in 1 h'), findsOneWidget);
    expect(find.text('Cardio and sports'), findsOneWidget);
    expect(find.text('600 kcal in 1 h'), findsOneWidget);
    String label(DateTime date) => '${date.month}/${date.day}';
    expect(find.bySemanticsLabel('Calories burned per day'), findsOneWidget);
    expect(tester.getSemantics(find.bySemanticsLabel('Calories burned per day')).value,
        endsWith('${label(daysAgo(2))}: 0, ${label(daysAgo(1))}: 500, ${label(daysAgo(0))}: 300'));
    await tap(tester, find.text('Weeks'));
    expect(find.text('900 kcal in 1 h 30 min'), findsOneWidget);

    await tap(tester, find.widgetWithText(OutlinedButton, 'Activity'));
    await tap(tester, find.text('Running').first);
    await tap(tester, find.text('Delete'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('600 kcal in 1 h'), findsOneWidget, reason: 'updated when coming back');
  });

  testWidgets('wrong numbers are refused, and cancelling changes nothing', (tester) async {
    await StorageService.saveProfile(const BodyProfile(heightCm: 180, waistCm: 85));
    await open(tester);
    await tap(tester, find.text('Edit details'));
    await type(tester, field('Height (cm)'), '1.80');
    await type(tester, field('Hips (cm)'), 'abc');
    await tap(tester, find.text('Save'));
    expect(find.text('Check this number'), findsNWidgets(2));
    await tap(tester, find.text('Cancel'));
    expect((await StorageService.getProfile()).heightCm, 180);
  });

  testWidgets('a value can be removed, and the others are not rounded', (tester) async {
    await StorageService.setUnit(WeightUnit.lb);
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(1), 80));
    await StorageService.saveProfile(const BodyProfile(heightCm: 180, waistCm: 85));
    await open(tester);
    expect(find.text('70.9 in'), findsOneWidget);
    await tap(tester, find.text('Edit details'));
    await type(tester, field('Waist (in)'), '');
    await tap(tester, find.text('Save'));
    final profile = await StorageService.getProfile();
    expect([profile.heightCm, profile.waistCm], [180, null]);
    expect(await StorageService.getWeights(), hasLength(1), reason: 'the weight was not changed');
  });

  testWidgets('teenagers get estimates for their age', (tester) async {
    final now = DateTime.now();
    final birth = DateTime(now.year - 15, now.month, 1);
    await StorageService.saveProfile(BodyProfile(birthDate: birth, heightCm: 170, dailyLife: DailyLife.someWalking));
    await StorageService.upsertDatedWeight(WeightEntry(now, 60));
    await open(tester);
    expect(find.text('20.8'), findsOneWidget);
    expect(find.text('Add your gender to see more.'), findsOneWidget);
    expect(find.text('Compared with your age'), findsNothing);

    await StorageService.saveProfile(
        BodyProfile(birthDate: birth, gender: Gender.female, heightCm: 170, waistCm: 70, dailyLife: DailyLife.someWalking));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Stats'));
    expect(find.text('Healthy'), findsOneWidget);
    expect(find.text('Compared with your age'), findsOneWidget);
    expect(find.text('Healthy weight for your height and age'), findsOneWidget);
    expect(find.text('0.41 (healthy: below 0.50)'), findsOneWidget);
    expect(find.text('Enough to keep growing'), findsOneWidget);
    expect(find.text('Lose weight'), findsNothing);
    expect(find.textContaining('Ask a doctor before trying to lose weight'), findsOneWidget);
    await screenshot(tester, 'stats-under-18');
  });
}
