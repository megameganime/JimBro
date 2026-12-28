import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/food_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/measurement.dart';
import 'package:jim_bro/pages/unreadable_page.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

const _pages = [
  '/', '/settings', '/weight-edit', '/workouts', '/exercises', '/stats', '/measurements', //
  '/meals', '/food', '/food-choices', '/activity', '/plan', 'training', 'unsaved', 'unreadable',
];

/// What a page with every kind of card shows.
Future<void> _fillApp() async {
  for (var i = 0; i < 9; i++) {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(i * 3), 80.0 + i / 3));
    await StorageService.saveCalories(CalorieEntry(daysAgo(i), 1900 + 50 * i));
  }
  await StorageService.saveWeightGoal(75);
  await StorageService.saveCalorieGoal(2300);
  await StorageService.saveFoods([FoodEntry(day: daysAgo(0), meal: MealKind.lunch, name: 'egg', grams: 100, kcal: 155, protein: 12.6)]);
  await StorageService.saveMeasurement(Measurement(daysAgo(30), const {BodyMeasure.waist: 90}));
  await StorageService.saveMeasurement(Measurement(daysAgo(0), const {BodyMeasure.waist: 88}));
  await savePushTemplate();
  await logWorkout(daysAgo(7), [anExercise('Bench', [aSet(100, 8), aSet(105, 6)]), anExercise('Dips', [aSet(10, 12)])]);
  await logWorkout(daysAgo(0), [anExercise('Bench', [aSet(100, 8)]).copyWith(superset: true), anExercise('Dips', [])]);
}

double _contrast(Color a, Color b) {
  final one = a.computeLuminance(), other = b.computeLuminance();
  return (max(one, other) + 0.05) / (min(one, other) + 0.05);
}

