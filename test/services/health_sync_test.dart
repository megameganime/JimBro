import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/health_feature.dart';
import 'package:jim_bro/models/measurement.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNotifications notifications;
  late int changes;
  HealthSync sync() => HealthSync.instance;
  Future<List<ActivityEntry>> activities() async => (await StorageService.getCaloriePlan()).activities;

  setUp(() {
    notifications = useEmptyApp();
    changes = 0;
    sync().addListener(() => changes++);
    healthApps
      ..state = HealthAccess.denied
      ..counted = {dayBefore(20): 6000, dayBefore(0): 9000}
      ..recorded = [aSession(running, days: 20, kcal: 300), aSession(cycling, kcal: 200)];
  });

  test('nothing is read before it is turned on', () async {
    healthApps.state = HealthAccess.allowed;
    await sync().update();
    expect(await activities(), isEmpty);
    expect([healthApps.readFrom, changes], [isEmpty, 0]);
  });

  test('turning it on asks for access and reads the last 30 days', () async {
    expect(await sync().turnOn(), HealthAccess.allowed);
    expect(await StorageService.getHealthApps(), isTrue);
    expect((await activities()).map((entry) => entry.name), ['Walking', 'Running', 'Walking', 'Cycling']);
    expect(healthApps.readFrom, [dayBefore(30)]);
    expect(changes, 1);
  });

  test('it stays off without access', () async {
    healthApps.allows = false;
    expect(await sync().turnOn(), HealthAccess.denied);
    healthApps.state = HealthAccess.missing;
    expect(await sync().turnOn(), HealthAccess.missing);
    expect(await StorageService.getHealthApps(), isFalse);
    expect(await activities(), isEmpty);
  });

  test('later it reads one week, or everything since the last day with data', () async {
    await sync().turnOn();
    await sync().update();
    expect(healthApps.readFrom.last, dayBefore(7));

    useEmptyApp();
    healthApps.state = HealthAccess.allowed;
    await StorageService.setHealthApps(true);
    await sync().update();
    expect(healthApps.readFrom.last, dayBefore(30), reason: 'nothing found so far');
    await StorageService.saveHealthData(steps: {dayBefore(12): 5000});
    await sync().update();
    expect(healthApps.readFrom.last, dayBefore(12));
  });

  test('only changes are told', () async {
    await sync().turnOn();
    await sync().update();
    expect(changes, 1);
    healthApps.counted[dayBefore(0)] = 9100;
    await Future.wait([sync().update(), sync().update()]);
    expect(changes, 2);
  });

  test('the same activity of two apps is stored once', () async {
    healthApps.recorded = [aSession(running, app: 'Strava'), aSession(running, kcal: 300)];
    await sync().turnOn();
    expect((await activities()).map((entry) => entry.app).nonNulls, ['Samsung Health']);
  });

  test('what was read stays when it is turned off or not allowed any more', () async {
    await sync().turnOn();
    healthApps.state = HealthAccess.denied;
    await sync().update();
    expect(await activities(), hasLength(4));
    await sync().turnOff();
    final reads = healthApps.readFrom.length;
    await sync().update();
    expect(healthApps.readFrom, hasLength(reads));
    expect(await activities(), hasLength(4));
  });

  test('there is no reminder to burn what another app already saw burning', () async {
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(3), 80));
    await StorageService.saveCalorieGoal(2000);
    await StorageService.saveCalories(CalorieEntry(daysAgo(0), 2200));
    await Reminders.instance.save(const ReminderSettings(burn: 600));
    expect(notifications.planned, hasLength(1));
    await sync().turnOn();
    expect(notifications.planned, isEmpty);
  });

  group('a scale', () {
    ScaleReading reading(int days, int hour, double value) => (time: dayBefore(days).add(Duration(hours: hour)), value: value, app: 'Scale');
    Future<List<double>> weights() async => [for (final entry in await StorageService.getWeights()) entry.weight];

    setUp(() => healthApps.weighed.addAll({
          ScaleValue.weight: [reading(2, 21, 82), reading(2, 7, 80.5), reading(1, 7, 80.2), reading(0, 0, 5)],
          ScaleValue.bodyFat: [reading(1, 7, 21.5)],
        }));

    test('says the weight and body fat, once that is turned on', () async {
      await sync().turnOn();
      expect(await weights(), isEmpty);
      expect(await sync().turnOn(HealthFeature.weight), HealthAccess.allowed);
      expect(healthApps.asked, [HealthFeature.activities, HealthFeature.weight]);
      expect(await weights(), [80.5, 80.2], reason: 'the first one of each day, if it makes sense');
      expect((await StorageService.getMeasurements()).single.values, {BodyMeasure.bodyFat: 21.5});
      expect((await StorageService.getBodyAnalysis()).weightKg, 80.2);
    });

    test('never replaces what the user typed in', () async {
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(1), 79));
      await StorageService.saveMeasurement(Measurement(daysAgo(1), const {BodyMeasure.bodyFat: 18}));
      await sync().turnOn(HealthFeature.weight);
      expect(await weights(), [80.5, 79]);
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(2), 81));
      await sync().update();
      expect(await weights(), [81, 79]);
      expect((await StorageService.getMeasurements()).single.values, {BodyMeasure.bodyFat: 18});
    });

    test('does not bring back what the user deleted', () async {
      await sync().turnOn(HealthFeature.weight);
      await StorageService.deleteDatedWeight(daysAgo(1));
      await StorageService.deleteMeasurement(daysAgo(1));
      await sync().update();
      expect(await weights(), [80.5]);
      expect(await StorageService.getMeasurements(), isEmpty);
    });

    test('can be corrected by an earlier reading that arrives late, and stays when it is turned off', () async {
      await sync().turnOn(HealthFeature.weight);
      healthApps.weighed[ScaleValue.weight]!.add(reading(1, 6, 80));
      await sync().update();
      expect(await weights(), [80.5, 80]);
      await sync().turnOff(HealthFeature.weight);
      healthApps.weighed[ScaleValue.weight]!.add(reading(3, 6, 77));
      await sync().update();
      expect(await weights(), [80.5, 80]);
    });
  });

  group('sharing', () {
    final end = DateTime.now().subtract(const Duration(minutes: 5));
    Future<void> train(String id, {bool finished = true, String name = 'Push'}) => StorageService.saveWorkoutInstance(WorkoutInstance(
          id: id,
          name: name,
          date: DateTime.now(),
          exercises: [anExercise('Bench', [aSet(100, 8), aSet(100, 8)])],
          finished: finished,
          trainedSeconds: 2700,
          lastSetAt: end,
        ));
    List<SharedRecord> written() => healthApps.written.values.toList();

    setUp(() {
      healthApps
        ..counted = {}
        ..recorded = [];
    });

    test('nothing is given away before it is turned on', () async {
      await train('a');
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 80));
      await sync().turnOn();
      await sync().turnOn(HealthFeature.weight);
      expect(written(), isEmpty);
    });

    test('a finished workout is shared with its time and calories, and follows changes', () async {
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(3), 80));
      await sync().turnOn(HealthFeature.shareWorkouts);
      await train('a', finished: false);
      await logWorkout(daysAgo(0), [anExercise('Dips', [aSet(0, 8)])], id: 'typed', finished: true);
      await sync().share();
      expect(written(), isEmpty, reason: 'it is still going on, or nobody knows when it was');

      await train('a');
      await sync().share();
      await sync().share();
      final record = written().single;
      expect([record.title, record.end.difference(record.start).inMinutes], ['Push', 45]);
      expect(record.end.difference(end).inSeconds, 0);
      final entry = (await activities()).firstWhere((entry) => entry.workoutId == 'a');
      expect([record.kcal!.active, record.kcal!.total], [entry.kcal, entry.kcal! + 60]);

      await train('a', name: 'Chest');
      await sync().share();
      expect(written().single.title, 'Chest');
      await StorageService.deleteWorkoutInstance('a');
      await sync().share();
      expect(written(), isEmpty);
    });

    test('a workout that a watch recorded too is left to the watch', () async {
      await sync().turnOn(HealthFeature.shareWorkouts);
      await train('a');
      await sync().share();
      expect(written(), hasLength(1));
      // the watch is late
      healthApps.recorded = [aSession(weightLifting, kcal: 300)];
      await sync().turnOn();
      expect(written(), isEmpty);
      expect((await activities()).where((entry) => entry.activity == weightLifting), hasLength(1));
    });

    test('only typed weights are shared, and turning it off keeps them there', () async {
      healthApps.weighed[ScaleValue.weight] = [(time: dayBefore(1), value: 80, app: 'Scale')];
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(2), 90));
      await sync().turnOn(HealthFeature.weight);
      await sync().turnOn(HealthFeature.shareWeights);
      expect(written(), isEmpty, reason: 'only from now on');
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 79.5));
      await sync().share();
      expect(written().single.weightKg, 79.5);
      expect(written().single.start.isAfter(DateTime.now()), isFalse);
      await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 79.8));
      await sync().share();
      expect(written().single.weightKg, 79.8);
      await sync().turnOff(HealthFeature.shareWeights);
      await StorageService.deleteDatedWeight(daysAgo(0));
      await sync().share();
      expect(written(), hasLength(1));
    });
  });
}
