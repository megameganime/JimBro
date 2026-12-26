import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  Future<void> open(WidgetTester tester) async {
    await startApp(tester, size: const Size(390, 2600));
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
    await choose('Activity', 'Training 3-5 days a week');
    await choose('Lifting experience', '1-3 years');
    await tap(tester, find.text('Save'));

    expect((await StorageService.getWeights()).single.weight, 81);
    final profile = await StorageService.getProfile();
    expect([profile.gender, profile.activity, profile.training], [Gender.male, ActivityLevel.moderate, TrainingLevel.intermediate]);
    expect(find.text('25.0'), findsOneWidget);
    expect(find.text('59.9–81.0 kg'), findsOneWidget);
    expect(find.text('Body fat from your measurements'), findsOneWidget);
    expect(find.text('Keep your weight'), findsOneWidget);
    expect(find.text('Possible muscle gain per month'), findsOneWidget);
    expect(find.textContaining('Add your'), findsNothing);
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
    await StorageService.saveProfile(BodyProfile(birthDate: birth, heightCm: 170, activity: ActivityLevel.moderate));
    await StorageService.upsertDatedWeight(WeightEntry(now, 60));
    await open(tester);
    expect(find.text('20.8'), findsOneWidget);
    expect(find.text('Add your gender to see more.'), findsOneWidget);
    expect(find.text('Compared with your age'), findsNothing);

    await StorageService.saveProfile(
        BodyProfile(birthDate: birth, gender: Gender.female, heightCm: 170, waistCm: 70, activity: ActivityLevel.moderate));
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
