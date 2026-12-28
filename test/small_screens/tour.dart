import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/data/foods.dart';
import 'package:jim_bro/local_storage/database.dart';
import 'package:jim_bro/local_storage/photo_database.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/food.dart';
import 'package:jim_bro/models/food_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/measurement.dart';
import 'package:jim_bro/models/shared_template.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/main.dart';
import 'package:jim_bro/pages/plan_page.dart';
import 'package:jim_bro/services/auto_backup.dart';
import 'package:jim_bro/services/backup_folder.dart';
import 'package:jim_bro/services/files.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/notifications.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/services/updates.dart';
import 'package:jim_bro/widgets/share.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

const _sizes = {
  'folded phone': Size(280, 653),
  'small phone': Size(320, 568),
  'phone': Size(360, 640),
  'landscape': Size(568, 320),
  'unfolded phone': Size(717, 512),
};

/// Goes through every page and dialog on every size. Anything that is cut off or overflows is
/// reported together with the step it happened in. Half of the sizes are tested at a time, because
/// tests in different files run at the same time.
void testSizes({required double textScale, required bool firstHalf}) {
  setUpAll(loadFonts);

  for (final MapEntry(key: name, value: size) in firstHalf ? _sizes.entries.take(3) : _sizes.entries.skip(3)) {
    final id = '${name.replaceAll(' ', '-')}${textScale == 1 ? '' : '-large-text'}';
    testWidgets('everything fits on a $name, text x$textScale', (tester) async {
      // every theme and unit gets its share of the sizes
      await _fillApp(darkMode: name != 'small phone' && name != 'unfolded phone', unit: name == 'phone' ? WeightUnit.kg : WeightUnit.lb);
      await _Tour(tester, id, size, textScale).run();

      // the same screen for someone who is new
      await tester.pumpWidget(const SizedBox());
      useEmptyApp();
      healthApps.state = HealthAccess.denied;
      await _Tour(tester, id, size, textScale).runAsNew();

      // and with a broken file
      await tester.pumpWidget(const SizedBox());
      useDatabase(aDatabaseFile()..writeAsStringSync('not a database, ' * 500));
      await _Tour(tester, id, size, textScale).runWithoutData();
    });
  }
}

Future<void> _fillApp({required bool darkMode, required WeightUnit unit}) async {
  useEmptyApp().scheduling = Scheduling.none; // shows the longest text in the settings
  await StorageService.setDarkMode(darkMode);
  for (var days = 0; days < 24; days += 3) {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(days), 118.4 + days / 5));
    await StorageService.saveCalories(CalorieEntry(daysAgo(days), 1800 + days * 40));
  }
  for (var days = 30; days < 900; days += 5) {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(days), 124.4 - days / 100 + days % 4));
  }
  await StorageService.saveWeightGoal(65);
  await StorageService.saveFoods([
    FoodEntry(day: daysAgo(1), meal: MealKind.breakfast, name: 'whole-wheat bread', grams: 96, kcal: 242, protein: 12),
    FoodEntry(day: daysAgo(1), meal: MealKind.breakfast, name: 'My own very long name of a home-made spread', grams: 30, kcal: 142),
    FoodEntry(day: daysAgo(1), meal: MealKind.dinner, kcal: 850),
  ]);
  await StorageService.saveCalorieGoal(2350);
  await StorageService.saveReminders(const ReminderSettings(weighIn: 22 * 60 + 30, meals: true, burn: 22 * 60));
  await StorageService.saveProfile(BodyProfile(
    birthDate: DateTime(1990, 12, 24),
    gender: Gender.male,
    heightCm: 180,
    neckCm: 40,
    chestCm: 110,
    waistCm: 95,
    hipsCm: 102,
    armCm: 38,
    thighCm: 60,
    dailyLife: DailyLife.someWalking,
    training: TrainingLevel.beginner,
  ));
  await savePushTemplate();
  await StorageService.savePinnedNote('Bench', 'Seat on 4, pins on 12, and feet flat on the floor the whole time');
  await StorageService.saveWorkoutTemplate(WorkoutTemplate(
    id: 'long',
    name: 'Upper body strength and conditioning',
    exerciseNames: ['Single arm dumbbell overhead press'],
  ));
  await logWorkout(daysAgo(7), [
    anExercise('Bench', [aSet(100, 8), aSet(105, 6, 30)]).copyWith(note: 'Left shoulder hurt a little, so I stopped early'),
    anExercise('Dips', [aSet(10, 12)]),
  ].map((exercise) => exercise.copyWith(superset: true)).toList());
  await logWorkout(daysAgo(0), name: 'Upper body with a bit of everything and stretching', [
    anExercise('Bench', [aSet(102.5, 8), aSet(107.5, 7, 35).copyWith(kind: SetKind.drop, repsLeft: () => 5)])
        .copyWith(note: 'Slower on the way down', superset: true),
    anExercise('Dips', []),
  ]);
  for (final (days, activity) in [(0, rowing), (2, findActivity('cross_country_skiing')), (9, running), (20, cycling)]) {
    await StorageService.saveActivity(ActivityEntry(day: daysAgo(days), activity: activity, effort: activity.usual, minutes: 95));
  }
  await StorageService.saveHealthData(
    steps: {for (var days = 0; days < 20; days += 2) dayBefore(days): 12345 + 1000 * days},
    sessions: [
      aSession(weightLifting, minutes: 75, kcal: 412),
      aSession(walking, days: 1, minutes: 95, kcal: 380),
      aSession(otherActivity, days: 2, otherName: 'High intensity paragliding', minutes: 95),
    ],
  );
  await StorageService.saveTraining(TrainingEntry(activity: weightLifting, effort: weightLifting.usual!, timesPerWeek: 3, minutes: 75));
  await StorageService.saveTraining(
      TrainingEntry(activity: findActivity('body_weight'), effort: findActivity('body_weight').efforts.last, timesPerWeek: 2, minutes: 45));
  await StorageService.setUnit(unit);
}

