import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/food_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/widgets/day_change.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(() async {
    useEmptyApp();
    DayChange.clock = () => daysAgo(1);
    addTearDown(() => DayChange.clock = DateTime.now);
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(9), 80));
    await StorageService.saveFoods([FoodEntry(day: daysAgo(0), meal: MealKind.lunch, name: 'stew', kcal: 640)]);
    await StorageService.saveActivity(ActivityEntry(day: daysAgo(0), activity: running, effort: running.usual, minutes: 30, kcal: 311, isMeasured: true));
    await savePushTemplate();
    await logWorkout(daysAgo(0), name: 'Evening', [anExercise('Bench', [aSet(80, 8)])]);
  });

  /// Everything from today becomes a day old, as if a night had passed.
  Future<void> passNight() async {
    for (final table in ['food_entries', 'activities', 'workouts', 'weights']) {
      await AppDatabase.instance.customStatement("UPDATE $table SET day = date(day, '-1 day')");
    }
    DayChange.clock = DateTime.now;
  }

  /// Leaves the app and comes back.
  Future<void> comeBack(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused, //
      AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('the home page shows the new day when the app comes back in the morning', (tester) async {
    await startApp(tester);
    expect(find.text('640'), findsOneWidget);
    await comeBack(tester);
    expect(find.text('640'), findsOneWidget, reason: 'the day is the same');
    await passNight();
    await comeBack(tester);
    expect(find.text('640'), findsNothing);
    expect(find.text('0'), findsWidgets);
  });

  testWidgets('and at midnight while it is open', (tester) async {
    await startApp(tester);
    await passNight();
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('640'), findsNothing);
    expect(find.text('0'), findsWidgets);
  });

  testWidgets('the pages for food and activities show the new day too', (tester) async {
    await startApp(tester);
    await tap(tester, find.byTooltip('Everything eaten'));
    expect(find.text('stew'), findsOneWidget);
    await passNight();
    await comeBack(tester);
    expect(find.text('stew'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('640'), findsNothing, reason: 'the home page below as well');

    await StorageService.saveActivity(ActivityEntry(day: daysAgo(0), activity: rowing, effort: rowing.usual, minutes: 20, kcal: 123, isMeasured: true));
    DayChange.clock = () => daysAgo(1);
    await tap(tester, find.text('Activity'));
    expect(find.text('123'), findsOneWidget);
    await passNight();
    await comeBack(tester);
    expect(find.text('123'), findsNothing);
  });

  testWidgets('workouts go on to the new day', (tester) async {
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    expect(find.text('Evening'), findsOneWidget);
    await passNight();
    await comeBack(tester);
    expect(find.text('Evening'), findsNothing);
    expect(find.text(Formats.date(daysAgo(0))), findsOneWidget);
  });

  testWidgets('but not another day, and not while something is open on top', (tester) async {
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.byTooltip('Create workout'));
    await passNight();
    await comeBack(tester);
    await type(tester, field('Workout name'), 'Late');
    await tap(tester, find.text('Cancel'));
    expect(find.text(Formats.date(daysAgo(0))), findsOneWidget, reason: 'the day it was opened on');
  });
}
