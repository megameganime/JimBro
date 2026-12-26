import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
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

  @override
  Future<void> show(PlannedReminder reminder) async => shown.add(reminder);

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async => planned = reminders;
}

/// Waits until [isTrue], for at most five seconds. A real database takes a moment to answer,
/// in a browser more than elsewhere.
Future<void> waitUntil(WidgetTester tester, bool Function() isTrue) async {
  for (var i = 0; i < 100 && !isTrue(); i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

/// Taps [finder], waiting for it and scrolling to it first if needed.
Future<void> tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) await waitUntil(tester, () => finder.evaluate().isNotEmpty);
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
  if (finder.evaluate().isEmpty) await waitUntil(tester, () => finder.evaluate().isNotEmpty);
  await tester.enterText(finder, text);
  await tester.pumpAndSettle();
}
