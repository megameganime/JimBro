import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(() async {
    useEmptyApp();
    await logWorkout(daysAgo(7), [
      anExercise('Bench', [aSet(60, 10), aSet(80, 8)]),
      anExercise('Dips', [aSet(0, 12)]),
    ]);
  });

  Future<WorkoutInstance> today() async => (await StorageService.getWorkoutInstancesForDate(DateTime.now())).single;

  Future<List<List<(double, int)>>> sets() async => [
        for (final exercise in (await today()).exercises) [for (final set in exercise.sets) (set.weightKg, set.reps)],
      ];

  Future<void> open(WidgetTester tester, {String button = 'Start'}) async {
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text(button));
  }

  Future<void> start(WidgetTester tester) async {
    await logWorkout(daysAgo(0), name: 'Push', [anExercise('Bench', []), anExercise('Dips', [])]);
    await open(tester);
  }

  testWidgets('a set like last time takes one tap and is saved right away', (tester) async {
    await start(tester);
    expect(find.text('Push'), findsOneWidget);
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    expect(await sets(), [[(60.0, 10)], []]);
    await tap(tester, find.byTooltip('Log set 2 of Bench'));
    await tap(tester, find.byTooltip('Log set 1 of Dips'));
    expect(await sets(), [[(60.0, 10), (80.0, 8)], [(0.0, 12)]]);
    expect((await today()).finished, isFalse);

    await tap(tester, find.text('Finish workout'));
    expect((await today()).finished, isTrue);
    expect(find.text('2 exercise(s) • Finished'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
  });

  testWidgets('buttons and typing change the numbers', (tester) async {
    await start(tester);
    await tap(tester, find.byTooltip('More weight'));
    await tap(tester, find.byTooltip('Less reps'));
    await tap(tester, find.byTooltip('Less reps'));
    expect(find.text('8 reps • 62.5 kg'), findsOneWidget);
    expect(await sets(), [[], []], reason: 'not done yet');
    await tap(tester, find.byTooltip('Log set 1 of Bench'));

    await type(tester, field('kg'), '81,3');
    await tap(tester, find.byTooltip('Less weight'));
    await type(tester, field('Sec'), '40');
    await tap(tester, find.byTooltip('Log set 2 of Bench'));
    expect(await sets(), [[(62.5, 8), (80.0, 8)], []]);
    expect((await today()).exercises.first.sets.last.durationSeconds, 40);

    // a set that is already done can still be corrected
    await tap(tester, find.text('8 reps • 62.5 kg'));
    await type(tester, field('Reps'), '9');
    expect(await sets(), [[(62.5, 9), (80.0, 8)], []]);
  });

  testWidgets('goes on where the user left off', (tester) async {
    await start(tester);
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    await tester.pumpWidget(const SizedBox()); // the app was closed

    await open(tester, button: 'Continue');
    expect(find.byTooltip('Take back set 1 of Bench'), findsOneWidget);
    expect(tester.widget<TextField>(field('Reps')).controller!.text, '8', reason: 'the second set is next');
    await tap(tester, find.byTooltip('Take back set 1 of Bench'));
    expect(await sets(), [[], []]);
  });

  testWidgets('new sets need reps or a time', (tester) async {
    await logWorkout(daysAgo(0), [anExercise('Squat', [])]);
    await open(tester);
    await tap(tester, find.byTooltip('Log set 1 of Squat'));
    expect(find.text('Enter the reps'), findsOneWidget);
    await type(tester, field('Reps'), '5');
    expect(find.text('Enter the reps'), findsNothing);
    await tap(tester, find.byTooltip('Log set 1 of Squat'));
    await tap(tester, find.text('Add Set'));
    await tap(tester, find.byTooltip('Log set 2 of Squat'));
    expect(await sets(), [[(0.0, 5), (0.0, 5)]]);
    await tap(tester, find.text('5 reps • 0.0 kg').first);
    await tap(tester, find.byTooltip('Remove set'));
    expect(await sets(), [[(0.0, 5)]]);
  });

  testWidgets('weights are in pounds when chosen', (tester) async {
    await StorageService.setUnit(WeightUnit.lb);
    await logWorkout(daysAgo(0), [anExercise('Bench', [])]);
    await open(tester);
    expect(find.text('10 reps • 132.3 lb'), findsOneWidget);
    await tap(tester, find.byTooltip('More weight'));
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    expect((await sets()).single.single.$1, closeTo(135, 0.01));
  });

  testWidgets('an exercise can be added', (tester) async {
    await start(tester);
    await tap(tester, find.text('Add Exercise'));
    await type(tester, find.byType(TextField).first, 'plank');
    await tap(tester, find.textContaining('Plank').first);
    expect((await today()).exercises, hasLength(3));
  });
}