/// Texts that are hard to read on what is really painted around them.
Future<List<String>> _findFaintTexts(WidgetTester tester) async {
  final view = tester.binding.renderViews.single;
  final size = view.size;
  final pixels = (await tester.runAsync(() async {
    final image = await (view.debugLayer! as OffsetLayer).toImage(Offset.zero & size);
    return (await image.toByteData())!;
  }))!;
  Color at(int x, int y) {
    final i = (y * size.width.toInt() + x) * 4;
    return Color.fromARGB(255, pixels.getUint8(i), pixels.getUint8(i + 1), pixels.getUint8(i + 2));
  }

  final faint = <String>[];
  for (final element in find.byType(RichText).evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    final style = paragraph.text.style, color = style?.color, text = paragraph.text.toPlainText();
    // letters like g can reach a pixel out of their line, depending on the system
    final area = MatrixUtils.transformRect(paragraph.getTransformTo(null), Offset.zero & paragraph.size).inflate(2);
    final isShown = area.left >= 0 && area.top >= 0 && area.right < size.width && area.bottom < size.height;
    final button = element.findAncestorWidgetOfExactType<IconButton>(), isOff = button != null && button.onPressed == null;
    // the gradients are checked on their own
    final hasGradient = element.findAncestorWidgetOfExactType<ShaderMask>() != null;
    if (color == null || !isShown || isOff || hasGradient || text.trim().isEmpty || paragraph.size.isEmpty) continue;
    final around = [
      for (var x = area.left.floor(); x <= area.right; x += 2) ...[at(x, area.top.floor()), at(x, area.bottom.floor())],
    ];
    // a line or a shape may touch the text in some places
    final contrasts = [for (final behind in around) _contrast(Color.alphaBlend(color, behind), behind)]..sort();
    final contrast = contrasts[contrasts.length ~/ 10];
    final fontSize = style?.fontSize ?? 14, isBold = (style?.fontWeight ?? FontWeight.normal).value >= 700;
    final isIcon = style?.fontFamily == 'MaterialIcons';
    final needed = isIcon || fontSize >= 24 || (isBold && fontSize >= 18.6) ? 3.0 : 4.5;
    if (contrast < needed) faint.add('"${isIcon ? 'icon' : text}" at $area has ${contrast.toStringAsFixed(2)}');
  }
  return faint;
}

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  for (final (dark, solid) in [(true, false), (false, false), (true, true), (false, true)]) {
    testWidgets('texts and buttons of every page are easy to read and to hit, ${dark ? 'dark' : 'light'}${solid ? ' and solid' : ''}', (tester) async {
      await StorageService.setDarkMode(dark);
      await StorageService.setSolidCards(solid);
      await _fillApp();
      // tall enough to show whole pages, so nothing is cut off at the bars
      tester.view.physicalSize = const Size(400, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await startApp(tester);
      final problems = <String>[];
      for (final page in _pages) {
        final navigator = Navigator.of(tester.element(find.byType(Scaffold).first));
        if (page == 'training') {
          navigator.pushNamed('/workouts');
          await tap(tester, find.text('Continue'));
        } else if (page == 'unsaved') {
          navigator.pushNamed('/workouts');
          await tap(tester, find.text('Continue'));
          await refuseToSave(true);
          await tap(tester, find.byTooltip('Log set 2 of Bench'));
          expect(find.text('Try again'), findsOneWidget);
        } else if (page == 'unreadable') {
          navigator.push(MaterialPageRoute<void>(builder: (_) => const UnreadablePage()));
        } else if (page != '/') {
          navigator.pushNamed(page);
        }
        await tester.pumpAndSettle();
        expect(find.byType(BackdropFilter), solid ? findsNothing : findsWidgets);
        for (final guideline in [androidTapTargetGuideline, labeledTapTargetGuideline]) {
          final result = await guideline.evaluate(tester);
          if (!result.passed) problems.add('$page: ${result.reason}');
        }
        problems.addAll([for (final text in await _findFaintTexts(tester)) '$page: $text']);
        await refuseToSave(false);
        navigator.popUntil((route) => route.isFirst);
        await tester.pumpAndSettle();
      }
      semantics.dispose();
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }

  testWidgets('a workout can be logged from start to end with a screen reader', (tester) async {
    await savePushTemplate();
    await logWorkout(daysAgo(7), [anExercise('Bench', [aSet(100, 8)])]);
    await logWorkout(daysAgo(0), [anExercise('Bench', [])], id: 'today');
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    await startApp(tester);
    // only what a screen reader knows of the page is used from here on
    Future<void> press(String name) async {
      final button = find.semantics.byPredicate(
        (node) => node.getSemanticsData().hasAction(SemanticsAction.tap) && (node.label.contains(name) || node.tooltip == name),
        describeMatch: (_) => 'button "$name"',
      );
      await waitUntil(tester, () => button.evaluate().length == 1);
      tester.semantics.tap(button);
      await tester.pump();
    }

    await press('Workouts');
    await press('Start');
    await press('More reps');
    await press('Log set 1 of Bench');
    await press('Finish workout');
    await tester.pumpAndSettle();
    semantics.dispose();

    final workout = (await StorageService.getWorkoutInstancesForDate(daysAgo(0))).single;
    expect(workout.finished, isTrue);
    expect(workout.exercises.single.sets.single.reps, 9);
    expect(workout.exercises.single.sets.single.weightKg, 100);
  });

  testWidgets('cards are solid when the device asks for a high contrast, unless the user wants glass', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(highContrast: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await startApp(tester);
    expect(find.byType(BackdropFilter), findsNothing);

    await tap(tester, find.byTooltip('Settings'));
    final setting = find.widgetWithText(SwitchListTile, 'Solid cards');
    expect(tester.widget<SwitchListTile>(setting).value, isTrue);
    await tap(tester, setting);
    expect(find.byType(BackdropFilter), findsWidgets);
    expect(await StorageService.getSolidCards(), isFalse);
  });

  testWidgets('bars are full at once when the device asks for no animations', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(MaterialApp(theme: appTheme(dark: true, solid: false), home: const GradientBar(value: 1, semanticLabel: '')));
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('screen readers read a chart as one sentence', (tester) async {
    await StorageService.upsertDatedWeight(WeightEntry(DateTime(2026, 3, 2), 82.4));
    await StorageService.upsertDatedWeight(WeightEntry(DateTime(2026, 3, 9), 80.5));
    await StorageService.saveWeightGoal(75);
    final semantics = tester.ensureSemantics();
    await startApp(tester);
    await tester.scrollUntilVisible(find.byType(LineChart).last, 200, scrollable: find.byType(Scrollable).first);
    expect(
      find.bySemanticsLabel('Weight, last 2 entries: from 82.4 kg on 3/2/2026 to 80.5 kg on 3/9/2026, goal 75.0 kg'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('numbers and headings with a gradient stand out from the cards', (tester) async {
    for (final dark in [true, false]) {
      late BuildContext context;
      await tester.pumpWidget(MaterialApp(
        key: ValueKey(dark),
        theme: appTheme(dark: dark, solid: false),
        home: Builder(builder: (inner) {
          context = inner;
          return const SizedBox();
        }),
      ));
      for (final gradient in [AppGradients.accentText(context), AppGradients.brandText(context)]) {
        for (final color in gradient.colors) {
          expect(_contrast(color, context.palette.surface), greaterThan(3), reason: '$color, dark: $dark');
        }
      }
    }
  });
}
