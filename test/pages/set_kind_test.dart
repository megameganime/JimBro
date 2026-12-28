import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/widgets/rest_bar.dart';
import 'package:jim_bro/widgets/set_kind.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  Future<WorkoutInstance> today() async => (await StorageService.getWorkoutInstancesForDate(DateTime.now())).single;

  Finder item(String text) =>
      find.ancestor(of: find.text(text), matching: find.byWidgetPredicate((widget) => widget is PopupMenuEntry));

  Future<void> open(WidgetTester tester, String button) async {
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text(button));
  }

  testWidgets('a tap on the number changes what a set is, and it is shown next time', (tester) async {
    await logWorkout(daysAgo(7), [anExercise('Bench', [aSet(40, 10), aSet(80, 8)])]);
    await logWorkout(daysAgo(0), name: 'Push', [anExercise('Bench', [])]);
    await open(tester, 'Start');
    await tap(tester, find.byTooltip('Type of set 1 of Bench'));
    await tap(tester, item('Warm-up'));
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    expect(find.text('10 reps • 40.0 kg • Warm-up'), findsOneWidget);
    expect(find.text('W'), findsOneWidget);

    await tap(tester, find.byTooltip('Log set 2 of Bench'));
    await tap(tester, find.byTooltip('Type of set 2 of Bench'));
    await tap(tester, item('Reps left'));
    await tap(tester, find.widgetWithText(ChoiceChip, '2'));
    expect(find.text('8 reps • 80.0 kg • 2 left'), findsOneWidget);
    // changing the numbers keeps the rest
    await tap(tester, find.text('8 reps • 80.0 kg • 2 left'));
    await type(tester, field('Reps'), '9');
    final sets = (await today()).exercises.single.sets;
    expect([for (final set in sets) (set.reps, set.kind, set.repsLeft)], [(10, SetKind.warmUp, null), (9, SetKind.working, 2)]);

    await tap(tester, find.byTooltip('Type of set 2 of Bench'));
    await tap(tester, item('To failure'));
    expect((await today()).exercises.single.sets.last.repsLeft, isNull);
    expect((await StorageService.getWorkoutTable()).last.last, 'To failure');
  });

  testWidgets('existing workouts and their scores look the same as before', (tester) async {
    await logWorkout(daysAgo(7), [anExercise('Bench', [aSet(40, 10), aSet(80, 8)])]);
    await logWorkout(daysAgo(0), name: 'Push', [
      anExercise('Bench', [aSet(40, 10).copyWith(kind: SetKind.warmUp), aSet(80, 8).copyWith(kind: SetKind.working)]),
    ]);
    await open(tester, 'Push');
    expect(find.text(' = last time'), findsNWidgets(2));
    expect(find.text('- 10 reps • 40.0 kg • Warm-up'), findsOneWidget);
  });

  testWidgets('a warm-up can be changed to a normal set, and that is saved', (tester) async {
    const target = '3–4 sets of 6–8 reps, including 1–2 warm-up sets';
    await logWorkout(daysAgo(0), name: 'Push', [Exercise(id: 'b', name: 'Bench', sets: [], target: target)]);
    await open(tester, 'Start');
    expect(find.text('New warm-up set'), findsOneWidget);
    await tap(tester, find.byTooltip('Type of set 1 of Bench'));
    await tap(tester, item('Normal set'));
    expect(find.text('New set'), findsOneWidget);
    expect(find.text('W'), findsNothing);
    await type(tester, field('Reps'), '8');
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    expect((await today()).exercises.single.sets.single.kind, SetKind.working);

    // the next one is there right away, until the target is reached
    expect(find.text('8 reps • 0.0 kg'), findsNWidgets(2));
    await tap(tester, find.byTooltip('Log set 2 of Bench'));
    await tap(tester, find.byTooltip('Log set 3 of Bench'));
    expect([for (final set in (await today()).exercises.single.sets) set.kind], List.filled(3, SetKind.working));
    expect(find.byTooltip('Log set 4 of Bench'), findsNothing);
  });

  testWidgets('leaving out the warm-up lowers the score', (tester) async {
    final working = aSet(80, 8).copyWith(kind: SetKind.working);
    await logWorkout(daysAgo(7), [anExercise('Bench', [aSet(40, 10).copyWith(kind: SetKind.warmUp), working])]);
    await logWorkout(daysAgo(0), name: 'Push', finished: true, [anExercise('Bench', [working])]);
    await open(tester, 'Push');
    expect(find.byIcon(Icons.arrow_drop_down), findsNWidgets(2), reason: 'exercise and workout');
  });

  testWidgets('exercises can be connected to a superset, in templates too', (tester) async {
    await savePushTemplate();
    await logWorkout(daysAgo(7), [
      anExercise('Bench', [aSet(80, 8), aSet(80, 8)]),
      anExercise('Dips', [aSet(0, 12), aSet(0, 12)]),
    ]);
    await logWorkout(daysAgo(0), name: 'Push', [anExercise('Bench', []), anExercise('Dips', [])]);
    await open(tester, 'Push');
    await tap(tester, find.text('Edit'));
    await tap(tester, find.text('Superset'));
    expect(find.byType(SupersetLink), findsOneWidget);
    await tap(tester, find.text('Save Changes'));
    expect([for (final exercise in (await today()).exercises) exercise.superset], [true, false]);
    expect(find.byType(SupersetLink), findsOneWidget);

    // in turns, with a rest after both
    await tap(tester, find.text('Start'));
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    expect(find.byType(RestBar), findsNothing);
    await tap(tester, find.byTooltip('Log set 1 of Dips'));
    expect(find.byType(RestBar), findsOneWidget);
    await tap(tester, find.byTooltip('Log set 2 of Bench'));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tap(tester, find.byTooltip('More'));
    await tap(tester, find.text('Save as template'));
    await tap(tester, find.text('Save'));
    final template = (await StorageService.getWorkoutTemplates()).last;
    expect(template.exerciseSupersets, [true, false]);
    expect(WorkoutInstance.fromTemplate(template).exercises.first.superset, isTrue);
  });

  test('a deleted exercise leaves no superset with the wrong one', () async {
    Future<List<bool>> supersetsWithout(int index) async {
      await logWorkout(daysAgo(0), [
        for (final (name, superset) in [('A', true), ('B', false), ('C', false)]) anExercise(name, []).copyWith(superset: superset),
      ]);
      final undo = await StorageService.deleteWorkoutExercise((await today()).id, index);
      final left = [for (final exercise in (await today()).exercises) exercise.superset];
      await undo();
      expect((await today()).exercises.map((exercise) => exercise.superset), [true, false, false]);
      return left;
    }

    expect(await supersetsWithout(0), [false, false]);
    expect(await supersetsWithout(1), [false, false]);
    expect(await supersetsWithout(2), [true, false]);
  });
}
