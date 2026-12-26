import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/calorie_entry.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);

  // the keyboard slides in, so every height in between has to work too
  for (final textScale in [1.0, 1.5]) {
    for (final size in const [Size(568, 320), Size(640, 360), Size(280, 653), Size(320, 568)]) {
      testWidgets('a dialog fits above a keyboard of any height at $size, text x$textScale', (tester) async {
        useEmptyApp();
        await startApp(tester, size: size, textScale: textScale);
        await tap(tester, find.text('Workouts'));
        await tap(tester, find.byTooltip('Create workout'));
        await type(tester, field('Workout name'), 'Leg day');
        final tallest = size.height * (size.width > size.height ? 0.62 : 0.55);
        for (var height = 0.0; height <= tallest; height += 8) {
          tester.view.viewInsets = FakeViewPadding(bottom: height);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'keyboard height $height');
        }
        expect(find.text('Leg day'), findsOneWidget, reason: 'typed text is kept');
        await tap(tester, find.text('Cancel'));
      });
    }
  }

  testWidgets('the field being typed in and its suggestions stay above the keyboard', (tester) async {
    useEmptyApp();
    for (final (index, kcal) in [2100, 2200, 2300].indexed) {
      await StorageService.saveCalories(CalorieEntry(daysAgo(index + 1), kcal));
    }
    await startApp(tester, size: const Size(568, 320));
    await tap(tester, find.byTooltip('Log calories'));
    await tap(tester, field('Calories eaten (kcal)'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 160);
    await tester.pumpAndSettle();
    expect(field('Calories eaten (kcal)').hitTestable(), findsOneWidget);
    expect(tester.getRect(field('Calories eaten (kcal)')).bottom, lessThanOrEqualTo(160));
    final suggestions = find.ancestor(of: find.text('2100').last, matching: find.byType(ListView));
    expect(tester.getRect(suggestions).bottom, lessThanOrEqualTo(160));
  });
}
