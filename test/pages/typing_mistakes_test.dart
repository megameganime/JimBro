import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(() async {
    useEmptyApp();
    await savePushTemplate();
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(2), 80));
  });

  Future<List<double>> weights() async => [for (final entry in await StorageService.getWeights()) entry.weight];
  Future<List<SetEntry>> sets(int day) async =>
      (await StorageService.getWorkoutInstancesForDate(daysAgo(day))).single.exercises.first.sets;
  final question = find.text('Is that right?');

  testWidgets('a body weight on the home page', (tester) async {
    await startApp(tester);
    await tap(tester, find.byTooltip('Log weight or change goal').first);
    await type(tester, field('Current Weight (kg)'), '800');
    await type(tester, field('Weight Goal (kg)'), '7');
    await tap(tester, find.text('Save'));
    expect(find.text('Enter 20–500 kg'), findsNWidgets(2));
    await type(tester, field('Weight Goal (kg)'), '');
    await type(tester, field('Current Weight (kg)'), '18');
    await tap(tester, find.text('Save'));
    expect(find.text('Enter 20–500 kg'), findsOneWidget);
    await type(tester, field('Current Weight (kg)'), '108');
    await tap(tester, find.text('Save'));
    expect(question, findsOneWidget);
    await tap(tester, find.text('Change'));
    expect(await weights(), [80]);
    await type(tester, field('Current Weight (kg)'), '80.5');
    await tap(tester, find.text('Save'));
    expect(question, findsNothing);
    expect(await weights(), [80, 80.5]);
  });

  testWidgets('a body weight in pounds on the page with all weights', (tester) async {
    await StorageService.setUnit(WeightUnit.lb);
    await startApp(tester);
    await tap(tester, find.byTooltip('Edit logged weights'));
    await tap(tester, find.byTooltip('Add weight'));
    await tap(tester, find.text('Add'));
    expect(find.text('Enter 45–1102 lb'), findsOneWidget, reason: 'it used to close without saying anything');
    await type(tester, field('Weight (lb)'), '1764');
    await tap(tester, find.text('Add'));
    expect(find.text('Enter 45–1102 lb'), findsOneWidget);
    await type(tester, field('Weight (lb)'), '210');
    await tap(tester, find.text('Add'));
    await tap(tester, find.text("It's right"));
    expect((await weights()).last, closeTo(95.25, 0.01));
  });

  testWidgets('a weight that was saved before stays as it is', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 800));
    await startApp(tester);
    await tap(tester, find.byTooltip('Edit logged weights'));
    await tap(tester, find.byTooltip('Edit selected'));
    await tap(tester, find.text('Save'));
    expect(field('Weight (kg)'), findsNothing);
    expect(await weights(), [80, 800]);
  });

  testWidgets('the body details', (tester) async {
    await startApp(tester);
    await tap(tester, find.text('Stats'));
    await tap(tester, find.text('Add details'));
    await type(tester, field('Weight (kg)'), '130');
    await tap(tester, find.text('Save'));
    await tap(tester, find.text('Change'));
    expect(await weights(), [80]);
    await tap(tester, find.text('Save'));
    await tap(tester, find.text("It's right"));
    expect(await weights(), [80, 130]);
  });

  testWidgets('while training, one tap is enough and it asks only once', (tester) async {
    await logWorkout(daysAgo(7), [anExercise('Bench', [aSet(100, 8), aSet(100, 8)])], id: 'old');
    await logWorkout(daysAgo(0), [anExercise('Bench', [])], id: 'now');
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text('Start'));
    await type(tester, field('kg'), '5000');
    expect(find.text('At most 1000'), findsOneWidget);
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    expect(await sets(0), isEmpty);
    await type(tester, field('kg'), '1000');
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    await tap(tester, find.text('Change'));
    expect(await sets(0), isEmpty);
    await type(tester, field('kg'), '200');
    await tap(tester, find.byTooltip('Log set 1 of Bench'));
    await tap(tester, find.text("It's right"));
    expect((await sets(0)).single.weightKg, 200);
    await type(tester, field('kg'), '205');
    await tap(tester, find.byTooltip('Log set 2 of Bench'));
    expect(question, findsNothing);
    expect(await sets(0), hasLength(2));
  });

  testWidgets('a set that is changed after it was logged', (tester) async {
    await logWorkout(daysAgo(7), [anExercise('Bench', [aSet(100, 8)])], id: 'old');
    await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(100, 8)])], id: 'now');
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text('Continue'));
    await tap(tester, find.text('8 reps • 100.0 kg').first);
    await type(tester, field('kg'), '1000');
    expect(find.text('1000.0 kg is 900.0 kg more than ever before. Is that right?'), findsOneWidget);
    await type(tester, field('kg'), '102.5');
    expect(find.textContaining('Is that right?'), findsNothing);
    await type(tester, field('kg'), '10000');
    expect(find.text('At most 1000'), findsOneWidget);
    expect((await sets(0)).single.weightKg, 102.5);
  });

  testWidgets('sets in the dialogs', (tester) async {
    await logWorkout(daysAgo(7), [anExercise('Bench', [aSet(100, 8)])], id: 'old');
    await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(100, 8)])], id: 'now', finished: true);
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text('1 exercise(s) • Finished'));
    await tap(tester, find.text('Edit'));
    await type(tester, field('kg'), '1000');
    await type(tester, field('Reps'), '8000');
    await tap(tester, find.text('Save Changes'));
    expect(find.text('At most 1000'), findsOneWidget);
    await type(tester, field('Reps'), '8');
    await tap(tester, find.text('Save Changes'));
    expect(find.text('1000.0 kg is 900.0 kg more than ever before.'), findsOneWidget);
    await tap(tester, find.text('Change'));
    expect((await sets(0)).single.weightKg, 100);
    await tap(tester, find.text('Save Changes'));
    await tap(tester, find.text("It's right"));
    expect((await sets(0)).single.weightKg, 1000);

    // it isn't asked again about the same numbers
    await tap(tester, find.text('Edit'));
    await tap(tester, find.text('Save Changes'));
    expect(question, findsNothing);
    expect(field('kg'), findsNothing);
  });
}
