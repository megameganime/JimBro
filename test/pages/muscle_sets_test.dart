import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/muscle_sets.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/models/workout_models.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  Finder bar(String label) => find.bySemanticsLabel(label);

  testWidgets('shows the sets of each week and what is behind them', (tester) async {
    final lastMonday = mondayOf(DateTime.now(), weeksAgo: 1);
    await logWorkout(DateTime.now(), [
      anExercise('Barbell Bench Press', [for (var i = 0; i < 12; i++) aSet(80, 8)]),
      anExercise('My own', [aSet(80, 8)]),
    ]);
    await logWorkout(lastMonday, [anExercise('Pull-Up', [aSet(0, 8)])]);
    await startApp(tester);
    await tap(tester, find.text('Stats'));
    await tester.scrollUntilVisible(find.text('Not in the library'.toUpperCase()), 200, scrollable: find.byType(Scrollable).first);
    expect(bar('Chest: 12 sets, within 10 to 20'), findsOneWidget);
    expect(bar('Back: 0 sets, below 10 to 20'), findsOneWidget);

    await tap(tester, find.byTooltip('Add My own to library'));
    await tap(tester, find.widgetWithText(ActionChip, 'Biceps'));
    await tap(tester, find.text('Save'));
    expect(bar('Biceps: 1 set, below 10 to 20'), findsOneWidget);
    expect(find.text('NOT IN THE LIBRARY'), findsNothing);

    await tap(tester, find.text('10–20 sets'));
    await type(tester, field('From'), '30');
    await tap(tester, find.text('Save'));
    expect(find.text('Enter a smaller and a bigger number'), findsOneWidget);
    await type(tester, field('From'), '5');
    await type(tester, field('To'), '8');
    await tap(tester, find.text('Save'));
    expect(bar('Chest: 12 sets, above 5 to 8'), findsOneWidget);
    expect(await StorageService.getSetRange(), (min: 5, max: 8));

    await tap(tester, find.byTooltip('Week before').last);
    await tap(tester, bar('Back: 1 set, below 5 to 8'));
    expect(find.text('Pull-Up'), findsOneWidget);
    await tap(tester, find.text('More for back'));
    expect(find.text('Exercise library'), findsOneWidget);
    expect(find.text('Barbell Bench Press'), findsNothing);
  });

  testWidgets('a plan and a template show their gaps before training', (tester) async {
    final template = WorkoutTemplate(
        id: 'push', name: 'Push', exerciseNames: ['Barbell Bench Press', 'DB Curl'], exerciseTargets: ['3 sets of 8 reps', null]);
    await StorageService.saveWorkoutTemplate(template);
    await StorageService.saveTrainingPlan(TrainingPlan(week: [template, null, null, template, null, null, null]));
    await startApp(tester);
    Navigator.of(tester.element(find.byType(Scaffold).first)).pushNamed('/plan');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text("Exercises without a target aren't counted."), 200, scrollable: find.byType(Scrollable).first);
    expect(bar('Chest: 6 sets, below 10 to 20'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tap(tester, find.text('Workouts'));
    await tap(tester, find.byTooltip('Create workout'));
    await tap(tester, find.byType(DropdownButtonFormField<String?>));
    await tap(tester, find.text('Push').last);
    await tap(tester, find.text('Sets per muscle'));
    expect(bar('Chest: 3 sets'), findsOneWidget);
  });
}
