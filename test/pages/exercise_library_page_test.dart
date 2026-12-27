import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  Future<void> open(WidgetTester tester) async {
    await startApp(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text('Exercise library'));
  }

  testWidgets('exercises can be searched and explained', (tester) async {
    await open(tester);
    await type(tester, find.byType(TextField), 'pec deck');
    await tap(tester, find.text('Pec Deck'));
    expect(find.text('Watch video'), findsOneWidget);
    expect(find.text('CAN BE SWAPPED WITH'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Clear search'));
    expect(find.text('Chest'), findsWidgets);
  });

  testWidgets('an own exercise can be created, changed and deleted', (tester) async {
    await open(tester);
    await type(tester, find.byType(TextField), 'Farmer walk');
    await tap(tester, find.text('Create exercise'));
    await tap(tester, find.widgetWithText(ActionChip, 'Back'));
    await tap(tester, find.text('Save'));
    expect(find.text('Your exercise'), findsOneWidget);

    await tap(tester, find.text('Farmer walk').last);
    await tap(tester, find.text('Edit'));
    await type(tester, field('Muscle'), 'chest');
    await tap(tester, find.text('Save'));
    expect((await StorageService.getCustomExercises()).single.muscle, 'Chest', reason: 'joins the existing group');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tap(tester, find.text('Farmer walk').last);
    await tap(tester, find.text('Delete'));
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(await StorageService.getCustomExercises(), isEmpty);
    expect(find.text('No exercises found'), findsOneWidget);
  });

  testWidgets('favorites and what the user has are kept and can be combined', (tester) async {
    await open(tester);
    await type(tester, find.byType(TextField), 'bench press');
    await tap(tester, find.byTooltip('Add DB Bench Press to favorites'));
    await tap(tester, find.byTooltip('Add Barbell Bench Press to favorites'));
    await tap(tester, find.byTooltip('Clear search'));
    await tap(tester, find.text('Favorites'));
    expect(find.byTooltip('Remove DB Bench Press from favorites'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsNWidgets(2));

    await tap(tester, find.text('What I have'));
    await tap(tester, find.widgetWithText(FilterChip, 'Dumbbells'));
    await tap(tester, find.text('Save'));
    expect(find.text('Barbell Bench Press'), findsNothing);
    expect(find.text('DB Bench Press'), findsOneWidget);

    await tester.pumpWidget(const SizedBox()); // the app was closed
    await open(tester);
    await tap(tester, find.text('What I have')); // doesn't ask again
    await tap(tester, find.text('Favorites'));
    expect(find.byIcon(Icons.star), findsOneWidget);
    await tap(tester, find.byTooltip('Remove DB Bench Press from favorites'));
    expect(find.text('No exercises found'), findsOneWidget);
  });

  testWidgets('mistakes in the form are explained', (tester) async {
    await open(tester);
    await tap(tester, find.byTooltip('New exercise'));
    await tap(tester, find.text('Save'));
    expect(find.text('Enter a name'), findsOneWidget);
    expect(find.text('Choose or type a muscle'), findsOneWidget);
    await type(tester, field('Name'), 'pec deck');
    await type(tester, field('Video link (optional)'), 'not a link');
    await tap(tester, find.text('Save'));
    expect(find.text('Already in the library'), findsOneWidget);
    expect(find.text('Enter a web address'), findsOneWidget);
    await type(tester, field('Name'), 'Plate pinch');
    await type(tester, field('Muscle'), 'Forearms');
    await type(tester, field('Video link (optional)'), 'example.com/video');
    await tap(tester, find.text('Save'));
    final saved = (await StorageService.getCustomExercises()).single;
    expect([saved.muscle, saved.videoUrl], ['Forearms', 'https://example.com/video']);
  });

  testWidgets('the form suggests muscles and names from earlier workouts', (tester) async {
    await logWorkout(daysAgo(1), [anExercise('Farmer walk', []), anExercise('Pec Deck', [])]);
    await open(tester);
    await tap(tester, find.byTooltip('New exercise'));
    await tap(tester, field('Name'));
    expect(find.text('Farmer walk'), findsOneWidget);
    await type(tester, field('Name'), 'p');
    expect(find.text('Farmer walk'), findsNothing);
    await type(tester, field('Muscle'), 'ha');
    await tap(tester, find.descendant(of: find.byType(ListView), matching: find.text('Hamstrings')));
    expect(field('Hamstrings'), findsOneWidget);
  });
}