class _Tour {
  final WidgetTester tester;
  final String id;
  final Size size;
  final double textScale;
  final _problems = <String>{};
  var _step = 'start';

  _Tour(this.tester, this.id, this.size, this.textScale);

  Future<void> run() => _watch(() async {
        await startApp(tester, size: size, textScale: textScale);
        await _home();
        await _suggestions();
        await _workouts();
        await _library();
        await _stats();
        await _settings();
      });

  /// Without data that can be opened.
  Future<void> runWithoutData() => _watch(() async {
        await startApp(tester, size: size, textScale: textScale, app: await MyApp.open());
        await step('unreadable');
        await step('unreadable-again', () => press(find.text('Try again')));
        await tester.pumpWidget(const SizedBox());
        AppDatabase.instance.isFromNewerApp = true;
        await startApp(tester, size: size, textScale: textScale, app: await MyApp.open());
        await step('too-old');
        await step('too-old-answer', () => press(find.text('Update')));
      }, hasData: false);

  Future<void> runAsNew() => _watch(() async {
        await startApp(tester, size: size, textScale: textScale, isNew: true);
        await step('setup');
        await press(find.text('Next'));
        await step('setup-body');
        await tester.enterText(field('Weight goal (${WeightUnit.usedIn('US').label})'), '1');
        await step('setup-body-mistake', () => press(find.text('Next')));
        await keyboard();
        await tester.enterText(field('Weight goal (${WeightUnit.usedIn('US').label})'), '');
        await press(find.text('Next'));
        await step('setup-training');
        await step('setup-reminders', () => press(find.text('Next')));
        await step('setup-ready', () => press(find.text('Next')));
        await step('home-empty', () => press(find.text('Look around')));
        await step('home-empty-middle', () => scroll(600));
        await step('home-empty-end', () => scroll(3000));
      });

  Future<void> _watch(Future<void> Function() walk, {bool hasData = true}) async {
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {
      final place = RegExp(r'lib/[\w/]+\.dart:\d+').firstMatch('$details')?.group(0) ?? '';
      _problems.add('$_step: ${details.exceptionAsString().split('\n').first} $place');
    };
    try {
      await walk();
    } finally {
      FlutterError.onError = onError;
      if (hasData) await Reminders.instance.save(const ReminderSettings()); // stops their timer
    }
    expect(_problems, isEmpty);
  }

  Future<void> step(String name, [Future<void> Function()? action]) async {
    _step = name;
    await action?.call();
    await tester.pumpAndSettle();
    _checkHighlights();
    await screenshot(tester, '$id/$name');
  }

  /// What lights up when it's pointed at has to look alike everywhere: rounded, and only once.
  void _checkHighlights() {
    bool isOn(InkResponse ink) => ink.onTap != null || ink.onTapDown != null;
    for (final element in find.byType(InkResponse, skipOffstage: false).evaluate().followedBy(find.byType(InkWell).evaluate())) {
      final ink = element.widget as InkResponse;
      if (!isOn(ink)) continue;
      final size = element.size!;
      var isRounded = !ink.containedInkWell || ink.borderRadius != null || ink.customBorder != null;
      element.visitAncestorElements((ancestor) {
        final widget = ancestor.widget;
        // the corners of menus and pills are cut off
        if (widget is Material && widget.clipBehavior != Clip.none || widget is PopupMenuItem || widget is ClipRRect) {
          isRounded = true;
        }
        if (widget is InkResponse && isOn(widget)) {
          final around = ancestor.size!;
          if (around.width - size.width < 32 && around.height - size.height < 32) {
            _problems.add('$_step: two highlights for ${_textIn(element)}');
          }
        }
        return widget is! Scaffold && widget is! Dialog;
      });
      if (!isRounded) _problems.add('$_step: square highlight for ${_textIn(element)}');
    }
  }

  static String _textIn(Element element) => [
        for (final text in find.descendant(of: find.byElementPredicate((e) => e == element), matching: find.byType(Text)).evaluate())
          (text.widget as Text).data,
      ].join(' ');

