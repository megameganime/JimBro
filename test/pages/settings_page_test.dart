import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/files.dart';
import 'package:jim_bro/models/health_feature.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/services/notifications.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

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

  Future<void> pick(WidgetTester tester, String period) async {
    await tap(tester, find.text(period));
    await tap(tester, find.text('OK'));
  }

  testWidgets('the weigh-in reminder can be turned on, moved and turned off', (tester) async {
    await open(tester);
    expect(find.byTooltip('Weigh-in time'), findsNothing);
    await tap(tester, toggle('Daily weigh-in'));
    expect(find.text('8:00 AM'), findsOneWidget);
    expect(notifications.planned.map((reminder) => reminder.time.hour).toSet(), {8});
    await tap(tester, find.byTooltip('Weigh-in time'));
    await pick(tester, 'PM');
    expect(find.text('8:00 PM'), findsOneWidget);
    expect((await StorageService.getReminders()).weighIn, 20 * 60);
    await tap(tester, toggle('Daily weigh-in'));
    expect((await StorageService.getReminders()).weighIn, isNull);
    expect(notifications.planned, isEmpty);
  });

  testWidgets('meals follow the recommended schedule or an own one', (tester) async {
    await open(tester);
    expect(find.text('Breakfast'), findsNothing);
    await tap(tester, toggle('Meals'));
    for (final time in ['8:30 AM', '1:00 PM', '4:30 PM', '7:30 PM']) {
      expect(find.text(time), findsOneWidget);
    }
    expect(find.text('Use recommended times'), findsNothing);

    await tap(tester, find.byTooltip('Remove snack at 4:30 PM'));
    await tap(tester, find.text('Breakfast'));
    await pick(tester, 'PM');
    expect(await StorageService.getMealTimes(), const [
      MealTime(MealKind.lunch, 13 * 60),
      MealTime(MealKind.dinner, 19 * 60 + 30),
      MealTime(MealKind.breakfast, 20 * 60 + 30),
    ]);
    expect(notifications.planned.map((reminder) => reminder.time.hour).toSet(), {13, 19, 20});

    await tap(tester, find.text('Add meal'));
    await tap(tester, find.text('Snack'));
    await tap(tester, find.text('OK'));
    expect(await StorageService.getMealTimes(), hasLength(4));
    await tap(tester, find.text('Use recommended times'));
    expect(await StorageService.getMealTimes(), MealTime.recommended);
    await tap(tester, toggle('Meals'));
    expect(notifications.planned, isEmpty);
  });

  testWidgets('one meal always stays, and there is a limit', (tester) async {
    await StorageService.saveReminders(const ReminderSettings(meals: true));
    await StorageService.saveMealTimes(const [MealTime(MealKind.lunch, 720)]);
    await open(tester);
    expect(find.byIcon(Icons.close), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await StorageService.saveMealTimes([for (var i = 0; i < MealTime.maxPerDay; i++) MealTime(MealKind.snack, 600 + i)]);
    await open(tester);
    expect(find.text('Add meal'), findsNothing);
  });

  testWidgets('the reminder to burn calories comes the next day', (tester) async {
    await StorageService.saveCalorieGoal(2000);
    await StorageService.saveCalories(CalorieEntry(DateTime.now(), 2400));
    await open(tester);
    await tap(tester, toggle('Burn calories'));
    final reminder = notifications.planned.single;
    expect(reminder.title, startsWith('400 kcal over your goal'));
    expect(StorageService.dayKey(reminder.time), StorageService.dayKey(daysAgo(-1)));
    await tap(tester, find.byTooltip('Burn calories time'));
    await pick(tester, 'PM');
    expect(notifications.planned.single.time.hour, 22);
  });

  testWidgets('under 18 there is no reminder to burn calories', (tester) async {
    await StorageService.saveProfile(BodyProfile(birthDate: daysAgo(15 * 365)));
    await open(tester);
    expect(find.text('Burn calories'), findsNothing);
    expect(find.text('Meals'), findsOneWidget);
  });

  testWidgets('it explains when notifications are blocked', (tester) async {
    notifications.allowed = false;
    await open(tester);
    await tap(tester, toggle('Daily weigh-in'));
    expect(isOn(tester, 'Daily weigh-in'), isFalse);
    expect(find.textContaining('Notifications are blocked'), findsOneWidget);
  });

  testWidgets('where reminders can be late, exact times can be allowed', (tester) async {
    notifications.onTime = false;
    await open(tester);
    expect(find.text('Remind me on time'), findsNothing); // nothing to remind of yet
    await tap(tester, toggle('Daily weigh-in'));
    notifications.planned = [];
    await tap(tester, find.text('Remind me on time'));
    expect(notifications.onTime, isTrue);
    expect(notifications.planned, isNotEmpty); // planned again with exact times
    expect(find.text('Remind me on time'), findsNothing);
  });

  testWidgets('it says when reminders need the app to be open', (tester) async {
    notifications.scheduling = Scheduling.none;
    await open(tester);
    expect(find.textContaining('only arrive while JimBro is open'), findsOneWidget);
  });

  group('steps and activities from other apps', () {
    testWidgets('are not offered where there are none', (tester) async {
      await open(tester);
      expect(find.text('OTHER APPS'), findsNothing);
    });

    testWidgets('can be turned on and off', (tester) async {
      healthApps.state = HealthAccess.denied;
      await open(tester);
      expect(find.text('OTHER APPS'), findsOneWidget);
      expect(find.byIcon(Icons.block), findsNothing); // it wasn't turned on yet
      await tap(tester, toggle('Health Connect'));
      expect(isOn(tester, 'Health Connect'), isTrue);
      expect(await StorageService.getHealthApps(), isTrue);
      expect(find.textContaining('Nothing found yet'), findsOneWidget);

      healthApps.counted = {dayBefore(0): 4000};
      await HealthSync.instance.update();
      await tester.pumpAndSettle();
      expect(find.textContaining('Nothing found yet'), findsNothing);
      await tap(tester, toggle('Health Connect'));
      expect(await StorageService.getHealthApps(), isFalse);
    });

    testWidgets('each kind of data has its own switch', (tester) async {
      healthApps.state = HealthAccess.denied;
      await open(tester);
      expect(healthApps.asked, isEmpty);
      for (final (title, feature) in [
        ('Smart scale', HealthFeature.weight),
        ('Share workouts', HealthFeature.shareWorkouts),
        ('Share weight', HealthFeature.shareWeights),
      ]) {
        await tap(tester, toggle(title));
        expect(isOn(tester, title), isTrue);
        expect(await StorageService.isHealthOn(feature), isTrue);
        expect(healthApps.asked.last, feature);
        await tap(tester, toggle(title));
        expect(await StorageService.isHealthOn(feature), isFalse);
      }
      expect(await StorageService.getHealthApps(), isFalse);
      healthApps
        ..state = HealthAccess.denied
        ..allows = false;
      await tap(tester, toggle('Share weight'));
      expect(isOn(tester, 'Share weight'), isFalse);
      expect(find.textContaining('JimBro may not share it yet'), findsOneWidget);
    });

    testWidgets('can still be allowed after saying no', (tester) async {
      healthApps
        ..state = HealthAccess.denied
        ..allows = false;
      await open(tester);
      await tap(tester, toggle('Health Connect'));
      expect(isOn(tester, 'Health Connect'), isFalse);
      await tap(tester, find.textContaining('JimBro may not read them yet'));
      // back from Health Connect, where it was allowed
      for (final state in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(find.textContaining('JimBro may not read them yet'), findsNothing);
      await tap(tester, toggle('Health Connect'));
      expect(isOn(tester, 'Health Connect'), isTrue);
    });

    testWidgets('say when Health Connect is missing', (tester) async {
      healthApps.state = HealthAccess.missing;
      await open(tester);
      await tap(tester, toggle('Health Connect'));
      expect(isOn(tester, 'Health Connect'), isFalse);
      expect(find.text('Health Connect has to be installed or updated first.'), findsOneWidget);
    });

    testWidgets('come from Apple Health on iPhones', (tester) async {
      healthApps
        ..name = 'Apple Health'
        ..state = HealthAccess.allowed;
      await open(tester);
      await tap(tester, toggle('Apple Health'));
      expect(find.textContaining('Samsung'), findsNothing);
      expect(find.text('Nothing found yet. Allow it in the Health app under Sharing > Apps.'), findsOneWidget);
    });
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
    expect(notifications.planned, isEmpty);
  });

  group('a backup', () {
    FakeFiles files() => Files.instance as FakeFiles;

    testWidgets('can be saved, restored and undone', (tester) async {
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(1), 80));
      await StorageService.setUnit(WeightUnit.lb);
      await StorageService.setDarkMode(false);
      await open(tester);
      await tap(tester, find.text('Export backup'));
      final MapEntry(key: name, value: bytes) = files().saved.entries.single;
      expect(name, 'jimbro-${StorageService.dayKey(DateTime.now())}.json');
      expect(find.textContaining("isn't encrypted"), findsOneWidget);

      await StorageService.clearAll();
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 70));
      await tester.pumpWidget(const SizedBox());
      await open(tester);
      expect(find.text('Undo restore'), findsNothing);
      files().toOpen = bytes;
      await tap(tester, find.text('Restore backup'));
      expect(find.textContaining('0 workouts and 1 weight, and the last entry is from ${Formats.date(daysAgo(1))}'), findsOneWidget);
      await tap(tester, find.text('Cancel'));
      expect((await StorageService.getWeights()).single.weight, 70);
      await tap(tester, find.text('Restore backup'));
      await tap(tester, find.text('Restore'));
      expect((await StorageService.getWeights()).single.weight, 80);
      expect(find.text('Backup restored.'), findsOneWidget);
      expect(isOn(tester, 'Use pounds (lb)'), isTrue);
      expect(Theme.of(tester.element(find.text('Dark theme'))).brightness, Brightness.light);

      await tap(tester, find.text('Undo restore'));
      expect((await StorageService.getWeights()).single.weight, 70);
      expect(find.text('Undo restore'), findsNothing);
      expect(isOn(tester, 'Dark theme'), isTrue);
    });

    testWidgets('from another app is refused, and cancelling does nothing', (tester) async {
      await open(tester);
      files().toOpen = Uint8List.fromList([0xFF, 0xD8, 1, 2]);
      await tap(tester, find.text('Restore backup'));
      expect(find.text("This file isn't a JimBro backup."), findsOneWidget);
      files().cancels = true;
      await tap(tester, find.text('Export backup'));
      await tap(tester, find.text('Restore backup'));
      expect(files().saved, isEmpty);
      expect(find.text('Restore backup?'), findsNothing);
    });

    testWidgets('can be made for spreadsheets', (tester) async {
      await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(100, 8)])]);
      await open(tester);
      await tap(tester, find.text('Export for spreadsheets'));
      await tap(tester, find.text('Workouts').last);
      final day = StorageService.dayKey(DateTime.now());
      expect(utf8.decode(files().saved['jimbro-workouts-$day.csv']!), contains('Bench,1,8,100.0,'));
    });
  });
}
