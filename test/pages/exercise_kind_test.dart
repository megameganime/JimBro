import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  Future<WorkoutInstance> today() async => (await StorageService.getWorkoutInstancesForDate(DateTime.now())).single;

  Future<void> open(WidgetTester tester, String button) async {
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text(button));
  }

  testWidgets('a plank only asks for the time', (tester) async {
    await logWorkout(daysAgo(0), name: 'Core', [anExercise('Long-Lever Plank', [])]);
    await open(tester, 'Start');
    expect([field('Reps'), field('kg')], everyElement(findsNothing));
    await tap(tester, find.byTooltip('Log set 1 of Long-Lever Plank'));
    expect(find.text('Enter the time'), findsOneWidget);
    await type(tester, field('Sec'), '40');
    await tap(tester, find.byTooltip('More time'));
    await tap(tester, find.byTooltip('Log set 1 of Long-Lever Plank'));
    expect(find.text('45s'), findsOneWidget);
    expect((await today()).exercises.single.sets.single.durationSeconds, 45);
  });

  testWidgets('body weight is saved with the workout and only added weight is asked for', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(10), 80));
    await logWorkout(daysAgo(7), [anExercise('Pull-Up', [aSet(0, 8)])]);
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 70));
    await logWorkout(daysAgo(0), name: 'Pull', [anExercise('Pull-Up', [])]);
    await open(tester, 'Start');
    expect(find.text('8 reps'), findsOneWidget);
    await type(tester, field('+ kg'), '10');
    await tap(tester, find.byTooltip('Log set 1 of Pull-Up'));
    expect(find.text('8 reps • + 10.0 kg'), findsOneWidget);
    expect(find.text('New record: heaviest set'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(' = last time'), findsNWidgets(1), reason: '10 kg lighter, but 10 kg added');

    // later weights change nothing
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 65));
    expect((await today()).bodyWeightKg, 70);
  });

  testWidgets('users choose what to log for their own exercises', (tester) async {
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text('Exercise library'));
    await tap(tester, find.byTooltip('New exercise'));
    await type(tester, field('Name'), 'Assisted dip');
    await tap(tester, find.widgetWithText(ActionChip, 'Triceps'));
    await tap(tester, find.text('Weight and reps'));
    await tap(tester, find.text('Body weight with help').last);
    await tap(tester, find.text('Save'));
    expect((await StorageService.getCustomExercises()).single.kind, ExerciseKind.assisted);
    await logWorkout(daysAgo(0), [anExercise('Assisted dip', [aSet(30, 8)])]);
    await tester.pumpWidget(const SizedBox());
    await open(tester, '1 exercise(s)');
    expect(find.text('- 8 reps • − 30.0 kg'), findsOneWidget);
  });
}