  /// Opens the keyboard, looks at the screen and closes it again.
  Future<void> keyboard() async {
    _step = '$_step-keyboard';
    tester.view.viewInsets = FakeViewPadding(bottom: size.width > size.height ? 160 : 260);
    await tester.pumpAndSettle();
    await screenshot(tester, '$id/$_step');
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
  }

  Future<void> press(Finder finder) => tap(tester, finder);
  Future<void> cancel() => press(find.text('Cancel').last);

  /// Taps the edge of the dialog, next to the list of suggestions.
  Future<void> closeSuggestions() async {
    final panel = find.descendant(of: find.byType(Dialog), matching: find.byType(Material)).first;
    await tester.tapAt(tester.getRect(panel).centerLeft + const Offset(5, 0));
    await tester.pumpAndSettle();
  }

  Future<void> scroll(double distance) async {
    await tester.drag(find.byType(Scrollable).first, Offset(0, -distance));
    await tester.pumpAndSettle();
  }

  /// Scrolls down the page until [finder] is near the top. What is further down doesn't exist before.
  Future<void> scrollTo(Finder finder) async {
    await tester.scrollUntilVisible(finder, 150, scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.15);
    await tester.pumpAndSettle();
  }

  Future<void> back() async {
    await tester.pageBack();
    await tester.pumpAndSettle();
  }

