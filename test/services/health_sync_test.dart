import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/calorie_entry.dart';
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
}
