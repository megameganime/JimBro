import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/services/notifications.dart';

/// Plans the reminders the user turned on in the settings.
class Reminders {
  /// The reminders used by the whole app.
  static Reminders instance = Reminders(Notifications());

  final Notifications notifications;

  Reminders(this.notifications);

  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  Timer? _timer;
  bool _anyOn = false;
  Future<void>? _lastUpdate;

  /// Whether reminders also arrive while the app is closed.
  bool get worksWhenClosed => notifications.scheduling != Scheduling.none;

  /// Saves which reminders are on and plans them. Returns false, without saving, when the user or
  /// the system doesn't allow notifications.
  Future<bool> save(ReminderSettings settings) async {
    if (!settings.isEmpty && !await notifications.requestPermission()) return false;
    await StorageService.saveReminders(settings);
    await update();
    return true;
  }

  /// Whether reminders arrive on time, and not up to an hour late.
  Future<bool> areOnTime() => notifications.areOnTime();

  /// Lets the user allow that in the system settings.
  Future<void> requestOnTime() async {
    await notifications.requestOnTime();
    await update();
  }

  /// Plans all reminders again. Call this when the app starts and after something changed that they
  /// depend on: weights, calories, goals, body details or the meal schedule.
  Future<void> update() {
    // one after the other, so an older plan never replaces a newer one
    final previous = _lastUpdate;
    return _lastUpdate = () async {
      if (previous != null) await previous;
      await _update();
    }();
  }

  Future<void> _update() async {
    try {
      _timer?.cancel();
      final settings = await StorageService.getReminders();
      if (settings.isEmpty) {
        if (_anyOn) await notifications.replaceAll(const []);
        _anyOn = false;
        return;
      }
      _anyOn = true;

      final plan = await StorageService.getCaloriePlan();
      final weighedToday = plan.analysis.history.any((entry) => DateUtils.isSameDay(entry.day, plan.now));
      final scheduling = notifications.scheduling;
      final reminders = planReminders(
        settings: settings,
        plan: plan,
        weighedToday: weighedToday,
        training: settings.training == null ? null : await StorageService.getPlanOfTheDay(),
        lastMeasured: settings.measure == null ? null : await _getLastMeasured(),
        days: switch (scheduling) { Scheduling.weekly => 7, Scheduling.single => 30, Scheduling.none => 1 },
        weekly: scheduling == Scheduling.weekly,
      );
      if (scheduling == Scheduling.none) {
        _showWhenDue(reminders);
      } else {
        await notifications.replaceAll(reminders);
      }
    } catch (error) {
      // the app works without reminders
      debugPrint('Reminders not planned: $error');
    }
  }

  void _showWhenDue(List<PlannedReminder> reminders) {
    // checked regularly, because long timers stop while a computer sleeps
    _timer = Timer.periodic(const Duration(seconds: 20), (_) async {
      final now = clock();
      final due = reminders.where((reminder) => !reminder.time.isAfter(now));
      if (due.isEmpty) return;
      _timer?.cancel();
      // only the latest of each kind, after the computer slept through several
      for (final reminder in {for (final reminder in due) reminder.kind: reminder}.values) {
        await notifications.show(reminder);
      }
      await update();
    });
  }

  /// A scale may measure the body fat every day, which isn't what the reminder is about.
  static Future<DateTime?> _getLastMeasured() async {
    final entries = await StorageService.getMeasurements();
    final withLengths = entries.where((entry) => entry.values.keys.any((measure) => measure.isLength));
    return (withLengths.lastOrNull ?? entries.lastOrNull)?.day;
  }
}
