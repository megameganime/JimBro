import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/files.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  setUp(useEmptyApp);

  final next = find.text('Next');

  testWidgets('it is shown once, and not to people who already use the app', (tester) async {
    expect(await StorageService.needsSetup(), isTrue);
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(3), 80));
    expect(await StorageService.needsSetup(), isFalse);

    useEmptyApp();
    await startApp(tester, isNew: true);
    await tap(tester, find.text('Skip'));
    expect(find.byTooltip('Settings'), findsOneWidget, reason: 'one tap leads to the home page');
    expect(await StorageService.needsSetup(), isFalse);
    await StorageService.clearAll();
    expect(await StorageService.needsSetup(), isFalse);
  });

  testWidgets('everything that is entered is kept', (tester) async {
    await startApp(tester, isNew: true);
    expect(await StorageService.getUnit(), WeightUnit.lb, reason: 'the tests run in the United States');
    await tap(tester, find.text('kg'));
    await tap(tester, next);

    await type(tester, field('Height (cm)'), '180');
    await type(tester, field('Weight (kg)'), '82.5');
    await type(tester, field('Weight goal (kg)'), '7');
    await tap(tester, next);
    expect(find.text('Check this number'), findsOneWidget);
    await type(tester, field('Weight goal (kg)'), '78');
    await tap(tester, next);

    expect(find.text('Your usual week'), findsOneWidget);
    await tap(tester, find.text('Add training'));
    await type(tester, field('Times per week'), '3');
    await type(tester, field('Minutes'), '60');
    await tap(tester, find.text('Save'));
    expect(find.text('3 × 60 min a week'), findsOneWidget);

    // going back keeps everything too
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field('Weight (kg)')).controller!.text, '82.5');
    await tap(tester, next);
    await tap(tester, next);
    await tap(tester, find.widgetWithText(SwitchListTile, 'Daily weigh-in'));
    await tap(tester, next);
    await tap(tester, find.text('Start a workout'));
    expect(find.text('Create Workout'), findsOneWidget);

    expect(await StorageService.getUnit(), WeightUnit.kg);
    expect((await StorageService.getProfile()).heightCm, 180);
    expect((await StorageService.getWeights()).single.weight, 82.5);
    expect(await StorageService.getWeightGoal(), 78);
    expect((await StorageService.getReminders()).weighIn, isNotNull);
    expect(await StorageService.needsSetup(), isFalse);
  });

  testWidgets('nothing has to be entered', (tester) async {
    await startApp(tester, isNew: true);
    for (var i = 0; i < 4; i++) {
      await tap(tester, next);
    }
    await tap(tester, find.text('Look around'));
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(await StorageService.getWeights(), isEmpty);
    expect((await StorageService.getProfile()).isEmpty, isTrue);
    expect(find.text('Your workout of the day shows up here.'), findsOneWidget);
  });

  testWidgets('a backup can be restored right away', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(3), 80));
    await StorageService.setDarkMode(false);
    final backup = utf8.encode(await StorageService.exportBackup());

    useEmptyApp();
    final files = Files.instance as FakeFiles;
    await startApp(tester, isNew: true);
    files.toOpen = utf8.encode('not a backup');
    await tap(tester, find.text('I have a backup'));
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Welcome'), findsOneWidget);

    files.toOpen = backup;
    await tap(tester, find.text('I have a backup'));
    await tap(tester, find.text('Restore'));
    await waitUntil(tester, () => isThere(find.byTooltip('Settings')));
    expect((await StorageService.getWeights()).single.weight, 80);
    expect(Theme.of(tester.element(find.byTooltip('Settings'))).brightness, Brightness.light);
  });

  testWidgets('people under 18 are not asked for a weight goal', (tester) async {
    await StorageService.saveProfile(BodyProfile(birthDate: daysAgo(15 * 365)));
    await startApp(tester, isNew: true);
    await tap(tester, next);
    expect(find.textContaining('Weight ('), findsWidgets);
    expect(find.textContaining('Weight goal'), findsNothing);
  });
}
