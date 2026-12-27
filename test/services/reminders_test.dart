import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/measurement.dart';
import 'package:jim_bro/services/notifications.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNotifications notifications;
  Reminders reminders() => Reminders.instance;
  setUp(() => notifications = useEmptyApp());

  test('turning one on saves and plans it, turning it off removes both', () async {
    expect(await reminders().save(const ReminderSettings(weighIn: 480)), isTrue);
    expect((await StorageService.getReminders()).weighIn, 480);
    expect(notifications.planned, isNotEmpty);
    await reminders().save(const ReminderSettings());
    expect((await StorageService.getReminders()).isEmpty, isTrue);
    expect(notifications.planned, isEmpty);
  });

  test('turning one off leaves the others alone', () async {
    await reminders().save(const ReminderSettings(weighIn: 480, meals: true));
    await reminders().save(const ReminderSettings(meals: true));
    expect(notifications.plannedOf(ReminderKind.weighIn), isEmpty);
    expect(notifications.plannedOf(ReminderKind.meal), isNotEmpty);
  });

  test('without permission nothing is saved or planned', () async {
    notifications.allowed = false;
    expect(await reminders().save(const ReminderSettings(meals: true)), isFalse);
    expect((await StorageService.getReminders()).isEmpty, isTrue);
    expect(notifications.planned, isEmpty);
  });

  test('nothing is planned while everything is off', () async {
    await reminders().update();
    expect(notifications.planned, isEmpty);
  });

  test('there is no weigh-in reminder on a day that already has a weight', () async {
    await StorageService.upsertDatedWeight(WeightEntry(DateTime.now(), 80));
    await reminders().save(const ReminderSettings(weighIn: 23 * 60 + 59));
    final today = StorageService.dayKey(DateTime.now());
    expect(notifications.planned.where((reminder) => StorageService.dayKey(reminder.time) == today), isEmpty);
  });

  test('going over the goal is noticed without restarting the app', () async {
    await StorageService.saveCalorieGoal(2000);
    await reminders().save(const ReminderSettings(burn: 600));
    expect(notifications.planned, isEmpty);
    await StorageService.saveCalories(CalorieEntry(DateTime.now(), 2500));
    await reminders().update();
    expect(notifications.planned.single.kind, ReminderKind.burn);
  });

  test('the body fat from a scale does not postpone the next measuring', () async {
    await StorageService.saveMeasurement(Measurement(daysAgo(20), const {BodyMeasure.waist: 80}));
    await StorageService.saveMeasurement(Measurement(daysAgo(1), const {BodyMeasure.bodyFat: 20}));
    await reminders().save(const ReminderSettings(measure: 480));
    final next = notifications.plannedOf(ReminderKind.measure).first.time;
    expect(StorageService.dayKey(next), StorageService.dayKey(dayBefore(-8)));
  });

  test('phones never have to plan more than the 64 notifications iOS allows', () async {
    await StorageService.saveMealTimes([for (var i = 0; i < MealTime.maxPerDay; i++) MealTime(MealKind.snack, 1380 + i)]);
    await StorageService.saveCalorieGoal(2000);
    await StorageService.saveCalories(CalorieEntry(daysAgo(1), 2500));
    await reminders().save(const ReminderSettings(weighIn: 1430, meals: true, burn: 1431));
    expect(notifications.planned.length, lessThanOrEqualTo(64));
  });

  test('systems that cannot repeat get the coming month planned ahead', () async {
    notifications.scheduling = Scheduling.single;
    await reminders().save(const ReminderSettings(weighIn: 480));
    expect(notifications.planned.length, inInclusiveRange(30, 31));
    expect(notifications.planned.any((reminder) => reminder.repeats), isFalse);
    expect(notifications.planned.map((reminder) => StorageService.dayKey(reminder.time)).toSet(), hasLength(notifications.planned.length));
  });

  testWidgets('where nothing can be planned, the open app shows what is due', (tester) async {
    notifications.scheduling = Scheduling.none;
    await StorageService.saveCalorieGoal(2000);
    await reminders().save(const ReminderSettings(weighIn: 480, meals: true));
    expect(notifications.planned, isEmpty);
    await tester.pump(const Duration(seconds: 1));
    expect(notifications.shown, isEmpty);

    // the computer wakes up after two days: one of each kind is enough
    reminders().clock = () => DateTime.now().add(const Duration(days: 2));
    await tester.pump(const Duration(seconds: 20));
    expect(notifications.shown.map((reminder) => reminder.kind), unorderedEquals([ReminderKind.weighIn, ReminderKind.meal]));
    expect(notifications.shown.singleWhere((reminder) => reminder.kind == ReminderKind.meal).title, 'Time for dinner');

    await reminders().save(const ReminderSettings());
    await tester.pump(const Duration(minutes: 1));
    expect(notifications.shown, hasLength(2));
  });
}
