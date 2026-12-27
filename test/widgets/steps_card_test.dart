import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/widgets/steps_card.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

import '../helpers.dart';

void main() {
  setUp(useEmptyApp);

  Future<void> open(WidgetTester tester) async {
    await startApp(tester);
    await tap(tester, find.widgetWithText(OutlinedButton, 'Activity'));
  }

  testWidgets('without steps there is no card', (tester) async {
    await open(tester);
    expect(find.byType(StepsCard), findsNothing);
  });

  testWidgets('shows the steps per day and an optional goal', (tester) async {
    await StorageService.saveHealthData(steps: {dayBefore(45): 3000, dayBefore(2): 5000, dayBefore(1): 9000, dayBefore(0): 6000});
    await open(tester);
    final chart = tester.widget<TrendChart>(find.byType(TrendChart));
    expect(chart.points.map((point) => point.value), [5000, 9000, 6000], reason: 'the last 30 days');
    await tap(tester, find.byTooltip('Goal for steps'));
    await type(tester, field('Goal per day'), 'many');
    await tap(tester, find.text('Save'));
    expect(find.text('Enter a valid number'), findsOneWidget);
    await type(tester, field('Goal per day'), '8000');
    await tap(tester, find.text('Save'));
    expect(find.text('8000 a day'), findsOneWidget);
    expect(find.text('2000 left'), findsOneWidget);
    expect(find.text('75% of goal'), findsOneWidget);

    await tap(tester, find.byTooltip('Goal for steps'));
    await type(tester, field('Goal per day'), '');
    await tap(tester, find.text('Save'));
    expect(await StorageService.getStepGoal(), isNull);
    expect(find.text('Set goal'), findsOneWidget);
  });
}
