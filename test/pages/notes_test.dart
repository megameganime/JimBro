import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/workout_models.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(() async {
    useEmptyApp();
    await logWorkout(daysAgo(7), [
      anExercise('Bench', [aSet(80, 8)]).copyWith(note: 'Left shoulder hurt'),
      anExercise('Dips', [aSet(0, 12)]),
    ]);
    await logWorkout(daysAgo(0), name: 'Push', [anExercise('Bench', []), anExercise('Dips', [])]);
  });

  Future<WorkoutInstance> today() async => (await StorageService.getWorkoutInstancesForDate(DateTime.now())).single;

  Future<void> open(WidgetTester tester, String button) async {
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text(button));
  }

  testWidgets('notes while training are kept and show up next time', (tester) async {
    await open(tester, 'Start');
    expect(find.text('Left shoulder hurt'), findsOneWidget, reason: 'from last time');
    await tap(tester, find.byTooltip('Notes on Bench'));
    await type(tester, field('Note for this workout'), 'Better again');
    await type(tester, field('Show every time'), 'Seat on 4');
    await tap(tester, find.text('Save'));
    expect([find.text('Better again'), find.text('Seat on 4')], everyElement(findsOneWidget));
    await tap(tester, find.byTooltip('Workout note'));
    await type(tester, field('Note'), 'Slept badly');
    await tap(tester, find.text('Save'));
    await tap(tester, find.byTooltip('Log set 1 of Bench'));

    await tester.pumpWidget(const SizedBox()); // the app was closed
    final workout = await today();
    expect([workout.note, workout.exercises.first.note, workout.exercises.last.note], ['Slept badly', 'Better again', null]);
    expect(await StorageService.getPinnedNotes(), {'bench': 'Seat on 4'});
    await open(tester, 'Continue');
    for (final note in ['Slept badly', 'Seat on 4', 'Left shoulder hurt', 'Better again']) {
      expect(find.text(note), findsOneWidget, reason: note);
    }

    // an empty note is gone
    await tap(tester, find.text('Better again'));
    await type(tester, field('Note for this workout'), '');
    await tap(tester, find.text('Save'));
    expect((await today()).exercises.first.note, isNull);
  });

  testWidgets('changing the order and editing keep the notes', (tester) async {
    await logWorkout(daysAgo(0), name: 'Push', [
      anExercise('Bench', [aSet(80, 8)]).copyWith(note: 'About the bench'),
      anExercise('Dips', []),
    ]);
    await StorageService.saveWorkoutInstance((await today()).copyWith(note: 'About it all'));
    await open(tester, 'Push');
    expect([find.text('About it all'), find.text('About the bench')], everyElement(findsOneWidget));
    await tap(tester, find.text('Edit'));
    await tap(tester, find.text('Change order'));
    final drag = await tester.startGesture(tester.getCenter(find.byIcon(Icons.drag_handle).at(1)));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(const Offset(0, -10));
      await tester.pump(const Duration(milliseconds: 20));
    }
    await drag.up();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Done'));
    await tap(tester, find.text('Save Changes'));
    final workout = await today();
    expect([for (final exercise in workout.exercises) (exercise.name, exercise.note)], [('Dips', null), ('Bench', 'About the bench')]);
    expect(workout.note, 'About it all');
    await tap(tester, find.text('Finish workout'));
    expect((await today()).note, 'About it all');
  });

  testWidgets('a swapped exercise shows its own pinned note', (tester) async {
    await StorageService.saveCustomExercise(const ExerciseInfo(id: 'x', name: 'Bench', muscle: 'Chest', isCustom: true));
    await StorageService.savePinnedNote('Bench', 'Seat on 4');
    await StorageService.savePinnedNote('dips', 'Lean forward');
    await open(tester, 'Push');
    await tap(tester, find.byIcon(Icons.edit).first);
    Finder inDialog(String text) => find.descendant(of: find.byType(Dialog), matching: find.text(text));
    expect(inDialog('Seat on 4'), findsOneWidget);
    await type(tester, field('Exercise name'), 'Dips');
    expect(inDialog('Seat on 4'), findsNothing);
    expect(inDialog('Lean forward'), findsOneWidget);
  });

  testWidgets('the page of an exercise shows and changes its notes', (tester) async {
    await open(tester, 'Push');
    await tap(tester, find.byTooltip('About Bench'));
    expect(find.text('Left shoulder hurt'), findsOneWidget);
    await tap(tester, find.byTooltip('Note'));
    await type(tester, field('Show every time'), 'Seat on 4');
    await tap(tester, find.text('Save'));
    expect(find.text('Seat on 4'), findsOneWidget);
  });

  test('earlier notes are suggested, those of the same exercise first', () async {
    await logWorkout(daysAgo(2), [anExercise('Dips', []).copyWith(note: 'Too fast')]);
    expect(await StorageService.getExerciseNotes('bench '), ['Left shoulder hurt', 'Too fast']);
    expect(await StorageService.getExerciseNotes('Dips'), ['Too fast', 'Left shoulder hurt']);
    await StorageService.saveCustomExercise(const ExerciseInfo(id: 'x', name: 'Bench', muscle: 'Chest', isCustom: true));
    await StorageService.savePinnedNote('Bench', 'Seat on 4');
    await StorageService.saveCustomExercise(const ExerciseInfo(id: 'x', name: 'Flat bench', muscle: 'Chest', isCustom: true));
    expect(await StorageService.getPinnedNotes(), {'flat bench': 'Seat on 4'}, reason: 'the note moves along');
  });
}
