import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/services/notifications.dart';
import 'package:jim_bro/services/weigh_in_reminder.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNotifications notifications;
  WeighInReminder reminder() => WeighInReminder.instance;
  setUp(() => notifications = useEmptyApp());

  test('the next reminder is today if the time is still ahead, otherwise tomorrow', () {
    List<DateTime> next(DateTime now, {bool skipToday = false}) =>
        WeighInReminder.upcoming(now, 7 * 60 + 30, count: 2, skipToday: skipToday);
    expect(next(DateTime(2026, 12, 30, 6)), [DateTime(2026, 12, 30, 7, 30), DateTime(2026, 12, 31, 7, 30)]);
    expect(next(DateTime(2026, 12, 30, 7, 30)), [DateTime(2026, 12, 31, 7, 30), DateTime(2027, 1, 1, 7, 30)]);
    expect(next(DateTime(2026, 12, 30, 6), skipToday: true).first, DateTime(2026, 12, 31, 7, 30));
    // the clock changes in between
    expect(next(DateTime(2026, 3, 28, 12)).first, DateTime(2026, 3, 29, 7, 30));
  });

  test('turning it on saves the time and plans it, turning it off removes both', () async {
    expect(await reminder().turnOn(480), isTrue);
    expect(await StorageService.getReminderMinutes(), 480);
    expect([notifications.daily!.hour, notifications.daily!.minute], [8, 0]);
    await reminder().turnOff();
    expect(await StorageService.getReminderMinutes(), isNull);
    expect(notifications.daily, isNull);
  });

  test('without permission it stays off', () async {
    notifications.allowed = false;
    expect(await reminder().turnOn(480), isFalse);
    expect(await StorageService.getReminderMinutes(), isNull);
    expect(notifications.daily, isNull);
  });

  test('nothing is planned while it is off', () async {
    await reminder().update();
    expect(notifications.daily, isNull);
  });

  test('there is no reminder on a day that already has a weight', () async {
    await reminder().turnOn(23 * 60 + 59);
    final dayBefore = notifications.daily!;
    await StorageService.upsertDatedWeight(WeightEntry(DateTime.now(), 80));
    await reminder().update();
    expect(notifications.daily!.isAfter(dayBefore) || dayBefore.day != DateTime.now().day, isTrue);
    expect(notifications.daily!.day, isNot(DateTime.now().day));
  });

  test('systems that cannot repeat get the coming days planned ahead', () async {
    notifications.scheduling = Scheduling.single;
    await reminder().turnOn(480);
    expect(notifications.daily, isNull);
    expect(notifications.planned, hasLength(30));
    expect(notifications.planned.map((time) => time.hour).toSet(), {8});
    expect(notifications.planned.map(StorageService.dayKey).toSet(), hasLength(30));
  });
}
