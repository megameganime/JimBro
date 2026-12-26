import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/services/notifications.dart';

// Shared with test/. It is here because a browser can't load files from outside this folder, and it has
// no dart:io, which doesn't exist there.

/// Records what would have been shown to the user.
class FakeNotifications implements Notifications {
  FakeNotifications({this.scheduling = Scheduling.repeating, this.allowed = true});

  @override
  Scheduling scheduling;
  bool allowed;

  DateTime? daily;
  List<DateTime> planned = [];
  int shown = 0;

  @override
  Future<bool> requestPermission() async => allowed;

  @override
  Future<void> cancelAll() async {
    daily = null;
    planned = [];
  }

  @override
  Future<void> show(String title, String body) async => shown++;

  @override
  Future<void> repeatDaily(DateTime first, String title, String body) async => daily = first;

  @override
  Future<void> scheduleAll(List<DateTime> times, String title, String body) async => planned = times;
}

/// Taps [finder], scrolling to it first if needed.
Future<void> tap(WidgetTester tester, Finder finder) async {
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
  await tester.enterText(finder, text);
  await tester.pumpAndSettle();
}
