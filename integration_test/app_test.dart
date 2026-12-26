import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/main.dart';
import 'package:jim_bro/services/weigh_in_reminder.dart';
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

  Future<void> openDatabase() async => AppDatabase.instance = AppDatabase.named('jim_bro_integration_test');

  testWidgets('everything that was logged is still there after a restart', (tester) async {
    SharedPreferences.setMockInitialValues({});
    WeighInReminder.instance = WeighInReminder(FakeNotifications());
    await openDatabase();
    await StorageService.clearAll();
    await start(tester);

    await tap(tester, find.text('Input Weight & Goal'));
    await type(tester, field('Current Weight (kg)'), '80.5');
    await type(tester, field('Weight Goal (kg)'), '75');
    await tap(tester, find.text('Save'));

    await tap(tester, find.byTooltip('Log calories'));
    await type(tester, field('Calories eaten (kcal)'), '1450');
    await tap(tester, find.text('Save'));

    await tap(tester, find.text('Workouts'));
    await tap(tester, find.byTooltip('Create workout'));
    await tap(tester, find.byType(DropdownButtonFormField<String?>));
    final template = find.text('Built-in: Lower (Strength) 2');
    await tester.scrollUntilVisible(template, 60, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tester.tap(template.last);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Add Workout'));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tap(tester, find.byIcon(Icons.settings));
    await tap(tester, find.text('Use pounds (lb)'));

    await tester.pumpWidget(const SizedBox());
    await AppDatabase.instance.close();
    await openDatabase();
    await start(tester);

    expect(find.text('1450'), findsWidgets);
    expect(find.text('177.5'), findsOneWidget, reason: '80.5 kg in pounds');
    expect(find.text('Goal 165.3 lb'), findsOneWidget);
    final workout = (await StorageService.getWorkoutInstancesForDate(DateTime.now())).single;
    await tap(tester, find.text('Workouts'));
    expect(find.text('${workout.exercises.length} exercise(s)'), findsOneWidget);

    await StorageService.clearAll();
  });
}
