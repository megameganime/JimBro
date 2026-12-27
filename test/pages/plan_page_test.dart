import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/pages/plan_page.dart';
import 'package:jim_bro/services/reminders.dart';

import '../helpers.dart';

final _today = DateTime.now().weekday - 1;

Future<List<WorkoutTemplate>> _save(List<String> names) async => [
      for (final name in names)
        await () async {
          final template = WorkoutTemplate(id: name.toLowerCase(), name: name, exerciseNames: ['Barbell Bench Press', 'My own']);
          await StorageService.saveWorkoutTemplate(template);
          return template;
        }(),
    ];

/// A plan with [template] in [days] days.
TrainingPlan _in(int days, WorkoutTemplate template) =>
    TrainingPlan(week: List.filled(7, null)..[(_today + days) % 7] = template);

Future<void> _choose(WidgetTester tester, String label, String option) async {
  await tap(tester, find.widgetWithText(DropdownButtonFormField<String?>, label));
  await tap(tester, find.text(option).last);
}

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  testWidgets('a planned workout can be started from the home page', (tester) async {
    await savePushTemplate();
    await logWorkout(daysAgo(7), [
      anExercise('Bench', [aSet(100, 8)]),
    ]);
    await startApp(tester);
    expect(find.text('Chest'), findsNothing);
    await tap(tester, find.text('Plan your training'));
    await _choose(tester, weekdays[_today], 'Push');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Push'), findsOneWidget);
    expect(find.text('Bench, Dips'), findsOneWidget);

    await tap(tester, find.text('Start'));
    expect(find.text('8 reps • 100.0 kg'), findsOneWidget, reason: 'the sets of last time');
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Continue'));
    await tap(tester, find.text('Finish workout'));
    if (find.text('Finish workout').evaluate().isNotEmpty) await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Next: Push on ${weekdays[_today]}'), findsOneWidget);
    final workouts = await StorageService.getWorkoutInstancesForDate(DateTime.now());
    expect([workouts.single.templateId, workouts.single.name, workouts.single.exercises.length], ['push', 'Push', 2]);
  });

  testWidgets('a rest day says what comes next', (tester) async {
    final [push] = await _save(['Push']);
    await StorageService.saveTrainingPlan(_in(1, push));
    await startApp(tester);
    expect(find.text('Rest day'), findsOneWidget);
    expect(find.text('Next: Push tomorrow'), findsOneWidget);
    expect(find.text('Start'), findsNothing);
    await tap(tester, find.byTooltip('Change the plan'));
    await _choose(tester, weekdays[(_today + 1) % 7], 'Rest day');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Plan your training'), findsOneWidget);
  });

  testWidgets('workouts can take turns', (tester) async {
    await _save(['Push', 'Pull', 'Legs']);
    await startApp(tester);
    await tap(tester, find.text('Plan your training'));
    await tap(tester, find.text('In turns'));
    for (final name in ['Push', 'Pull', 'Legs', 'Legs']) {
      await tap(tester, find.text('Add workout'));
      await tap(tester, find.text(name).last);
    }
    // both look the same and are on one line
    final buttons = [for (final label in ['Add workout', 'Change order']) find.widgetWithText(TextButton, label)];
    final [add, order] = [for (final button in buttons) tester.getRect(button)];
    expect([add.top, add.height], [order.top, order.height]);
    final [addIcon, orderIcon] = [
      for (final button in buttons) tester.getRect(find.descendant(of: button, matching: find.byType(Icon))),
    ];
    expect([addIcon.center.dy, addIcon.size], [orderIcon.center.dy, orderIcon.size]);

    await tap(tester, find.byTooltip('Remove workout 4'));
    await _choose(tester, 'Workout 1', 'Legs');
    await _choose(tester, 'Workout 3', 'Push');
    final plan = await StorageService.getTrainingPlan();
    expect([plan.rotates, ...plan.rotation.map((template) => template.id)], [true, 'legs', 'pull', 'push']);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Legs'), findsOneWidget);
    expect(find.text('Chest'), findsOneWidget, reason: 'the muscles of the known exercises');
  });

  test('turns go on after missed days, and only count workouts with sets', () async {
    final templates = await _save(['Push', 'Pull', 'Legs']);
    await StorageService.saveTrainingPlan(TrainingPlan(rotates: true, rotation: templates));
    final bench = [anExercise('Bench', [aSet(100, 8)])];
    Future<List<Object?>> today() async {
      final plan = await StorageService.getPlanOfTheDay();
      return [plan.template?.id, plan.next?.template.id, plan.isDone];
    }

    expect(await today(), ['push', 'pull', false]);
    await logWorkout(daysAgo(9), bench);
    expect(await today(), ['pull', 'legs', false]);
    await logWorkout(daysAgo(8), [anExercise('Bench', [])], template: 'pull');
    await logWorkout(daysAgo(7), bench, template: 'other');
    expect(await today(), ['pull', 'legs', false]);
    await logWorkout(daysAgo(0), [anExercise('Bench', [])], template: 'pull');
    expect(await today(), ['pull', 'legs', false]);
    await logWorkout(daysAgo(0), bench, template: 'pull', finished: true);
    expect(await today(), ['pull', 'legs', true]);
  });

  test('a plan survives when its templates are renamed or deleted', () async {
    final [push, pull] = await _save(['Push', 'Pull']);
    await StorageService.saveTrainingPlan(TrainingPlan(week: _in(0, push).week, rotation: [push, pull]));
    await StorageService.saveWorkoutTemplate(WorkoutTemplate(id: 'push', name: 'Chest day', exerciseNames: []));
    expect((await StorageService.getPlanOfTheDay()).template?.name, 'Chest day');
    await StorageService.deleteWorkoutTemplate('push');
    final plan = await StorageService.getTrainingPlan();
    expect([plan.isEmpty, plan.rotates], [true, false]);
    expect(plan.rotation.single.id, 'pull');
    expect((await StorageService.getPlanOfTheDay()).template, isNull);
  });

  testWidgets('reminds on training days', (tester) async {
    final [push] = await _save(['Push']);
    await StorageService.saveTrainingPlan(_in(2, push));
    await startApp(tester);
    await tap(tester, find.byTooltip('Training reminder'));
    await tap(tester, find.widgetWithText(SwitchListTile, 'Training'));
    expect((await StorageService.getReminders()).training, 17 * 60);
    await tap(tester, find.text('Done'));
    final reminder = (Reminders.instance.notifications as FakeNotifications).planned.single;
    expect([reminder.kind, reminder.title, reminder.body, reminder.time.weekday - 1],
        [ReminderKind.training, 'Time to train', 'Push', (_today + 2) % 7]);
  });

  testWidgets('fills in the weekly training of the stats page', (tester) async {
    final [push] = await _save(['Push']);
    await StorageService.saveTrainingPlan(TrainingPlan(week: [push, null, push, null, push, null, null]));
    await startApp(tester);
    await tap(tester, find.text('Stats'));
    await tester.scrollUntilVisible(find.text('Use training plan'), 200, scrollable: find.byType(Scrollable).first);
    await tap(tester, find.text('Use training plan'));
    expect(find.text('Weight lifting, 3 × 60 min a week'), findsOneWidget);
    expect(find.text('Use training plan'), findsNothing);
    await StorageService.saveTrainingPlan(TrainingPlan(week: [push, push, push, null, push, null, null]));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Stats'));
    await tester.scrollUntilVisible(find.text('Use training plan'), 200, scrollable: find.byType(Scrollable).first);
    await tap(tester, find.text('Use training plan'));
    expect(find.text('Weight lifting, 4 × 60 min a week'), findsOneWidget);
    expect((await StorageService.getBodyAnalysis()).trainingWeek, hasLength(1));
  });
}
