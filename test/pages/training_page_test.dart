import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/widgets/rest_bar.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  late FakeNotifications notifications;
  late DateTime now;

  setUp(() async {
    notifications = useEmptyApp();
    now = DateTime.now();
    RestBar.clock = () => now;
    addTearDown(() => RestBar.clock = DateTime.now);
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

  testWidgets('sets that could not be saved are pointed out until they are', (tester) async {
    await start(tester);
    final problem = find.textContaining("Your last changes aren't saved");
    await refuseToSave(true);
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    expect(problem, findsOneWidget);
    expect(find.textContaining('Rest '), findsOneWidget, reason: 'the timer still runs');
    await tap(tester, find.text('Try again'));
    expect(problem, findsOneWidget);
    expect(await sets(), [[], []]);
    await tap(tester, find.text('Finish workout'));
    expect(problem, findsOneWidget, reason: 'the page stays open');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Stay'));
    expect(problem, findsOneWidget);
    await refuseToSave(false);
    await tap(tester, find.text('Try again'));
    expect(problem, findsNothing);
    expect(await sets(), [[(60.0, 10)], []]);
  });

  testWidgets('a set that could not be saved is saved with the next one, or when leaving', (tester) async {
    await start(tester);
    final problem = find.textContaining("Your last changes aren't saved");
    await refuseToSave(true);
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    await refuseToSave(false);
    await tap(tester, find.byTooltip('Log set 2 of Bench'));
    expect(problem, findsNothing);
    expect(await sets(), [[(60.0, 10), (80.0, 8)], []]);

    await refuseToSave(true);
    await tap(tester, find.byTooltip('Log set 1 of Dips'));
    expect(problem, findsOneWidget);
    await refuseToSave(false);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Finish workout'), findsNothing, reason: 'back on the page with the workouts');
    expect(await sets(), [[(60.0, 10), (80.0, 8)], [(0.0, 12)]]);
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

  testWidgets('the plates of a weight are shown, with warm-up sets to add', (tester) async {
    await logWorkout(daysAgo(7), [anExercise('Bench', [aSet(100, 5)]), anExercise('DB Curl', [aSet(10, 12)])]);
    await logWorkout(daysAgo(0), name: 'Push', [anExercise('Bench', []), anExercise('DB Curl', [])]);
    await open(tester);
    await tap(tester, find.byTooltip('Plates'));
    expect(find.text('25 + 15 on each side'), findsOneWidget);
    expect(find.textContaining('10 reps • 20.0 kg • '), findsOneWidget);
    await tap(tester, find.text('Add warm-up sets'));
    expect(find.text('10 reps • 20.0 kg • Warm-up'), findsOneWidget);
    expect(find.text('3 reps • 75.0 kg • Warm-up'), findsOneWidget);

    // a weight the plates can't make
    await tap(tester, find.text('5 reps • 100.0 kg'));
    await type(tester, field('kg'), '101');
    await tap(tester, find.byTooltip('Plates'));
    expect(find.text('Add warm-up sets'), findsNothing, reason: 'there are some');
    await tap(tester, find.text('102.5 kg'));
    expect(find.text('5 reps • 102.5 kg'), findsOneWidget);
    expect(tester.widget<TextField>(field('kg')).controller!.text, '102.5');

    // another bar
    await tap(tester, find.byTooltip('Plates'));
    await tap(tester, find.text('Bar and plates'));
    await type(tester, field('Bar (kg)'), '15');
    await tap(tester, find.byTooltip('More 0.5 kg'));
    await tap(tester, find.text('Save'));
    expect((await StorageService.getBarSetup(WeightUnit.kg)).pairs[0.5], 1);
    expect((await StorageService.getBarSetup(WeightUnit.lb)).bar, 45, reason: 'has its own');
    await tap(tester, find.text('Close'));

    await tap(tester, find.text('12 reps • 10.0 kg'));
    expect(find.byTooltip('Plates'), findsNothing, reason: 'dumbbells have none');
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

  group('the rest timer', () {
    Future<void> pass(WidgetTester tester, Duration time) async {
      now = now.add(time);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
    }

    testWidgets('starts after a set and goes away when it is over or skipped', (tester) async {
      await start(tester);
      expect(find.textContaining('Rest '), findsNothing);
      await tap(tester, find.byTooltip('Log set 1 of Bench'));
      expect(find.text('Rest 2:00'), findsOneWidget);
      await pass(tester, const Duration(seconds: 75));
      expect(find.text('Rest 0:45'), findsOneWidget);
      await pass(tester, const Duration(seconds: 46));
      expect(find.textContaining('Rest '), findsNothing);

      await tap(tester, find.byTooltip('Log set 2 of Bench'));
      await tap(tester, find.text('Skip'));
      expect(find.textContaining('Rest '), findsNothing);
      await tap(tester, find.byTooltip('Log set 1 of Dips'));
      expect(find.textContaining('Rest '), findsNothing, reason: 'that was the last set');
    });

    testWidgets('remembers its length for each exercise', (tester) async {
      await start(tester);
      await tap(tester, find.byTooltip('Log set 1 of Bench'));
      await tap(tester, find.text('+30 s'));
      await tap(tester, find.text('+30 s'));
      expect(find.text('Rest 3:00'), findsOneWidget);
      await tap(tester, find.byTooltip('Log set 1 of Dips'));
      expect(find.text('Rest 2:00'), findsOneWidget);
      await tap(tester, find.text('−30 s'));
      expect(find.text('Rest 1:30'), findsOneWidget);
      await tap(tester, find.byTooltip('Take back set 1 of Bench'));
      await tap(tester, find.byTooltip('Log set 1 of Bench'));
      expect(find.text('Rest 3:00'), findsOneWidget);
      expect(await StorageService.getRest(' bench'), const Duration(minutes: 3));
      expect(await StorageService.getRest('Dips'), const Duration(seconds: 90));
    });

    testWidgets('is right after using another app, and a notification tells when it is over', (tester) async {
      void go(List<AppLifecycleState> states) => states.forEach(tester.binding.handleAppLifecycleStateChanged);
      const away = [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused];
      const back = [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed];
      await start(tester);
      await tap(tester, find.byTooltip('Log set 1 of Bench'));
      expect(notifications.restEnd, isNull);
      go(away);
      expect(notifications.restEnd, now.add(const Duration(minutes: 2)));
      now = now.add(const Duration(minutes: 1));
      go(back);
      await tester.pumpAndSettle();
      expect(find.text('Rest 1:00'), findsOneWidget);
      expect(notifications.restEnd, isNull);

      go(away);
      now = now.add(const Duration(minutes: 5));
      go(back);
      await tester.pumpAndSettle();
      expect(find.textContaining('Rest '), findsNothing);
    });

    testWidgets('measures how long the workout takes', (tester) async {
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(9), 80));
      Future<ActivityEntry> workout() async => (await StorageService.getCaloriePlan()).activities.last;
      await start(tester);
      await tap(tester, find.byTooltip('Log set 1 of Bench'));
      expect((await workout()).minutes, 1);
      now = now.add(const Duration(minutes: 10));
      await tap(tester, find.byTooltip('Log set 2 of Bench'));
      now = now.add(const Duration(minutes: 9, seconds: 15));
      await tap(tester, find.byTooltip('Log set 1 of Dips'));
      final entry = await workout();
      expect([entry.minutes, entry.kcal], [20, 67], reason: '20 minutes at 2.5 x 80 kcal an hour');
      expect((await StorageService.getCaloriePlan()).activities.first.minutes, 9, reason: 'three sets logged before');

      // changing it later keeps the time
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, find.textContaining('exercise(s)'));
      await tap(tester, find.text('Edit'));
      await tap(tester, find.text('Save Changes'));
      expect((await workout()).minutes, 20);
    });
  });

  testWidgets('the rest timer can be allowed to be on time', (tester) async {
    notifications.onTime = false;
    await start(tester);
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('Tell me on time'));
    expect(notifications.onTime, isTrue);
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.byTooltip('Tell me on time'), findsNothing);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
  });

  testWidgets('the suggested set is filled in with one tap', (tester) async {
    Exercise bench(List<SetEntry> sets) => Exercise(id: 'curl', name: 'Curl', sets: sets, target: '3 sets of 6–8 reps');
    await logWorkout(daysAgo(7), [bench([aSet(10, 12), aSet(20, 8), aSet(20, 8)])], template: 'arms', id: 'arms1');
    await logWorkout(daysAgo(0), [bench([])], template: 'arms');
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text('Start'));

    // the step can be changed on the page of the exercise
    await tap(tester, find.byTooltip('About Curl'));
    await tap(tester, find.text('Weight step: 2.5 kg'));
    await type(tester, field('Add at a time (kg)'), '0');
    await tap(tester, find.text('Save'));
    expect(find.text('Enter a weight'), findsOneWidget);
    await type(tester, field('Add at a time (kg)'), '1');
    await tap(tester, find.text('Save'));
    expect(find.text('Weight step: 1.0 kg'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tap(tester, find.text('Try 6 reps • 21.0 kg'));
    expect(find.text('12 reps • 10.0 kg'), findsOneWidget);
    expect(find.text('6 reps • 21.0 kg'), findsNWidgets(2));
    expect(find.textContaining('Try '), findsNothing);
    await tap(tester, find.byTooltip('More weight'));
    expect(find.text('12 reps • 11.0 kg'), findsOneWidget);
  });

  testWidgets('an easier week has fewer sets, and the weeks after it go on from before', (tester) async {
    const id = 'preset-lower-strength-1', name = 'Smith Machine Squat';
    Exercise squat(List<SetEntry> sets, String target) => Exercise(id: 'squat', name: name, sets: sets, target: target);
    const usual = '5–7 sets of 6–8 reps, including 2–4 warm-up sets', easy = '4–6 sets of 6–8 reps, including 2–4 warm-up sets';
    SetEntry warmUp() => aSet(40, 10).copyWith(kind: SetKind.warmUp);
    SetEntry working(double weight, int reps) => aSet(weight, reps).copyWith(kind: SetKind.working);
    await logWorkout(daysAgo(14), template: id, id: 'usual', [
      squat([warmUp(), warmUp(), working(100, 8), working(100, 8), working(100, 8)], usual),
    ]);
    await logWorkout(daysAgo(0), template: '$id-easy', id: 'easy', [squat([], easy)]);
    await open(tester);
    expect(find.textContaining('Easier week'), findsOneWidget);
    expect(find.text('10 reps • 40.0 kg • Warm-up'), findsNWidgets(2));
    expect(find.text('8 reps • 100.0 kg'), findsNWidgets(2), reason: 'one less than usual');
    expect(find.textContaining('Try '), findsNothing);

    await logWorkout(daysAgo(7), template: '$id-easy', id: 'easy', [squat([warmUp(), warmUp(), working(60, 6)], easy)]);
    await logWorkout(daysAgo(0), template: id, id: 'now', [squat([], usual)]);
    await tester.pumpWidget(const SizedBox()); // the app was closed
    await open(tester);
    expect(find.textContaining('Easier week'), findsNothing);
    expect(find.text('Try 6 reps • 102.5 kg'), findsOneWidget);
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
