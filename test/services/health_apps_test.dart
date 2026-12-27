import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/services/health_apps.dart';

void main() {
  test('activities of other apps get their name in JimBro', () {
    for (final (type, activity) in [
      (HealthWorkoutActivityType.STRENGTH_TRAINING, weightLifting),
      (HealthWorkoutActivityType.TRADITIONAL_STRENGTH_TRAINING, weightLifting),
      (HealthWorkoutActivityType.WALKING, walking),
      (HealthWorkoutActivityType.RUNNING_TREADMILL, running),
      (HealthWorkoutActivityType.BIKING, cycling),
      (HealthWorkoutActivityType.SWIMMING_POOL, swimming),
      (HealthWorkoutActivityType.ROWING_MACHINE, rowing),
      (HealthWorkoutActivityType.STAIRS, stairs),
      (HealthWorkoutActivityType.JUMP_ROPE, jumpingRope),
    ]) {
      expect(HealthApps.activityOf(type), (activity, null), reason: type.name);
    }
    expect(HealthApps.activityOf(HealthWorkoutActivityType.GOLF), (otherActivity, 'Golf'));
    expect(HealthApps.activityOf(HealthWorkoutActivityType.WATER_POLO), (otherActivity, 'Water polo'));
    expect(HealthApps.activityOf(HealthWorkoutActivityType.OTHER), (otherActivity, null));
  });

  test('what JimBro has no name for keeps its own', () {
    for (final type in HealthWorkoutActivityType.values) {
      if (type == HealthWorkoutActivityType.OTHER) continue;
      final (activity, otherName) = HealthApps.activityOf(type);
      expect(otherName, activity == otherActivity ? isNotEmpty : isNull, reason: type.name);
    }
  });

  test('there is nothing to read on a computer', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final platform in [TargetPlatform.windows, TargetPlatform.linux]) {
      debugDefaultTargetPlatformOverride = platform;
      final apps = HealthApps(), day = DateTime(2026, 12, 26);
      expect([await apps.access(), await apps.requestAccess()], [HealthAccess.unsupported, HealthAccess.unsupported]);
      expect([await apps.steps(day), await apps.sessions(day)], [null, null]);
      await apps.openSettings();
    }
    debugDefaultTargetPlatformOverride = null;
  });

  test('steps are read for whole days, today too', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('flutter_health');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final asked = <(DateTime, DateTime)>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method != 'getTotalStepsInInterval') return true;
      DateTime time(String name) => DateTime.fromMillisecondsSinceEpoch(call.arguments[name] as int);
      asked.add((time('startTime'), time('endTime')));
      return 10000;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final now = DateTime.now();
    DateTime day(int after) => DateTime(now.year, now.month, now.day + after);
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      debugDefaultTargetPlatformOverride = platform;
      asked.clear();
      expect(await HealthApps().steps(day(-1)), {day(-1): 10000, day(0): 10000});
      expect(asked, [(day(-1), day(0)), (day(0), day(1))]);
    }
    debugDefaultTargetPlatformOverride = null;
  });
}
