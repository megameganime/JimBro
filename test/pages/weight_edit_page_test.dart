import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  Future<void> open(WidgetTester tester) async {
    await startApp(tester);
    await tap(tester, find.byTooltip('Settings'));
    await tap(tester, find.text('Edit weight details'));
  }

  testWidgets('weights can be added, changed and deleted', (tester) async {
    await open(tester);
    expect(find.textContaining('No weight entries yet'), findsOneWidget);
    await tap(tester, find.byIcon(Icons.add));
    await type(tester, field('Weight (kg)'), '81,2');
    await tap(tester, find.text('Add'));
    expect((await StorageService.getWeights()).single.weight, 81.2);

    await tap(tester, find.byTooltip('Edit selected'));
    await type(tester, field('Weight (kg)'), '80.9');
    await tap(tester, find.text('Save'));
    expect((await StorageService.getWeights()).single.weight, 80.9);

    await tap(tester, find.byTooltip('Delete selected'));
    await tap(tester, find.text('No'));
    expect(await StorageService.getWeights(), hasLength(1));
    await tap(tester, find.byTooltip('Delete selected'));
    await tap(tester, find.text('Delete'));
    expect(await StorageService.getWeights(), isEmpty);
  });

  LineChartData chart(WidgetTester tester) => tester.widget<LineChart>(find.byType(LineChart)).data;

  testWidgets('entries are placed by their date', (tester) async {
    for (final (days, weight) in [(21, 82.0), (14, 81.0), (0, 80.0)]) {
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(days), weight));
    }
    await open(tester);
    expect([for (final spot in chart(tester).lineBarsData.last.spots) (spot.x, spot.y)], [(0, 82), (7, 81), (21, 80)]);
    expect(find.text('3M'), findsNothing, reason: 'all of it fits in a month');

    // a tap on a point changes it
    final box = tester.getRect(find.byType(LineChart));
    await tester.tapAt(Offset(box.right - 3, box.center.dy));
    await tester.pumpAndSettle();
    expect(find.textContaining('Edit weight —'), findsOneWidget);
    expect(find.widgetWithText(TextField, '80.0'), findsOneWidget);
  });

  testWidgets('a single weight and several years make sense too', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 80));
    await open(tester);
    expect(chart(tester).lineBarsData.last.spots.single, const FlSpot(0, 80));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 80));
    for (var days = 0; days < 1100; days += 2) {
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(days), 80 + days / 100));
    }
    await tap(tester, find.text('Edit weight details'));
    expect(chart(tester).lineBarsData, hasLength(2));
    await tap(tester, find.text('All'));
    expect(chart(tester).lineBarsData.single.spots.length, lessThan(125));
    await tap(tester, find.byTooltip('3 months'));
    expect(chart(tester).lineBarsData.last.spots, hasLength(46));
  });

  testWidgets('earlier weights are suggested', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(1), 81.2));
    await open(tester);
    await tap(tester, find.byIcon(Icons.add));
    await tap(tester, field('Weight (kg)'));
    await tap(tester, find.text('81.2'));
    await tap(tester, find.text('Add'));
    expect((await StorageService.getWeights()).last.weight, 81.2);
    expect(await StorageService.getWeights(), hasLength(2));
  });
}
