import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/notifications.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  late FakeNotifications notifications;
  setUp(() => notifications = useEmptyApp());

  Future<void> open(WidgetTester tester) async {
    await startApp(tester);
    await tap(tester, find.byTooltip('Settings'));
  }

  Finder toggle(String title) => find.widgetWithText(SwitchListTile, title);
  bool isOn(WidgetTester tester, String title) => tester.widget<SwitchListTile>(toggle(title)).value;

  testWidgets('theme, units and AI features are saved', (tester) async {
    await open(tester);
    await tap(tester, toggle('Dark theme'));
    await tap(tester, toggle('Use pounds (lb)'));
    await tap(tester, toggle('AI features'));
    expect(await StorageService.getDarkMode(), isFalse);
    expect(await StorageService.getUnit(), WeightUnit.lb);
    expect(await StorageService.getAiFeatures(), isFalse);

    // as after a restart
    await tester.pumpWidget(const SizedBox());
    await open(tester);
    expect(Theme.of(tester.element(find.text('Dark theme'))).brightness, Brightness.light);
    expect([isOn(tester, 'Use pounds (lb)'), isOn(tester, 'AI features')], [true, false]);
  });

  testWidgets('the reminder can be turned on, moved and turned off', (tester) async {
    await open(tester);
    expect(find.text('Time'), findsNothing);
    await tap(tester, toggle('Daily weigh-in'));
    expect(find.text('8:00 AM'), findsOneWidget);
    expect(notifications.daily!.hour, 8);
    await tap(tester, find.text('Time'));
    await tap(tester, find.text('PM'));
    await tap(tester, find.text('OK'));
    expect(find.text('8:00 PM'), findsOneWidget);
    expect(await StorageService.getReminderMinutes(), 20 * 60);
    await tap(tester, toggle('Daily weigh-in'));
    expect(await StorageService.getReminderMinutes(), isNull);
    expect(notifications.daily, isNull);
  });

  testWidgets('it explains when notifications are blocked', (tester) async {
    notifications.allowed = false;
    await open(tester);
    await tap(tester, toggle('Daily weigh-in'));
    expect(isOn(tester, 'Daily weigh-in'), isFalse);
    expect(find.textContaining('Notifications are blocked'), findsOneWidget);
  });

  testWidgets('it says when reminders need the app to be open', (tester) async {
    notifications.scheduling = Scheduling.none;
    await open(tester);
    expect(find.textContaining('Only arrives while JimBro is open'), findsOneWidget);
  });

  testWidgets('clearing data asks first', (tester) async {
    await StorageService.saveWeightGoal(75);
    await open(tester);
    await tap(tester, toggle('Daily weigh-in'));
    await tap(tester, find.text('Clear app data'));
    await tap(tester, find.text('Cancel'));
    expect(await StorageService.getWeightGoal(), 75);
    await tap(tester, find.text('Clear app data'));
    await tap(tester, find.text('Clear'));
    expect(await StorageService.getWeightGoal(), isNull);
    expect(isOn(tester, 'Daily weigh-in'), isFalse);
    expect(notifications.daily, isNull);
  });
}
