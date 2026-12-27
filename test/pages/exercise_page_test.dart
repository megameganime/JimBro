import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

import '../helpers.dart';

Future<void> _back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  testWidgets('an exercise shows its progress, records and every time it was done', (tester) async {
    await logWorkout(daysAgo(20), name: 'Old one', [anExercise('pec deck ', [aSet(50, 10)], id: 'typed')], template: null);
    await logWorkout(daysAgo(7), name: 'Push', [anExercise('Pec Deck', [aSet(60, 8), aSet(55, 10, 30)])]);
    await logWorkout(daysAgo(0), name: 'Push', [anExercise('Pec Deck', [aSet(55, 12)]), anExercise('Dips', [aSet(0, 15)])]);
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.textContaining('exercise(s)'));
    await tap(tester, find.text('Pec Deck'));
    expect(find.text('Watch video'), findsOneWidget);
    expect(find.text('Heaviest set'), findsNWidgets(2), reason: 'to choose it, and as a record');
    expect(find.textContaining('60.0 kg  ${Formats.date(daysAgo(7))}', findRichText: true), findsOneWidget);
    expect(find.textContaining('76.0 kg', findRichText: true), findsOneWidget, reason: '60 x (1 + 8 / 30)');
    expect(find.textContaining('1030 kg', findRichText: true), findsOneWidget);
    await tap(tester, find.widgetWithText(ChoiceChip, 'Volume'));
    await tester.scrollUntilVisible(find.text('Old one'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('10 reps • 50.0 kg'), findsOneWidget);
    expect(find.text('10 reps • 55.0 kg • 30s'), findsOneWidget);
    await _back(tester);

    // not in the library, and without weights
    await tap(tester, find.byTooltip('About Dips'));
    expect(find.text('Watch video'), findsNothing);
    expect(find.text('Most reps'), findsOneWidget);
    expect(find.text('Heaviest set'), findsNothing);
  });

  testWidgets('an exercise that was never done has no progress yet', (tester) async {
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text('Exercise library'));
    await type(tester, find.byType(TextField), 'pec deck');
    await tap(tester, find.text('Pec Deck'));
    expect(find.text('Nothing logged yet'), findsOneWidget);
    await tap(tester, find.widgetWithText(ActionChip, 'Cable Crossover Ladder'));
    expect(find.text('Pec Deck'), findsOneWidget, reason: 'as something to swap it with');
  });

  test('the history follows the unit and changes of the workouts', () async {
    await logWorkout(daysAgo(7), id: 'a', [anExercise('Bench', [aSet(100, 8)]), anExercise('bench', [aSet(80, 8)])]);
    await logWorkout(daysAgo(0), id: 'b', [anExercise('Bench', [aSet(110, 5)]), anExercise('Bench press', [aSet(200, 5)])]);
    var history = await StorageService.getExerciseHistory(' BENCH');
    expect([for (final session in history) session.sets.length], [1, 2]);
    await StorageService.setUnit(WeightUnit.lb);
    history = await StorageService.getExerciseHistory('Bench');
    expect(history.first.sets.single.weightKg, closeTo(242.5, 0.01));
    await StorageService.deleteWorkoutInstance('b');
    expect((await StorageService.getExerciseHistory('Bench')).single.workoutId, 'a');
  });

  test('renaming an own exercise keeps its history', () async {
    const exercise = ExerciseInfo(id: 'own', name: 'Farmer walk', muscle: 'Back', isCustom: true);
    await StorageService.saveCustomExercise(exercise);
    await logWorkout(daysAgo(1), [anExercise('farmer walk', [aSet(40, 1)])]);
    await StorageService.saveWorkoutTemplate(WorkoutTemplate(id: 't', name: 'T', exerciseNames: ['Farmer walk', 'Dips']));
    await StorageService.saveRest('Farmer walk', const Duration(minutes: 4));
    await StorageService.saveCustomExercise(const ExerciseInfo(id: 'own', name: "Farmer's carry", muscle: 'Back', isCustom: true));
    expect(await StorageService.getExerciseHistory('Farmer walk'), isEmpty);
    expect(await StorageService.getExerciseHistory("Farmer's carry"), hasLength(1));
    expect((await StorageService.getWorkoutTemplates()).single.exerciseNames, ["Farmer's carry", 'Dips']);
    expect(await StorageService.getRest("farmer's carry"), const Duration(minutes: 4));
  });

  test('stays fast after years of workouts', () async {
    for (var day = 1; day <= 600; day++) {
      await logWorkout(daysAgo(day), [
        for (final name in ['Bench', 'Dips', 'Squat', 'Row', 'Curl']) anExercise(name, [for (var i = 0; i < 4; i++) aSet(100, 8)]),
      ]);
    }
    final watch = Stopwatch()..start();
    expect(await StorageService.getExerciseHistory('Bench'), hasLength(600));
    expect(watch.elapsedMilliseconds, lessThan(1000));
  });

  testWidgets('a new record is pointed out while training', (tester) async {
    await savePushTemplate();
    await logWorkout(daysAgo(7), [anExercise('Bench', [aSet(100, 8)])]);
    await logWorkout(daysAgo(0), [anExercise('Bench', []), anExercise('Dips', [])]);
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text('Start'));
    await tap(tester, find.byTooltip('More weight'));
    expect(find.textContaining('New record'), findsNothing);
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    expect(find.text('New record: heaviest set'), findsOneWidget);
    await tap(tester, find.byTooltip('Take back set 1 of Bench'));
    await tap(tester, find.byTooltip('Less weight'));
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    expect(find.textContaining('New record'), findsNothing);
  });
}
