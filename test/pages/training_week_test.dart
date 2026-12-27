import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await startApp(tester);
    await tap(tester, find.text('Stats'));
    await tester.scrollUntilVisible(find.text('Week off'), 200, scrollable: find.byType(Scrollable).first);
  }

  testWidgets('this week next to the plan, without counting anything twice', (tester) async {
    await StorageService.saveTraining(TrainingEntry(activity: weightLifting, effort: weightLifting.usual!, timesPerWeek: 2, minutes: 60));
    await StorageService.saveTraining(TrainingEntry(activity: running, effort: running.usual!, timesPerWeek: 3, minutes: 30));
    await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(80, 8)])]);
    await StorageService.saveHealthData(steps: {dayBefore(0): 9000}, sessions: [
      aSession(weightLifting, minutes: 60, kcal: 200), // the same workout on a watch
      aSession(running, minutes: 35, kcal: 300),
    ]);
    await open(tester);
    expect(find.text('1 of 2 workouts'), findsOneWidget);
    expect(find.text('35 of 90 min'), findsOneWidget);
    expect(find.text('1 of 2 days'), findsOneWidget);

    await logWorkout(daysAgo(0), id: 'second', [anExercise('Bench', [aSet(80, 8)])]);
    // corrects what the watch measured
    await StorageService.saveActivity(ActivityEntry(day: daysAgo(0), activity: running, effort: running.usual, minutes: 90));
    await open(tester);
    expect(find.text('2 of 2 workouts'), findsOneWidget);
    expect(find.text('90 of 90 min'), findsOneWidget);
    expect(find.text('1 week'), findsOneWidget);
    await tap(tester, find.text('Week off'));
    expect(find.text('1 week'), findsNothing);

    await tap(tester, find.text('2 of 2 workouts'));
    expect(find.text('Save'), findsOneWidget, reason: 'the goal can be changed right there');
  });

  testWidgets('young people see the advice for their age, underweight ones none', (tester) async {
    await StorageService.saveTraining(TrainingEntry(activity: running, effort: running.usual!, timesPerWeek: 3, minutes: 30));
    await StorageService.saveProfile(BodyProfile(birthDate: DateTime(DateTime.now().year - 14)));
    await open(tester);
    expect(find.text('0 of 420 min'), findsOneWidget);
    expect(find.text('Strength training'), findsNothing);

    await StorageService.saveProfile(BodyProfile(birthDate: DateTime(1990), heightCm: 190));
    await open(tester);
    expect(find.text('Strength training'), findsOneWidget);
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 55));
    await open(tester);
    expect(find.text('ADVICE OF THE WHO'), findsNothing);
  });
}
