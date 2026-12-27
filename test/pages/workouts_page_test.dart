import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(() async {
    useEmptyApp();
    await savePushTemplate();
  });

  final templateMenu = find.byType(DropdownButtonFormField<String?>);
  final dialog = find.byType(AlertDialog);
  Finder inDialog(String text) => find.descendant(of: dialog, matching: find.text(text));

  Future<void> logLastWeek() => logWorkout(daysAgo(7), [
        anExercise('Bench', [aSet(60, 8), aSet(65, 6)]),
        anExercise('Dips', [aSet(10, 12)]),
      ]);

  Future<void> open(WidgetTester tester) async {
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
  }

  Future<void> chooseTemplate(WidgetTester tester, String name) async {
    await tap(tester, templateMenu);
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  Future<List<WorkoutInstance>> today() => StorageService.getWorkoutInstancesForDate(DateTime.now());

  group('last time', () {
    testWidgets('stays visible from choosing the template until the workout is finished', (tester) async {
      await logLastWeek();
      await open(tester);
      await tap(tester, find.byTooltip('Create workout'));
      await chooseTemplate(tester, 'Push');
      expect(find.text('8 reps • 60.0 kg'), findsOneWidget);
      await tap(tester, find.text('Add Workout'));

      await tap(tester, find.text('2 exercise(s)'));
      expect(find.text('8 reps • 60.0 kg'), findsOneWidget, reason: 'on the card');
      await tap(tester, find.byIcon(Icons.edit).first);
      expect(inDialog('6 reps • 65.0 kg'), findsOneWidget, reason: 'while editing an exercise');
      await tap(tester, find.text('Add Set'));
      await type(tester, field('Reps'), '9');
      await type(tester, field('kg'), '62,5');
      await tap(tester, find.text('Save'));
      expect(find.text('- 9 reps • 62.5 kg'), findsOneWidget);
      expect(find.text('8 reps • 60.0 kg'), findsOneWidget, reason: 'after the first set');
      await tap(tester, find.text('Edit'));
      expect(inDialog('12 reps • 10.0 kg'), findsOneWidget, reason: 'while editing the workout');
      await tap(tester, find.text('Cancel'));

      await tap(tester, find.text('Finish workout'));
      expect(find.text('8 reps • 60.0 kg'), findsNothing);
      expect((await today()).single.finished, isTrue);
      await tap(tester, find.text('Resume workout'));
      expect(find.text('8 reps • 60.0 kg'), findsOneWidget);
    });

    testWidgets('is matched by name when the ids differ, in the chosen unit', (tester) async {
      await logWorkout(daysAgo(7), [anExercise('bench ', [aSet(100, 5)], id: 'old-id')]);
      await logWorkout(daysAgo(0), [anExercise('Bench', [])]);
      await StorageService.setUnit(WeightUnit.lb);
      await open(tester);
      await tap(tester, find.text('1 exercise(s)'));
      expect(find.text('5 reps • 220.5 lb'), findsOneWidget);
      await tap(tester, find.byTooltip('Units: lb (tap to switch to kg)'));
      expect(find.text('5 reps • 100.0 kg'), findsOneWidget);
    });
  });

  group('score', () {
    // the card reads out its texts together
    Finder score(String label) => find.bySemanticsLabel(RegExp('$label(\n|\$)'));

    testWidgets('shows whether a finished workout was better than last time', (tester) async {
      await logLastWeek();
      await logWorkout(daysAgo(0), finished: true, [
        anExercise('Bench', [aSet(62.5, 8), aSet(67.5, 6)]),
        anExercise('Dips', [aSet(10, 10)]),
      ]);
      await open(tester);
      // (60 + 20) x 38 / 20 + (65 + 20) x 36 / 20 = 305 last week, plus 63 for the dips
      expect(score('Score 374, 6 better than last time'), findsOneWidget);
      await tap(tester, find.text('2 exercise(s) • Finished'));
      expect(score('Score 314, 9 better than last time'), findsOneWidget);
      expect(score('Score 60, 3 worse than last time'), findsOneWidget);
      await tap(tester, find.text('Score 60'));
      expect(inDialog('Score'), findsOneWidget);
    });

    testWidgets('does not call an unfinished workout worse', (tester) async {
      await logLastWeek();
      await logWorkout(daysAgo(0), [
        anExercise('Bench', [aSet(60, 8)]),
        anExercise('Dips', []),
      ]);
      await open(tester);
      expect(score('Score 152, last time 368'), findsOneWidget);
    });

    testWidgets('compares workouts without a template by exercise', (tester) async {
      await logLastWeek();
      await logWorkout(daysAgo(0), template: null, finished: true, [anExercise('Bench', [aSet(60, 8), aSet(65, 6)])]);
      await open(tester);
      expect(score('Score 305'), findsOneWidget);
      await tap(tester, find.text('1 exercise(s) • Finished'));
      expect(score('Score 305, same as last time'), findsOneWidget);
    });
  });

  group('suggestions', () {
    testWidgets('complete exercise names from the library and earlier workouts', (tester) async {
      await logWorkout(daysAgo(3), [anExercise('Pec stretch', [])], template: null);
      await open(tester);
      await tap(tester, find.byTooltip('Create workout'));
      await tap(tester, find.text('Add Exercise'));
      await type(tester, field('Exercise name'), 'pec');
      expect(find.text('Pec stretch'), findsOneWidget);
      await tap(tester, find.text('Pec Deck'));
      expect(field('Pec Deck'), findsOneWidget);
      expect(find.text('Swap'), findsOneWidget, reason: 'it is recognised as a library exercise');
    });

    testWidgets('offer the numbers from last time', (tester) async {
      await logLastWeek();
      await open(tester);
      await tap(tester, find.byTooltip('Create workout'));
      await chooseTemplate(tester, 'Push');
      await tap(tester, find.text('Add Set').first);
      await tap(tester, field('kg'));
      expect(find.text('60.0'), findsOneWidget);
      await tap(tester, find.text('65.0'));
      expect(field('65.0'), findsOneWidget);
      await type(tester, field('Reps'), '7');
      await tap(tester, find.text('Add Workout'));
      expect((await today()).single.exercises.first.sets.single.weightKg, 65);
    });

    testWidgets('are in pounds when that is the chosen unit', (tester) async {
      await logLastWeek();
      await StorageService.setUnit(WeightUnit.lb);
      await open(tester);
      await tap(tester, find.byTooltip('Create workout'));
      await chooseTemplate(tester, 'Push');
      await tap(tester, find.text('Add Set').first);
      await tap(tester, field('lb'));
      expect(find.text('60.0'), findsNothing);
      await tap(tester, find.text('132.3'));
      expect(field('132.3'), findsOneWidget);
    });
  });

  group('templates', () {
    testWidgets('are only offered for saving after a change', (tester) async {
      await open(tester);
      await tap(tester, find.byTooltip('Create workout'));
      await chooseTemplate(tester, 'Push');
      expect(find.text('Save Template'), findsNothing);
      await tap(tester, find.text('Add Set').first);
      expect(find.text('Save Template'), findsNothing, reason: 'sets are not part of a template');
      await type(tester, field('Push').first, 'Push day');
      expect(find.text('Save Template'), findsOneWidget);
      await type(tester, field('Push day').first, 'Push');
      expect(find.text('Save Template'), findsNothing);
    });

    testWidgets('can be deleted without breaking the workouts made from them', (tester) async {
      await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(60, 8)])], template: 'deleted');
      await open(tester);
      await tap(tester, find.text('1 exercise(s)'));
      await tap(tester, find.text('Edit'));
      await tap(tester, find.text('Save Changes'));
      expect((await today()).single.exercises.single.sets.single.reps, 8);
    });

    testWidgets('keep their history when updated, and a new one can be saved instead', (tester) async {
      await logLastWeek();
      await open(tester);
      for (final (button, names) in [
        ('Update', ['Push 2']),
        ('Save as new', ['Push 2', 'Push 3']),
      ]) {
        await tap(tester, find.byTooltip('Create workout'));
        await chooseTemplate(tester, names.length == 1 ? 'Push' : 'Push 2');
        await tester.enterText(find.byType(TextField).first, names.last);
        await tester.pumpAndSettle();
        await tap(tester, find.text('Save Template'));
        await tap(tester, find.text(button));
        expect((await StorageService.getWorkoutTemplates()).map((template) => template.name), names);
      }
      expect((await StorageService.getWorkoutTemplates()).first.id, 'push');
    });

    testWidgets('can be deleted, but the built-in ones cannot', (tester) async {
      await open(tester);
      await tap(tester, find.byTooltip('Create workout'));
      await chooseTemplate(tester, 'Built-in: Upper (Strength) 1');
      await tap(tester, find.byTooltip('Template options'));
      expect(find.text('Delete'), findsNothing);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();
      expect(find.textContaining('Target: '), findsWidgets);
      await chooseTemplate(tester, 'Push');
      await tap(tester, find.byTooltip('Template options'));
      await tap(tester, find.text('Delete'));
      await tap(tester, find.text('Delete'));
      expect(await StorageService.getWorkoutTemplates(), isEmpty);
    });
  });

  testWidgets('exercises can be swapped and reordered in a built-in template', (tester) async {
    await open(tester);
    await tap(tester, find.byTooltip('Create workout'));
    await chooseTemplate(tester, 'Built-in: Upper (Strength) 1');
    await tap(tester, find.text('Swap').at(1));
    await tap(tester, find.text('Pec Deck'));

    await tap(tester, find.text('Change order'));
    final handle = tester.getCenter(find.byIcon(Icons.drag_handle).at(1));
    final drag = await tester.startGesture(handle);
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(const Offset(0, -10));
      await tester.pump(const Duration(milliseconds: 20));
    }
    await drag.up();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Done'));
    await tap(tester, find.text('Add Workout'));

    final workout = (await today()).single;
    expect(workout.exercises.first.name, 'Pec Deck');
    expect(workout.exercises.first.target, isNotNull);
  });

  testWidgets('an exercise can be added from the library, and a new one to it', (tester) async {
    await open(tester);
    await tap(tester, find.byTooltip('Create workout'));
    await tap(tester, find.text('From library'));
    await type(tester, find.byType(TextField).first, 'calves');
    await tap(tester, find.text('Seated Calf Raise'));
    expect(field('Seated Calf Raise'), findsOneWidget);

    await tap(tester, find.text('Add Exercise'));
    await type(tester, field('Exercise name').last, 'Plate Pinch');
    await tap(tester, find.text('Add to library'));
    await type(tester, field('Muscle'), 'Forearms');
    await tap(tester, find.text('Save'));
    expect((await StorageService.getCustomExercises()).single.name, 'Plate Pinch');
    expect(find.text('Add to library'), findsNothing);
  });

  testWidgets('the same exercise twice in a workout is edited separately', (tester) async {
    await logWorkout(daysAgo(0), [
      anExercise('Bench', [aSet(40, 5)]),
      anExercise('Bench', [aSet(40, 7)]),
    ]);
    await open(tester);
    await tap(tester, find.text('2 exercise(s)'));
    await tap(tester, find.byIcon(Icons.edit).last);
    await type(tester, field('Reps'), '9');
    await tap(tester, find.text('Save'));
    expect((await today()).single.exercises.map((exercise) => exercise.sets.single.reps), [5, 9]);
    await tap(tester, find.byIcon(Icons.edit).last);
    await tap(tester, find.text('Delete').last);
    expect((await today()).single.exercises.single.sets.single.reps, 5);
  });

  testWidgets('a tap outside or Escape does not discard a workout', (tester) async {
    await open(tester);
    await tap(tester, find.byTooltip('Create workout'));
    await type(tester, field('Workout name'), 'Leg day');
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(inDialog('Leg day'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(dialog, findsNothing);
  });

  testWidgets('the calendar highlights workout days and opens them', (tester) async {
    final day = DateTime(DateTime.now().year - 1, 3, 10);
    await logWorkout(day, [anExercise('Bench', [aSet(61, 8)])]);
    await open(tester);
    await tap(tester, find.byTooltip('Pick date'));
    await tap(tester, find.byIcon(Icons.arrow_drop_down));
    await tap(tester, find.byTooltip('Previous year'));
    await tap(tester, find.text('Mar'));
    await tap(tester, find.text('10'));
    expect(find.text('1 exercise(s) • Finished'), findsOneWidget);
    await tap(tester, find.text('1 exercise(s) • Finished'));
    expect(find.text('- 8 reps • 61.0 kg'), findsOneWidget);
    expect(find.text('Finish workout'), findsNothing);
    await tap(tester, find.byTooltip('Pick date'));
    await tap(tester, find.text('Today'));
    expect(find.textContaining('No workouts for'), findsOneWidget);
  });

  group('a workout', () {
    Future<void> choose(WidgetTester tester, String action) async {
      await tap(tester, find.byTooltip('More'));
      await tester.tap(find.text(action).last);
      await tester.pumpAndSettle();
    }

    testWidgets('can be deleted and brought back, also from another day', (tester) async {
      await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(40, 5)]), anExercise('Dips', [aSet(0, 9)])]);
      await open(tester);
      await tap(tester, find.text('2 exercise(s)'));
      await choose(tester, 'Delete');
      expect(await today(), isEmpty);

      await tap(tester, find.byTooltip('Pick date'));
      await tap(tester, find.byTooltip('Previous month'));
      await tap(tester, find.text('10'));
      await tap(tester, find.text('Undo'));
      expect((await today()).single.exercises.map((exercise) => exercise.name), ['Bench', 'Dips']);
    });

    testWidgets('gets a deleted exercise back in its place', (tester) async {
      await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(40, 5)]), anExercise('Dips', [aSet(0, 9)])]);
      await open(tester);
      await tap(tester, find.text('2 exercise(s)'));
      await tap(tester, find.byIcon(Icons.edit).first);
      await tap(tester, find.text('Delete').last);
      expect((await today()).single.exercises.single.name, 'Dips');
      expect(find.text('Deleted Bench'), findsOneWidget);
      await tap(tester, find.text('Undo'));
      expect((await today()).single.exercises.map((exercise) => exercise.name), ['Bench', 'Dips']);
    });

    testWidgets('can only be brought back until something else changes or the page closes', (tester) async {
      await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(40, 5)]), anExercise('Dips', [])]);
      await open(tester);
      await tap(tester, find.text('2 exercise(s)'));
      await tap(tester, find.byIcon(Icons.edit).last);
      await tap(tester, find.text('Delete').last);
      await tap(tester, find.text('Finish workout'));
      expect(find.text('Undo'), findsNothing);
      await choose(tester, 'Delete');
      expect(find.text('Undo'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
    });

    testWidgets('shows its name and can get another one', (tester) async {
      await savePushTemplate();
      await open(tester);
      await tap(tester, find.byTooltip('Create workout'));
      await chooseTemplate(tester, 'Push');
      await tap(tester, find.text('Add Workout'));
      expect(find.text('Push'), findsOneWidget);

      await StorageService.deleteWorkoutTemplate('push');
      await tap(tester, find.text('2 exercise(s)'));
      await tap(tester, find.text('Edit'));
      await type(tester, field('Workout name'), 'Chest day');
      await tap(tester, find.text('Save Changes'));
      expect(find.text('Chest day'), findsOneWidget);
      expect((await today()).single.name, 'Chest day');
    });

    testWidgets('can be repeated today', (tester) async {
      final day = DateTime(DateTime.now().year - 1, 3, 10);
      await logWorkout(day, [anExercise('Bench', [aSet(61, 8)]), anExercise('Dips', [])], template: null);
      await open(tester);
      await tap(tester, find.byTooltip('Pick date'));
      await tap(tester, find.byIcon(Icons.arrow_drop_down));
      await tap(tester, find.byTooltip('Previous year'));
      await tap(tester, find.text('Mar'));
      await tap(tester, find.text('10'));
      await tap(tester, find.text('2 exercise(s) • Finished'));
      await choose(tester, 'Repeat today');

      final repeated = (await today()).single;
      expect([for (final exercise in repeated.exercises) (exercise.name, exercise.sets.length)], [('Bench', 0), ('Dips', 0)]);
      await tap(tester, find.text('2 exercise(s)'));
      expect(find.text('8 reps • 61.0 kg'), findsOneWidget, reason: 'the old sets are last time\'s');
      await tap(tester, find.byTooltip('More'));
      expect(find.text('Repeat today'), findsNothing, reason: 'it already is today');
      expect((await StorageService.getWorkoutInstancesForDate(day)).single.exercises.first.sets, hasLength(1));
    });

    for (final (kind, template) in [('an own', 'push'), ('a built-in', 'preset-upper-strength-1'), ('no', null)]) {
      testWidgets('from $kind template can become a template', (tester) async {
        await savePushTemplate();
        await logWorkout(daysAgo(0), [anExercise('Curl', [aSet(12, 8)])], template: template);
        await open(tester);
        await tap(tester, find.text('1 exercise(s)'));
        await choose(tester, 'Save as template');
        await type(tester, field('Template name'), 'Arms');
        await tap(tester, find.text('Save'));

        final arms = (await StorageService.getWorkoutTemplates()).firstWhere((saved) => saved.name == 'Arms');
        expect(arms.exerciseNames, ['Curl']);
        final workout = (await today()).single;
        expect(workout.templateId, template ?? arms.id);
        // a week later
        await StorageService.saveWorkoutInstance(WorkoutInstance(id: 'old', templateId: workout.templateId, date: daysAgo(7), exercises: workout.exercises));
        await StorageService.deleteWorkoutInstance(workout.id);
        await tap(tester, find.byTooltip('Create workout'));
        await chooseTemplate(tester, 'Arms');
        expect(find.text('8 reps • 12.0 kg'), findsOneWidget);
      });
    }
  });

  testWidgets('own templates can have targets', (tester) async {
    await savePushTemplate();
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.byTooltip('Create workout'));
    await tap(tester, find.byType(DropdownButtonFormField<String?>));
    await tap(tester, find.text('Push').last);
    expect(find.text('Save Template'), findsNothing);
    await tap(tester, find.text('Set target').first);
    await type(tester, field('Sets'), '3');
    await type(tester, field('Up to').first, '4');
    await type(tester, field('Reps'), '8');
    await type(tester, field('Up to').at(1), '6');
    await tap(tester, find.text('Save'));
    expect(find.text('Must be 8 or more'), findsOneWidget);
    await type(tester, field('Up to').at(1), '10');
    await type(tester, field('Warm-up sets'), '4');
    await tap(tester, find.text('Save'));
    expect(find.text('Fewer than the sets'), findsOneWidget);
    await type(tester, field('Warm-up sets'), '1');
    await tap(tester, find.text('Save'));
    const target = '3–4 sets of 8–10 reps, including 1 warm-up set';
    expect(find.text('Target: $target'), findsOneWidget);
    await tap(tester, find.text('Save Template'));
    await tap(tester, find.text('Update'));
    expect((await StorageService.getWorkoutTemplates()).single.exerciseTargets, [target, null]);

    await tap(tester, find.byTooltip('Create workout'));
    await tap(tester, find.byType(DropdownButtonFormField<String?>));
    await tap(tester, find.text('Push').last);
    await tap(tester, find.text('Target: $target'));
    await tap(tester, find.text('No target'));
    expect(find.text('Set target'), findsNWidgets(2));
  });
}