  Future<void> _home() async {
    await step('home');
    await step('log-food', () => press(find.byTooltip('Log food')));
    await step('log-calories-suggestions', () => press(field('Calories (kcal)')));
    await keyboard();
    await closeSuggestions();
    await step('calorie-day', () => press(find.byTooltip('Pick date')));
    await cancel();
    await cancel();
    await press(find.byTooltip('Log food'));
    await step('log-food-suggestions', () async {
      await press(field('Food (optional)'));
      await tester.enterText(field('Food (optional)'), 'whole');
      await tester.pumpAndSettle();
    });
    await keyboard();
    await step('log-food-picked', () => press(find.text('whole-wheat bread')));
    await press(find.text('Save'));
    await press(find.byTooltip('Log food'));
    await step('barcode', () => press(find.byTooltip('Scan a barcode')));
    await keyboard();
    await step('barcode-mistake', () async {
      await tester.enterText(field('Number below the barcode'), '12');
      await press(find.text('Search'));
    });
    await tester.enterText(field('Number below the barcode'), '96385074');
    await step('barcode-ask', () => press(find.text('Search')));
    await step('barcode-unknown', () => press(find.text('Look up')));
    await cancel();
    answerAboutFood(status: 429);
    await press(find.byTooltip('Scan a barcode'));
    await tester.enterText(field('Number below the barcode'), jarBarcode);
    await step('barcode-problem', () => press(find.text('Search')));
    answerAboutFood();
    await step('barcode-found', () => press(find.text('Try again')));
    await cancel();
    await step('protein-goal', () => press(find.textContaining(' of 155 g')));
    await cancel();
    await step('food', () => press(find.byTooltip('Everything eaten')));
    await step('food-yesterday', () => press(find.byTooltip('Day before')));
    await scrollTo(find.byTooltip('Log breakfast again today'));
    await step('food-again', () => press(find.byTooltip('Log breakfast again today')));
    await press(find.text('Undo'));
    await back();
    await step('calorie-goal', () => press(find.text('2350 kcal')));
    await keyboard();
    await cancel();
    await step('weekly-calories', () => press(find.text('Weeks')));
    await step('home-burned', () => scrollTo(find.text('Calories burned')));
    await step('burn-goal', () => press(find.byTooltip('Goal for burning')));
    await press(find.text('Week'));
    await tester.enterText(field('Per week (kcal)'), '12500');
    await keyboard();
    await press(find.text('Save'));
    await step('burn-goal-weekly', () => scrollTo(find.text('Calories burned')));
    await step('burn-goal-change', () => press(find.text('12500 kcal a week')));
    await cancel();
    await step('log-weight', () => press(find.byTooltip('Log weight or change goal')));
    await keyboard();
    await cancel();
    await step('home-eaten', () => scrollTo(find.text('Calories eaten')));
    await step('home-weight', () => scrollTo(find.byTooltip('Log weight or change goal')));
    await step('home-weight-range', () async {
      await scrollTo(find.text('All'));
      await press(find.text('All'));
    });
    await step('home-reminder', () => press(find.byTooltip('Weigh-in reminder')));
    await press(find.text('Done'));
    await step('home-meals', () => press(find.byTooltip('Meal reminders')));
    await press(find.text('Done'));
    healthApps.state = HealthAccess.denied;
    await StorageService.setHealthApps(true);
    await press(find.text('Stats')); // the home page reads it when coming back
    await back();
    await step('home-other-apps', () => press(find.byTooltip('Steps and activities from other apps')));
    await press(find.text('Done'));
    await step('home-burned-phone', () => scrollTo(find.text('Calories burned')));
    healthApps.state = HealthAccess.unsupported;
    await StorageService.setHealthApps(false);
    await step('home-end', () => scroll(5000));
    await step('home-order', () => press(find.text('Change order')));
    await cancel();
    await _plan();

    // the bread counts as one of the meals, depending on the time of the test
    await StorageService.deleteFoods([for (final food in await StorageService.getFoods()) if (food.id != null && DateUtils.isSameDay(food.day, daysAgo(0))) food.id!]);
    // in the last hour of the day, only the last one is left
    await StorageService.saveMealTimes([for (final (i, kind) in MealKind.values.indexed) MealTime(kind, 23 * 60 + 56 + i)]);
    await step('meals', () async {
      await tester.pumpAndSettle();
      await press(find.text('What to eat'));
    });
    await step('meals-end', () => scroll(3000));
    await press(find.byIcon(Icons.not_interested).last);
    await StorageService.saveOwnDish((
      id: null,
      meals: {...MealKind.values},
      dish: const Dish('Scrambled eggs like my grandmother makes them', [Portion(Foods.scrambledEggs, 200), Portion(Foods.bread, 64)]),
    ));
    await step('food-choices', () => press(find.byTooltip('Food choices')));
    await press(find.widgetWithText(FilterChip, 'Vegan'));
    await step('food-choices-end', () => scroll(3000));
    await step('edit-dish', () => press(find.text('Scrambled eggs like my grandmother makes them')));
    await step('edit-dish-mistakes', () async {
      await tester.enterText(field('Name'), 'popcorn');
      await tester.enterText(field('Amount in oz').evaluate().isEmpty ? field('Amount in g') : field('Amount in oz'), 'x');
      await press(find.text('Save'));
    });
    await keyboard();
    await cancel();
    await back();
    await step('meals-vegan');
    await back();
    await StorageService.saveLeftOut({});
    await StorageService.saveMealTimes(const []);
    await StorageService.saveCalories(CalorieEntry(daysAgo(0), 5000));
    await StorageService.saveCalories(CalorieEntry(daysAgo(1), 4000));
    await step('activity', () async {
      // the page reads the new calories when it opens
      Navigator.of(tester.element(find.byType(Scaffold).first)).pushNamed('/activity');
      await tester.pumpAndSettle();
    });
    await step('steps', () => scrollTo(find.text('Steps')));
    await step('step-goal', () => press(find.byTooltip('Goal for steps')));
    await keyboard();
    await tester.enterText(field('Goal per day'), '10000');
    await step('steps-goal-set', () => press(find.text('Save')));
    await step('steps-end', () => scroll(260));
    await scroll(-6000);
    await step('cardio-score', () => press(find.textContaining('Cardio score').first));
    await press(find.text('Close'));
    await step('activity-middle', () => scroll(500));
    await step('activity-end', () => scroll(5000));
    await scroll(-6000);
    await step('log-activity', () => press(find.text('Log activity')));
    await step('log-activity-mistakes', () => press(find.text('Save')));
    await step('log-activity-suggestions', () => tester.enterText(field('Minutes'), '4'));
    await keyboard();
    await closeSuggestions();
    await step('activities', () => press(find.byType(DropdownButtonFormField<Activity>)));
    await step('activity-picked', () => tester.tap(find.text('Rowing machine').last));
    await cancel();
    await step('edit-workout-time', () => press(find.text('Weight lifting').first));
    await type(tester, field('Minutes'), '70');
    await press(find.text('Save'));
    await step('workout-time-changed', () => press(find.text('Weight lifting').first));
    await cancel();
    await scrollTo(find.text('High intensity paragliding'));
    await step('edit-imported', () => press(find.text('High intensity paragliding')));
    await step('edit-imported-suggestions', () => tester.enterText(field('Name (optional)'), 'high'));
    await keyboard();
    await closeSuggestions();
    await step('imported-deleted', () => press(find.text('Delete')));
    await tester.pump(const Duration(seconds: 10)); // until the message is gone
    await back();
    await step('home-over', () => scroll(-3000));
  }

  Future<void> _plan() async {
    final today = weekdays[DateTime.now().weekday - 1];
    Finder dropdown(String label) => find.widgetWithText(DropdownButtonFormField<String?>, label);

    await step('plan', () => press(find.text('Plan your training')));
    await step('plan-templates', () => press(dropdown(today)));
    await press(find.text('Upper body strength and conditioning').last);
    await step('plan-turns', () async {
      await press(find.text('In turns'));
      for (final name in ['Push', 'Upper body strength and conditioning']) {
        await press(find.text('Add workout'));
        await press(find.text(name).last);
      }
    });
    await press(find.text('By day'));
    await back();
    await step('home-plan', () => scrollTo(find.byTooltip('Change the plan')));
    await step('home-training-reminder', () => press(find.byTooltip('Training reminder')));
    await press(find.text('Done'));
    await StorageService.saveTrainingPlan(TrainingPlan(
        week: List.filled(7, null)..[DateTime.now().weekday % 7] = (await StorageService.getAllTemplates())[1]));
    await press(find.byTooltip('Change the plan'));
    await back();
    await step('home-rest-day', () => scrollTo(find.byTooltip('Change the plan')));
  }

