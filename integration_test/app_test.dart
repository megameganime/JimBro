import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/photo_database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/main.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/services/update_installer.dart';
import 'package:jim_bro/services/updates.dart';
import 'package:jim_bro/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'driver.dart';

/// Uses the real app and a real database file on the device it runs on.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> start(WidgetTester tester) async {
    // a new key each time, so nothing is kept in memory
    await tester.pumpWidget(ChangeNotifierProvider(key: UniqueKey(), create: (_) => ThemeProvider(), child: const MyApp()));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tap(tester, find.text('Save'));
    await waitUntil(tester, () => find.byType(Dialog).evaluate().isEmpty);
  }

  Future<void> openDatabase() async {
    AppDatabase.instance = AppDatabase.named('jim_bro_integration_test');
    PhotoDatabase.instance = PhotoDatabase(openAppDatabase('jim_bro_integration_test_photos'));
  }


  testWidgets('everything that was logged is still there after a restart', (tester) async {
    // what is logged today has to be from today until the end
    final now = DateTime.now(), midnight = DateTime(now.year, now.month, now.day + 1);
    if (midnight.difference(now) case final left when left < const Duration(minutes: 5)) {
      await Future<void>.delayed(left + const Duration(seconds: 1));
    }

    SharedPreferences.setMockInitialValues({});
    Reminders.instance = Reminders(FakeNotifications());
    HealthSync.instance = HealthSync(FakeHealthApps());
    // nothing newer, whatever is published
    Updates.instance = Updates(UpdateInstaller.forThisDevice(), connect: () => MockClient((_) async => http.Response('', 404)));
    await openDatabase();
    await StorageService.clearAll();
    await start(tester);

    await tap(tester, find.text('Input Weight & Goal'));
    await type(tester, field('Current Weight (kg)'), '80.5');
    await type(tester, field('Weight Goal (kg)'), '75');
    await save(tester);

    await tap(tester, find.byTooltip('Log food'));
    await type(tester, field('Calories (kcal)'), '1450');
    await save(tester);

    await tap(tester, find.byTooltip('Goal for eating'));
    await type(tester, field('Per day (kcal)'), '2400');
    await save(tester);

    await tap(tester, find.byTooltip('Goal for burning'));
    await tap(tester, find.text('Week'));
    await type(tester, field('Per week (kcal)'), '2000');
    await save(tester);

    await tap(tester, find.text('What to eat'));
    await tap(tester, find.byIcon(Icons.add_circle_outline).first);
    await waitUntil(tester, () => find.text('Undo').evaluate().isNotEmpty);
    final eaten = (await StorageService.getCalories()).single.kcal;
    expect(eaten, greaterThan(1450));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tap(tester, find.text('Activity'));
    await tap(tester, find.text('Log activity'));
    await type(tester, field('Minutes'), '30');
    await save(tester);
    await waitUntil(tester, () => find.text('302 kcal').evaluate().isNotEmpty);
    expect(find.text('302 kcal'), findsOneWidget, reason: '30 minutes of running at 80.5 kg');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tap(tester, find.text('Workouts'));
    await tap(tester, find.byTooltip('Create workout'));
    await tap(tester, find.byType(DropdownButtonFormField<String?>));
    final template = find.text('Built-in: Lower (Strength) 2');
    await tester.scrollUntilVisible(template, 60, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tester.tap(template.last);
    await tester.pumpAndSettle();
    await waitUntil(tester, () => isThere(find.text('Change order'))); // once the exercises are there
    await tap(tester, find.text('Add Workout'));
    await waitUntil(tester, () => find.byType(Dialog).evaluate().isEmpty);

    await tap(tester, find.textContaining('exercise(s)'));
    await tap(tester, find.byTooltip('More'));
    await tap(tester, find.text('Delete').last);
    await waitUntil(tester, () => find.text('Undo').evaluate().isNotEmpty);
    expect(await StorageService.getWorkoutInstancesForDate(DateTime.now()), isEmpty);
    await tap(tester, find.text('Undo'));
    await waitUntil(tester, () => find.textContaining('exercise(s)').evaluate().isNotEmpty);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tap(tester, find.byIcon(Icons.settings));
    await tap(tester, find.text('Use pounds (lb)'));
    await tap(tester, find.text('Meals'));
    final remove = find.byTooltip(RegExp('^Remove snack'));
    await tap(tester, remove);
    await waitUntil(tester, () => remove.evaluate().isEmpty);

    await tester.pumpWidget(const SizedBox());
    await AppDatabase.instance.close();
    await openDatabase();
    await start(tester);

    await waitUntil(tester, () => find.text('177.5').evaluate().isNotEmpty && find.text('$eaten').evaluate().isNotEmpty);
    expect(find.text('$eaten'), findsWidgets);
    expect(await StorageService.getMealTimes(), hasLength(3));
    // the chart can have the same number on its axis
    expect(find.text('177.5'), findsWidgets, reason: '80.5 kg in pounds');
    expect(find.text('Goal 165.3 lb'), findsOneWidget);
    expect(find.text('Goal 2400 kcal'), findsOneWidget);
    expect(find.text('302'), findsOneWidget, reason: 'burned today');
    expect(find.text('2000 kcal a week'), findsOneWidget);
    final workout = (await StorageService.getWorkoutInstancesForDate(DateTime.now())).single;
    expect(workout.exercises, isNotEmpty);
    expect(workout.name, 'Lower (Strength) 2');
    await tap(tester, find.text('Workouts'));
    final card = find.text('${workout.exercises.length} exercise(s)');
    await waitUntil(tester, () => card.evaluate().isNotEmpty);
    expect(card, findsOneWidget);

    await StorageService.clearAll();
  });
}
