import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/services/sharing.dart';
import 'package:jim_bro/widgets/share.dart';

import '../helpers.dart';

void main() {
  setUp(useEmptyApp);

  FakeSharing sharing() => Sharing.instance as FakeSharing;

  testWidgets('a template goes from one device to another', (tester) async {
    await savePushTemplate();
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.byTooltip('Create workout'));
    await tap(tester, find.text('None / New'));
    await tap(tester, find.text('Push').last);
    await tap(tester, find.byTooltip('Template options'));
    await tap(tester, find.text('Share'));
    final text = sharing().texts.single;
    expect(text, startsWith('Push, a workout for JimBro'));

    useEmptyApp();
    await tester.pumpWidget(const SizedBox());
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.byTooltip('Create workout'));
    await tap(tester, find.byTooltip('Template options'));
    expect(find.text('Share'), findsNothing, reason: 'nothing is chosen');
    await tap(tester, find.text('Add a shared template'));
    await type(tester, field('The message you got'), text.substring(0, text.length - 3));
    expect(find.textContaining('There is no whole template'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Add')).enabled, isFalse);

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData' ? {'text': text} : null,
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tap(tester, find.byTooltip('Paste'));
    expect(find.text('New in your library: Other'), findsNWidgets(2));
    expect(await StorageService.getWorkoutTemplates(), isEmpty, reason: 'nothing changes before the user agrees');
    await tap(tester, find.widgetWithText(ElevatedButton, 'Add'));
    expect((await StorageService.getWorkoutTemplates()).single.exerciseNames, ['Bench', 'Dips']);
    expect(find.text('Push'), findsWidgets, reason: 'it is chosen right away');
    expect(field('Exercise name'), findsNWidgets(2));
  });

  testWidgets('a finished workout is shared as text or as a picture', (tester) async {
    await savePushTemplate();
    await logWorkout(daysAgo(0), [
      anExercise('Bench', [aSet(100, 8), aSet(105, 6)]).copyWith(note: 'My shoulder hurts'),
      anExercise('Pull-Up', [aSet(0, 10), aSet(5, 8)]),
      anExercise('Dips', []),
    ], name: 'Push', finished: true);
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    Future<void> open() async {
      if (!isThere(find.byTooltip('More'))) await tap(tester, find.text('Push'));
      await tap(tester, find.byTooltip('More'));
      await tap(tester, find.text('Share'));
    }

    await open();
    await tap(tester, find.text('As text'));
    await open();
    await tap(tester, find.text('Weights and score'));
    await tap(tester, find.text('As text'));
    final [without, withWeights] = sharing().texts;
    expect(without, endsWith('Bench: 8, 6 reps\nPull-Up: 10, 8 reps'));
    expect(withWeights, contains('Bench: 8 × 100.0 kg, 6 × 105.0 kg\nPull-Up: 10 reps, 8 × +5.0 kg'));
    expect(withWeights, isNot(contains('Score')), reason: 'the body weight is part of it');
    expect(withWeights, isNot(contains('shoulder')));

    await open();
    expect(find.descendant(of: find.byType(WorkoutPicture), matching: find.textContaining('kg')), findsNothing);
    double heightOf(String text) => tester.getSize(find.ancestor(of: find.text(text), matching: find.byType(Material)).first).height;
    expect(heightOf('As text'), heightOf('Picture'), reason: 'they are next to each other');
    await tap(tester, find.text('Picture'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pumpAndSettle();
    final MapEntry(key: name, value: png) = sharing().pictures.entries.single;
    expect(name, 'jimbro-${StorageService.dayKey(daysAgo(0))}.png');
    expect(png.take(4), [0x89, 0x50, 0x4e, 0x47]);
    expect(find.byType(WorkoutPicture), findsNothing);
  });

  testWidgets('where no apps can be opened, a text is copied and the user is told', (tester) async {
    sharing().opensApps = false;
    await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(100, 8)])], name: 'Push', finished: true);
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text('Push'));
    await tap(tester, find.byTooltip('More'));
    await tap(tester, find.text('Share'));
    expect(find.text('Save picture'), findsOneWidget);
    await tap(tester, find.text('Copy text'));
    expect(find.text('Copied. Paste it into a message.'), findsOneWidget);
  });
}