  Future<void> _suggestions() async {
    Exercise curl(List<SetEntry> sets) =>
        Exercise(id: 'curl', name: 'Single arm dumbbell preacher curl', sets: sets, target: '3–4 sets of 8–10 reps, including 1–2 warm-up sets');
    await logWorkout(daysAgo(3), id: 'curls', template: 'curls', [curl([aSet(100, 10, 30)])]);
    await logWorkout(daysAgo(0), id: 'today', template: 'curls', name: 'Arms', [curl([])]);
    await StorageService.saveTrainingPlan(TrainingPlan(week: List.filled(7, WorkoutTemplate(
        id: 'curls', name: 'Arms', exerciseNames: [curl([]).name], exerciseTargets: [curl([]).target]))));
    await StorageService.saveWorkoutTemplate(WorkoutTemplate(
        id: 'curls', name: 'Arms', exerciseNames: [curl([]).name], exerciseTargets: [curl([]).target]));
    await press(find.byTooltip('Settings'));
    await back();
    await step('home-suggestions', () => scrollTo(find.text('What to lift next')));
    await scrollTo(find.text('Continue'));
    await step('training-suggestion', () => press(find.text('Continue')));
    await press(find.byTooltip('About ${curl([]).name}'));
    await scrollTo(find.textContaining('Weight step'));
    await step('weight-step', () => press(find.textContaining('Weight step')));
    await keyboard();
    await cancel();
    await back();
    await back();
    await StorageService.deleteWorkoutInstance('today');
    await StorageService.deleteWorkoutInstance('curls');
    final easy = builtInTemplates.last;
    await logWorkout(daysAgo(0), id: 'easy', template: easy.id, name: easy.name, [
      for (final (i, name) in easy.exerciseNames.indexed) Exercise(id: easy.exerciseIds[i], name: name, sets: [], target: easy.exerciseTargets[i]),
    ]);
    await StorageService.saveTrainingPlan(TrainingPlan(week: List.filled(7, easy)));
    await press(find.byTooltip('Settings'));
    await back();
    await scrollTo(find.text('Continue'));
    await step('training-easy-week', () => press(find.text('Continue')));
    await back();
    await StorageService.deleteWorkoutInstance('easy');
    await StorageService.saveTrainingPlan(const TrainingPlan());
    await StorageService.deleteWorkoutTemplate('curls');
  }

