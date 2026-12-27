import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/health_feature.dart';
import 'package:jim_bro/models/health_session.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/notifications.dart';

// Shared with test/. It is here because a browser can't load files from outside this folder, and it has
// no dart:io, which doesn't exist there.

/// Records what would have been shown to the user.
class FakeNotifications implements Notifications {
  FakeNotifications({this.scheduling = Scheduling.weekly, this.allowed = true});

  @override
  Scheduling scheduling;
  bool allowed;
  bool onTime = true;

  List<PlannedReminder> planned = [];
  List<PlannedReminder> shown = [];

  Iterable<PlannedReminder> plannedOf(ReminderKind kind) => planned.where((reminder) => reminder.kind == kind);

  @override
  Future<bool> requestPermission() async => allowed;

  @override
  Future<bool> areOnTime() async => onTime;

  @override
  Future<void> requestOnTime() async => onTime = allowed;

  /// When the rest is over, if that was planned.
  DateTime? restEnd;

  @override
  Future<void> planRest(DateTime end, {required String next}) async => restEnd = end;

  @override
  Future<void> cancelRest() async => restEnd = null;

  @override
  Future<void> show(PlannedReminder reminder) async => shown.add(reminder);

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async => planned = reminders;
}

/// Stands for Health Connect or Apple Health, with what other apps recorded.
class FakeHealthApps implements HealthApps {
  HealthAccess state = HealthAccess.unsupported;

  /// What the user answers when asked for access.
  bool allows = true;

  Map<DateTime, int> counted = {};
  List<HealthSession> recorded = [];

  /// What scales measured.
  final weighed = <ScaleValue, List<ScaleReading>>{};

  /// What JimBro shared, by the id of the record.
  final written = <String, SharedRecord>{};
  int _writes = 0;

  /// What the user was asked for.
  final asked = <HealthFeature>[];

  /// The first day of each time the steps were read.
  final readFrom = <DateTime>[];

  @override
  String name = 'Health Connect';

  @override
  Future<HealthAccess> access([HealthFeature feature = HealthFeature.activities]) async => state;

  @override
  Future<HealthAccess> requestAccess([HealthFeature feature = HealthFeature.activities]) async {
    asked.add(feature);
    if (state == HealthAccess.denied && allows) state = HealthAccess.allowed;
    return state;
  }

  @override
  Future<void> openSettings() async => state = HealthAccess.allowed;

  @override
  Future<Map<DateTime, int>?> steps(DateTime first) async {
    readFrom.add(first);
    if (state != HealthAccess.allowed) return null;
    return {for (final MapEntry(key: day, value: count) in counted.entries) if (!day.isBefore(first)) day: count};
  }

  @override
  Future<List<HealthSession>?> sessions(DateTime first) async => state != HealthAccess.allowed
      ? null
      : [for (final session in recorded) if (!session.start.isBefore(first)) session];

  @override
  Future<List<ScaleReading>?> scaleReadings(ScaleValue kind, DateTime first) async => state != HealthAccess.allowed
      ? null
      : [for (final reading in weighed[kind] ?? const <ScaleReading>[]) if (!reading.time.isBefore(first)) reading];

  @override
  Future<String?> write(HealthFeature feature, SharedRecord record) async {
    written['record ${++_writes}'] = record;
    return 'record $_writes';
  }

  @override
  Future<void> remove(HealthFeature feature, String item, String recordId) async => written.remove(recordId);
}

/// Waits until [isTrue], for at most five seconds. A real database takes a moment to answer,
/// in a browser more than elsewhere.
Future<void> waitUntil(WidgetTester tester, bool Function() isTrue) async {
  for (var i = 0; i < 100 && !isTrue(); i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

/// Whether [finder] finds anything. `first`, `last` and `at` throw as long as there is nothing to pick from.
bool isThere(Finder finder) {
  try {
    return finder.evaluate().isNotEmpty;
  } on StateError {
    return false;
  } on RangeError {
    return false;
  }
}

/// Taps [finder], waiting for it and scrolling to it first if needed.
Future<void> tap(WidgetTester tester, Finder finder) async {
  if (!isThere(finder)) await waitUntil(tester, () => isThere(finder));
  expect(finder, findsOneWidget);
  if (finder.hitTestable().evaluate().isEmpty) {
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder field(String label) => find.widgetWithText(TextField, label);

Future<void> type(WidgetTester tester, Finder finder, String text) async {
  if (!isThere(finder)) await waitUntil(tester, () => isThere(finder));
  await tester.enterText(finder, text);
  await tester.pumpAndSettle();
}
