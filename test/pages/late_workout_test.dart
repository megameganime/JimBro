import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/models/health_feature.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/widgets/day_change.dart';

import '../helpers.dart';

/// A workout that was started yesterday, with its last set [ago].
Future<void> trainLate(Duration ago, {bool finished = false}) => StorageService.saveWorkoutInstance(WorkoutInstance(
      id: 'late',
      templateId: 'push',
      name: 'Push',
      date: daysAgo(1),
      exercises: [anExercise('Bench', [aSet(80, 8)]), anExercise('Dips', [])],
      finished: finished,
      trainedSeconds: 1800,
      lastSetAt: DateTime.now().subtract(ago),
    ));

void main() {
  setUpAll(loadFonts);
  setUp(() async {
    useEmptyApp();
    addTearDown(() => DayChange.clock = DateTime.now);
    await savePushTemplate();
  });

  final continues = find.widgetWithText(ElevatedButton, 'Continue');

  testWidgets('it can be continued from the home page and stays one workout on its day', (tester) async {
    await trainLate(const Duration(minutes: 20));
    await startApp(tester);
    expect(find.text("YESTERDAY'S WORKOUT"), findsOneWidget);
    await tap(tester, continues);
    await tap(tester, find.byTooltip('Log set 1 of Dips'));
    await type(tester, field('Reps'), '12');
    await tap(tester, find.byTooltip('Log set 1 of Dips'));
    await tap(tester, find.text('Finish workout'));
    expect(find.text("YESTERDAY'S WORKOUT"), findsNothing);
    expect(find.text('PLAN OF THE DAY'), findsOneWidget);
    final workout = (await StorageService.getWorkoutInstancesForDate(daysAgo(1))).single;
    expect([workout.finished, workout.exercises.last.sets.single.reps], [true, 12]);
    expect(await StorageService.getWorkoutInstancesForDate(daysAgo(0)), isEmpty);
  });

  testWidgets('it comes before the workout that is planned for today', (tester) async {
    await StorageService.saveTrainingPlan(TrainingPlan(
        week: List.filled(7, WorkoutTemplate(id: 'push', name: 'Push', exerciseNames: ['Bench', 'Dips']))));
    await trainLate(const Duration(minutes: 20));
    await startApp(tester);
    expect(continues, findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Start'), findsNothing);
    await trainLate(const Duration(minutes: 20), finished: true);
    await tap(tester, find.text('Stats'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ElevatedButton, 'Start'), findsOneWidget);
  });

  testWidgets('the workouts page opens on its day, and goes on to today once it is over', (tester) async {
    await trainLate(const Duration(minutes: 20));
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    expect(find.text(Formats.date(daysAgo(1))), findsOneWidget);
    expect(continues, findsOneWidget);
    expect(find.textContaining('Finished'), findsNothing);

    await trainLate(const Duration(hours: 4));
    DayChange.clock = () => DateTime.now().add(const Duration(hours: 4));
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text(Formats.date(daysAgo(0))), findsOneWidget);
    expect(continues, findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(continues, findsNothing);
  });

  testWidgets('after the night it is finished like before', (tester) async {
    await trainLate(const Duration(hours: 7));
    await startApp(tester);
    expect(continues, findsNothing);
    await tap(tester, find.text('Workouts'));
    expect(find.text(Formats.date(daysAgo(0))), findsOneWidget);
    expect((await StorageService.getWorkoutInstancesForDate(daysAgo(1))).single.isFinished, isTrue);
  });

  test('other apps get it when it is over', () async {
    healthApps.state = HealthAccess.denied;
    await HealthSync.instance.turnOn(HealthFeature.shareWorkouts);
    // only what is logged from then on is shared
    await StorageService.setHealthFeature(HealthFeature.shareWorkouts, true);
    await trainLate(const Duration(minutes: 20));
    expect((await StorageService.getRecordsToShare(HealthFeature.shareWorkouts)).records, isEmpty);
  });
}