  Future<void> _workouts() async {
    final menu = find.byType(DropdownButtonFormField<String?>);
    await step('workouts', () => press(find.text('Workouts')));
    await step('workout-card', () => press(find.text('2 exercise(s)')));
    await step('exercise-progress', () => press(find.byTooltip('About Bench')));
    await step('exercise-volume', () => press(find.text('Volume').first));
    await step('exercise-history', () => scroll(3000));
    await back();
    await step('workout-card-end', () => scroll(260));
    await step('score', () => press(find.textContaining('Score').last));
    await press(find.text('Close'));
    await step('edit-exercise', () => press(find.byIcon(Icons.edit).first));
    await step('edit-exercise-suggestions', () => press(find.byType(TextField).at(1)));
    await keyboard();
    await closeSuggestions();
    await cancel();
    await step('workout-menu', () => press(find.byTooltip('More')));
    await step('workout-as-template', () => tester.tap(find.text('Save as template').last));
    await keyboard();
    await cancel();
    (Reminders.instance.notifications as FakeNotifications).onTime = false;
    await step('training', () => press(find.text('Continue')));
    await step('notes', () => press(find.byTooltip('Notes on Bench')));
    await step('notes-suggestions', () => tester.enterText(field('Note for this workout'), 'shoulder'));
    await keyboard();
    await closeSuggestions();
    await cancel();
    await press(find.byTooltip('Workout note'));
    await tester.enterText(field('Note'), 'Slept badly and had no breakfast, so everything felt heavier than last week');
    await step('workout-note', () => press(find.text('Save')));
    await step('training-new-set', () => press(find.text('Add Set').last));
    await step('plates', () => press(find.byTooltip('Plates')));
    await step('bar-and-plates', () => press(find.text('Bar and plates')));
    await keyboard();
    await step('plates-closest', () async {
      await tester.enterText(find.byType(TextField).last, '9.3');
      await press(find.text('Save'));
    });
    await press(find.text('Close'));
    await step('set-type', () => press(find.byTooltip('Type of set 2 of Bench')));
    await step('reps-left', () => press(find.ancestor(of: find.textContaining('Reps left'), matching: find.byWidgetPredicate((widget) => widget is PopupMenuEntry))));
    await cancel();
    await step('training-time', () async {
      await press(find.text('Add Exercise'));
      await tester.enterText(find.byType(TextField), 'long-lever');
      await tester.pumpAndSettle();
      await scrollTo(find.text('Long-Lever Plank'));
      await press(find.text('Long-Lever Plank'));
      await press(find.byTooltip('Log set 1 of Long-Lever Plank'));
    });
    await step('training-rest', () => press(find.byTooltip('Log set 1 of Dips')));
    await keyboard();
    await step('training-end', () => scrollTo(find.text('Finish workout').last));
    await refuseToSave(true);
    await step('training-unsaved', () => press(find.text('Finish workout').last));
    await step('training-leave', back);
    await press(find.text('Stay'));
    await refuseToSave(false);
    await press(find.text('Try again'));
    await back();
    await step('edit-workout', () => press(find.text('Edit').first));
    await keyboard();
    await cancel();
    await scroll(-2000);

    await step('calendar', () => press(find.byTooltip('Pick date')));
    await step('calendar-year', () => press(find.byIcon(Icons.arrow_drop_down)));
    await cancel();

    await step('create', () async {
      await press(find.byTooltip('Create workout'));
      await press(menu);
      await tester.tap(find.text('Upper body strength and conditioning').last);
    });
    await keyboard();
    await step('template-options', () => press(find.byTooltip('Template options')));
    await press(find.text('Add a shared template'));
    await step('add-shared-mistake', () => tester.enterText(field('The message you got'), 'JIMBRO1:abc'));
    await keyboard();
    await step('add-shared', () async {
      const names = ['Bench', 'Single-Arm Landmine Rotational Press With Pause'];
      final shared = SharedTemplate('Upper body with a bit of everything', [
        for (final name in names) SharedExercise(name, target: '3–4 sets of 8–10 reps'),
      ]);
      await tester.enterText(field('The message you got'), shared.write());
    });
    await step('add-shared-end', () => press(find.textContaining('New in your library').last));
    await keyboard();
    await cancel();
    await step('create-changed', () => tester.enterText(find.byType(TextField).first, 'Changed'));
    await keyboard();
    await step('save-template', () => press(find.text('Save Template')));
    await cancel();
    await cancel();

    await step('easy-templates', () async {
      await press(find.byTooltip('Create workout'));
      await press(menu);
      final last = find.text('Built-in: ${builtInTemplates.last.name}');
      await tester.scrollUntilVisible(last, 60, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      await tester.tap(last.last);
    });
    await step('built-in-template', () async {
      await press(menu);
      final template = find.text('Built-in: Lower (Strength) 2');
      await tester.scrollUntilVisible(template, -60, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      await tester.tap(template.last);
    });
    await step('name-suggestions', () async {
      final name = find.byType(TextField).at(1);
      await Scrollable.ensureVisible(tester.element(name), alignment: 0.3);
      await tester.enterText(name, 'press');
    });
    await keyboard();
    await closeSuggestions();
    await step('template-muscles', () => press(find.text('Sets per muscle')));
    await press(find.text('Close'));
    await step('change-order', () => press(find.text('Change order')));
    await cancel();
    await step('target', () => press(find.textContaining('Target: ').last));
    await step('target-mistakes', () async {
      await tester.enterText(field('Sets'), '');
      await tester.enterText(field('Warm-up sets'), '9');
      await press(find.text('Save'));
    });
    await keyboard();
    await cancel();
    await step('swap', () => press(find.text('Swap').last));
    await cancel();
    await step('how-to', () => press(find.text('How to').last));
    await back();
    await step('choose-exercise', () => press(find.text('From library')));
    await back();
    await cancel();

    await scroll(-5000);
    if (!isThere(find.byTooltip('More'))) await press(find.textContaining('exercise(s)').first);
    await scrollTo(find.text('Finish workout').first);
    await press(find.text('Finish workout').first);
    await scroll(-5000);
    if (!isThere(find.byTooltip('More'))) await press(find.textContaining('exercise(s)').first);
    await scrollTo(find.byTooltip('More').first);
    await press(find.byTooltip('More').first);
    await step('share-workout', () => press(find.text('Share')));
    await step('share-workout-weights', () => press(find.text('Weights and score')));
    await step('share-workout-end', () => press(find.byType(WorkoutPicture)));
    await cancel();
    await scroll(-5000);
  }

  Future<void> _library() async {
    await step('library', () => press(find.text('Exercise library')));
    await step('equipment', () => press(find.text('What I have')));
    await press(find.widgetWithText(FilterChip, 'Dumbbells'));
    await step('library-what-i-have', () => press(find.text('Save')));
    await press(find.text('What I have'));
    await step('library-search', () => tester.enterText(find.byType(TextField), 'smith'));
    await keyboard();
    await step('new-exercise', () => press(find.byTooltip('New exercise')));
    await step('new-exercise-mistakes', () async {
      await tester.enterText(field('Video link (optional)'), 'x y');
      await press(find.text('Save'));
    });
    await step('muscle-suggestions', () => press(field('Muscle')));
    await keyboard();
    await closeSuggestions();
    await cancel();
    await scrollTo(find.byIcon(Icons.chevron_right).first);
    await step('exercise', () => press(find.byIcon(Icons.chevron_right).first));
    await back();
    await scroll(-3000);
    await step('library-nothing-found', () => tester.enterText(find.byType(TextField), 'zzzz'));
    await back();
    await back();
  }

  Future<void> _stats() async {
    await logWorkout(daysAgo(0), name: 'Everything', [
      for (final (name, sets) in [('Barbell Bench Press', 14), ('Pull-Up', 9), ('DB Curl', 24), ('My very own cable exercise', 3)])
        anExercise(name, [for (var i = 0; i < sets; i++) aSet(20, 10)]),
    ]);
    for (var days = 1; days < 24; days++) {
      await StorageService.saveCalories(CalorieEntry(daysAgo(days), 2400 + days % 3 * 100));
    }
    await step('stats', () => press(find.text('Stats')));
    await StorageService.saveMeasurement(Measurement(daysAgo(200), const {BodyMeasure.waist: 104, BodyMeasure.bodyFat: 27}));
    await StorageService.saveMeasurement(Measurement(daysAgo(90), const {BodyMeasure.waist: 98.5, BodyMeasure.neck: 40.5}));
    for (final (days, color) in [(200, Colors.teal), (90, Colors.brown), (0, Colors.indigo)]) {
      await PhotoDatabase.instance.add(daysAgo(days), await aPicture(tester, color, width: 300, height: 400));
    }
    await step('measurements', () async {
      await press(find.text('Measurements'));
      await loadPictures(tester);
    });
    await step('measurements-photos', () async {
      await scrollTo(find.text('Photos'));
      await loadPictures(tester);
    });
    await step('add-photo', () => press(find.byTooltip('Add photo')));
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    await step('photos', () async {
      await press(find.bySemanticsLabel(RegExp('^Photo from')).last);
      await loadPictures(tester);
    });
    await back();
    await step('measurements-end', () => scroll(3000));
    await step('add-measurements', () => press(find.byTooltip('Add measurements')));
    await keyboard();
    await step('add-measurements-empty', () => press(find.text('Save')));
    await cancel();
    await back();
    await step('stats-activity', () => scrollTo(find.text('Calories burned')));
    await step('stats-activity-weeks', () => press(find.text('Weeks')));
    await step('stats-training', () => scrollTo(find.text('Training done')));
    await press(find.text('Week off'));
    await step('stats-muscles', () => scrollTo(find.text('Sets per muscle')));
    await step('muscle-range', () => press(find.byTooltip('Change how many sets to aim for')));
    await keyboard();
    await cancel();
    await step('muscle', () => press(find.bySemanticsLabel(RegExp('^Chest: '))));
    await press(find.text('Close'));
    await step('stats-calories', () => scrollTo(find.text('Calories per day')));
    await step('stats-needs', () => scrollTo(find.text('Go by my logs')));
    await scrollTo(find.text('Add training'));
    await step('add-training', () => press(find.text('Add training')));
    await step('add-training-filled', () async {
      await tester.enterText(field('Times per week'), '3');
      await tester.enterText(field('Minutes'), '45');
    });
    await keyboard();
    await cancel();
    await scroll(-6000);
    await scrollTo(find.textContaining('Weight lifting, 3 ×'));
    await step('edit-training', () => press(find.textContaining('Weight lifting, 3 ×')));
    await cancel();
    await step('stats-end', () => scroll(3000));
    await scroll(-6000);
    await step('body-details', () => press(find.text('Edit details')));
    await step('body-details-mistakes', () async {
      await tester.enterText(find.widgetWithText(TextField, 'Body fat (%)'), '99');
      await press(find.text('Save'));
    });
    await keyboard();
    await step('birth-date', () => press(find.text('Date of birth')));
    await cancel();
    await cancel();
    await back();

    final profile = await StorageService.getProfile();
    await StorageService.saveProfile(BodyProfile(
      birthDate: DateTime(DateTime.now().year - 15),
      gender: Gender.female,
      heightCm: 170,
      waistCm: 70,
      dailyLife: DailyLife.someWalking,
    ));
    await step('stats-under-18', () => press(find.text('Stats')));
    await step('stats-under-18-middle', () => scroll(400));
    await step('stats-under-18-end', () => scroll(3000));
    await StorageService.saveProfile(profile);
    await back();
  }

  Future<void> _settings() async {
    await step('settings', () => press(find.byTooltip('Settings')));
    await step('settings-reminders', () => scroll(400));
    await step('settings-end', () => scroll(3000));
    await scroll(-6000);
    await step('settings-solid', () => press(find.text('Solid cards')));
    await scrollTo(find.text('Body details'));
    await step('stats-solid', () => press(find.text('Body details')));
    await step('dialog-solid', () => press(find.text('Edit details')));
    await cancel();
    await back();
    await back();
    await step('home-solid', () => scroll(-3000));
    await press(find.byTooltip('Settings'));
    await press(find.text('Solid cards'));
    await scrollTo(find.byTooltip('Weigh-in time'));
    await step('reminder-time', () => press(find.byTooltip('Weigh-in time')));
    await cancel();
    await step('add-meal', () => press(find.text('Add meal')));
    await step('add-meal-time', () => press(find.text('Snack').last));
    await step('meal-added', () => press(find.text('OK')));
    await scroll(3000);
    await step('clear-data', () => press(find.text('Clear app data')));
    await cancel();
    await scroll(3000);
    await step('no-update', () => press(find.text('Check for updates')));
    publish(null, status: 403);
    await step('update-error', () => press(find.text('Check for updates')));
    final update = publish('999.10.10', notes: ['### ✨ New Features', for (var i = 1; i < 25; i++) '- Something new number $i that is explained here', '### 🧩 Fixes', '- Fixed it'].join('\n'));
    await step('update', () => press(find.text('Check for updates')));
    await press(find.text('Update (62 MB)'));
    update.progress.add(0.4);
    await step('update-loading', () => tester.pumpAndSettle());
    update.progress.addError(const UpdateException('JimBro isn\'t allowed to change the folder it is in.', needsWebsite: true));
    await step('update-failed', () => waitUntil(tester, () => isThere(find.text('Open website'))));
    await press(find.text('Later'));
    await scroll(-6000);
    await scrollTo(find.text('Edit weight details'));
    await step('weights', () => press(find.text('Edit weight details')));
    await step('weights-end', () => scroll(600));
    await step('add-weight', () => press(find.byIcon(Icons.add)));
    await keyboard();
    await type(tester, find.byType(TextField).last, '2000');
    await step('weight-error', () => press(find.text('Add')));
    await type(tester, find.byType(TextField).last, '320');
    await step('weight-question', () => press(find.text('Add')));
    await press(find.text('Change'));
    await cancel();
    await step('edit-weight', () => press(find.byTooltip('Edit selected')));
    await cancel();
    await back();
    await back();
    // as on Android, before exact times are allowed
    (Reminders.instance.notifications as FakeNotifications)
      ..scheduling = Scheduling.weekly
      ..onTime = false;
    await press(find.byTooltip('Settings'));
    await step('settings-late', () => scroll(400));

    // as on Android, without and with access to what other apps recorded
    await StorageService.setHealthApps(true);
    for (final state in [HealthAccess.missing, HealthAccess.denied]) {
      healthApps.state = state;
      await back();
      await press(find.byTooltip('Settings'));
      await step('settings-health-${state.name}', () => scrollTo(find.text(healthApps.name)));
    }
    publish(null);
    await StorageService.clearAll();
    await StorageService.setHealthApps(true);
    for (final name in ['Health Connect', 'Apple Health']) {
      healthApps
        ..state = HealthAccess.allowed
        ..name = name;
      await back();
      await press(find.byTooltip('Settings'));
      await step('settings-${name.toLowerCase().replaceAll(' ', '-')}', () => scrollTo(find.text(healthApps.name)));
      await step('settings-${name.toLowerCase().replaceAll(' ', '-')}-end', () => scrollTo(find.text('Share weight')));
    }
    // still training after midnight
    await StorageService.saveWorkoutInstance(WorkoutInstance(
      id: 'late',
      name: 'Upper body on a Wednesday evening',
      date: daysAgo(1),
      exercises: [Exercise(id: 'late', name: 'Barbell Bench Press', sets: [SetEntry(weightKg: 60, reps: 8)])],
      lastSetAt: DateTime.now(),
    ));
    await back();
    await step('home-late', () => scrollTo(find.text('Continue')));
    await press(find.text('Continue'));
    await press(find.text('Add Set'));
    await type(tester, find.byType(TextField).at(1), '9000');
    await step('set-error', () => scrollTo(find.byType(TextField).at(1)));
    await type(tester, find.byType(TextField).at(1), '900');
    await step('set-question', () => press(find.byTooltip('Log set 2 of Barbell Bench Press')));
    await press(find.text("It's right"));
    await back();
    await scroll(-6000);
    await press(find.byTooltip('Settings'));
    await scrollTo(find.text('Weekly backup'));
    await step('weekly-backup', () => press(find.text('Weekly backup')));
    (BackupFolder.instance as FakeFolders).chosen = (location: '/cloud', name: 'Backups of my phone and my computer');
    await press(find.text('Choose folder'));
    await step('weekly-backup-menu', () => press(find.text('Weekly backup')));
    (BackupFolder.instance as FakeFolders).isGone = true;
    await step('weekly-backup-failed', () => press(find.text('Save now')));
    await back();
    await step('home-backup-failed', () => scroll(-6000));
    await press(find.text('Turn off'));
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(70), 80));
    AutoBackup.clock = () => daysAgo(-40);
    await press(find.text('Stats'));
    await back();
    await step('home-backup-old', () => scroll(-6000));
    AutoBackup.clock = DateTime.now;
    await press(find.byTooltip('Settings'));
    await scrollTo(find.text('Export backup'));
    await step('backup-saved', () => press(find.text('Export backup')));
    (Files.instance as FakeFiles).toOpen = (Files.instance as FakeFiles).saved.values.single;
    await step('restore-backup', () => press(find.text('Restore backup')));
    await press(find.text('Restore'));
    await step('backup-restored', () => scrollTo(find.text('Export backup')));
    await step('export-table', () => press(find.text('Export for spreadsheets')));
    await press(find.text('Weights').last);
  }
}
