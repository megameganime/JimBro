import 'dart:ui' show Locale;

import 'package:flutter/material.dart' show Icons, TextField;
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  tearDown(() => Formats.follow(const Locale('en', 'US')));

  test('dates, numbers and calendars follow the device', () {
    final day = DateTime(2026, 12, 7);
    for (final (language, region, date, short, number, calendar) in [
      ('en', 'US', '12/7/2026', '12/7', '72.5', 'US'),
      ('en', null, '12/7/2026', '12/7', '72.5', 'US'),
      ('de', 'DE', '7.12.2026', '7.12.', '72,5', 'GB'),
      ('ro', 'RO', '07.12.2026', '07.12', '72,5', 'GB'),
      ('en', 'GB', '07/12/2026', '07/12', '72.5', 'GB'),
      ('en', 'RO', '07/12/2026', '07/12', '72.5', 'GB'),
      ('pt', 'BR', '07/12/2026', '07/12', '72,5', 'IN'),
      ('xx', 'XX', '12/7/2026', '12/7', '72.5', 'US'),
    ]) {
      Formats.follow(Locale(language, region));
      expect([Formats.date(day), Formats.shortDate(day), Formats.decimal(72.5), Formats.calendar.countryCode],
          [date, short, number, calendar],
          reason: '$language $region');
    }
    Formats.follow(const Locale('ar', 'EG'));
    expect(Formats.date(day), contains('2026'), reason: 'the same digits as the rest of the app');
  });

  testWidgets('a German device shows German dates and numbers in the app', (tester) async {
    useEmptyApp();
    tester.platformDispatcher.localesTestValue = const [Locale('de', 'DE')];
    await StorageService.upsertDatedWeight(WeightEntry(DateTime(2026, 12, 7), 72.5));
    await StorageService.saveWeightGoal(70);
    await startApp(tester);
    expect(find.text('72,5'), findsWidgets);
    expect(find.text('7.12.'), findsWidgets);

    // typing a comma changes the same number
    await tap(tester, find.byTooltip('Edit logged weights'));
    await tap(tester, find.byTooltip('Edit selected'));
    expect(find.text('Edit weight — 7.12.2026'), findsOneWidget);
    expect(find.widgetWithText(TextField, '72,5'), findsOneWidget);
    await tap(tester, find.text('Save'));
    expect((await StorageService.getWeights()).single.weight, 72.5);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tap(tester, find.text('Workouts'));
    await tap(tester, find.byIcon(Icons.calendar_today));
    final monday = tester.getCenter(find.text('M').first).dx;
    expect(monday, lessThan(tester.getCenter(find.text('T').first).dx));
    expect(monday, lessThan(tester.getCenter(find.text('S').first).dx), reason: 'weeks start on Monday');
    expect(WeightUnit.kg.format(70), '70,0 kg');
  });
}
