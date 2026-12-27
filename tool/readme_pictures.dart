// Creates the pictures in the README, with made-up data.
// Run it after changing how those pages look:
//
//   flutter test tool/readme_pictures.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../test/helpers.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('pictures for the README', (tester) async {
    useEmptyApp();
    await _fillApp();
    await startApp(tester);
    tester.view.devicePixelRatio = 1.2;
    tester.view.physicalSize = const Size(468, 936);

    Future<void> picture(String name) async {
      await tester.pumpAndSettle();
      final layer = tester.binding.renderViews.single.debugLayer! as OffsetLayer;
      await tester.runAsync(() async {
        final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('docs/screenshots/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
      });
    }

    Future<void> back() async {
      await tester.pageBack();
      await tester.pumpAndSettle();
    }

    await picture('home');

    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text('3 exercise(s)'));
    await picture('workout');
    await tap(tester, find.text('Exercise library'));
    await picture('library');
    await back();
    await back();

    await tap(tester, find.text('Stats'));
    await tester.scrollUntilVisible(find.text('Calories burned'), 150, scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(find.text('Calories burned')), alignment: 0.13);
    await picture('stats');
  });
}

Future<void> _fillApp() async {
  for (final (days, kg) in [(26, 82.1), (22, 81.6), (18, 81.3), (13, 80.6), (9, 80.4), (4, 79.8), (0, 79.4)]) {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(days), kg));
  }
  for (final (days, kcal) in [(6, 2460), (5, 2350), (4, 2290), (3, 2580), (2, 2310), (1, 2420), (0, 1650)]) {
    await StorageService.saveCalories(CalorieEntry(daysAgo(days), kcal));
  }
  await StorageService.saveWeightGoal(76);
  await StorageService.saveCalorieGoal(2200);
  await StorageService.saveBurnGoal((kcal: 1500, weekly: true));
  await StorageService.saveProfile(BodyProfile(
    birthDate: daysAgo(29 * 366),
    gender: Gender.male,
    heightCm: 181,
    dailyLife: DailyLife.sitting,
    training: TrainingLevel.intermediate,
  ));
  await StorageService.saveTraining(TrainingEntry(activity: weightLifting, effort: weightLifting.usual!, timesPerWeek: 3, minutes: 60));
  await StorageService.saveTraining(TrainingEntry(activity: running, effort: running.usual!, timesPerWeek: 2, minutes: 30));
  for (final (days, activity, minutes) in [(5, running, 25), (4, rowing, 20), (3, cycling, 40), (1, swimming, 45)]) {
    await StorageService.saveActivity(ActivityEntry(day: daysAgo(days), activity: activity, effort: activity.usual, minutes: minutes));
  }

  await StorageService.saveWorkoutTemplate(WorkoutTemplate(
    id: 'push',
    name: 'Push day',
    exerciseNames: ['Barbell bench press', 'Dumbbell shoulder press', 'Dips'],
    exerciseIds: ['bench', 'shoulder', 'dips'],
  ));
  List<Exercise> pushDay(double more) => [
        anExercise('Barbell bench press', [aSet(60, 10), aSet(80 + more, 8), aSet(80 + more, 8), aSet(80 + more, 7)], id: 'bench'),
        anExercise('Dumbbell shoulder press', [aSet(22, 10), aSet(22, 9), aSet(22 + more, 8)], id: 'shoulder'),
        anExercise('Dips', [aSet(0, 12), aSet(5, 10), aSet(5 + more, 9)], id: 'dips'),
      ];
  for (final (days, more) in [(6, -5.0), (4, -2.5), (2, 0.0)]) {
    await logWorkout(daysAgo(days), pushDay(more));
  }
  final today = pushDay(2.5);
  await logWorkout(daysAgo(0), name: 'Push day', [today[0], today[1], anExercise('Dips', [aSet(0, 12)], id: 'dips')]);
}
