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
