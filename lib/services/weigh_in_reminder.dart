import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/services/notifications.dart';

/// Reminds the user to weigh themselves, at the time saved in the settings.
class WeighInReminder {
  /// The reminder used by the whole app.
  static WeighInReminder instance = WeighInReminder(Notifications());

  final Notifications notifications;

  WeighInReminder(this.notifications);

  static const title = 'Good morning!';
  static const body = 'Time for your weigh-in.';

  /// How far ahead reminders are planned on systems that can't repeat them.
  static const _plannedDays = 30;

  Timer? _timer;

  /// Whether reminders also arrive while the app is closed.
  bool get worksWhenClosed => notifications.scheduling != Scheduling.none;

  /// Turns the reminder on, [minutes] after midnight. Returns false when the user or the
  /// system doesn't allow notifications.
  Future<bool> turnOn(int minutes) async {
    if (!await notifications.requestPermission()) return false;
    await StorageService.saveReminderMinutes(minutes);
    await update();
    return true;
  }

  Future<void> turnOff() async {
    await StorageService.saveReminderMinutes(null);
    _timer?.cancel();
    await notifications.cancelAll();
  }

  /// Plans the reminder again. Call this when the app starts and after a weight was logged,
  /// because there is no reminder on a day that already has a weight.
  Future<void> update() async {
    try {
      _timer?.cancel();
      final minutes = await StorageService.getReminderMinutes();
      if (minutes == null) return;
      await notifications.cancelAll();
      final now = DateTime.now();
      final weights = await StorageService.getWeights();
      final weighedToday = weights.isNotEmpty && StorageService.dayKey(weights.last.date) == StorageService.dayKey(now);
      final times = upcoming(now, minutes, count: _plannedDays, skipToday: weighedToday);
      switch (notifications.scheduling) {
        case Scheduling.repeating:
          await notifications.repeatDaily(times.first, title, body);
        case Scheduling.single:
          await notifications.scheduleAll(times, title, body);
        case Scheduling.none:
          // checked regularly, because long timers stop while a computer sleeps
          _timer = Timer.periodic(const Duration(seconds: 20), (_) async {
            if (DateTime.now().isBefore(times.first)) return;
            _timer?.cancel();
            await notifications.show(title, body);
            await update();
          });
      }
    } catch (error) {
      // the app works without reminders
      debugPrint('Reminder not planned: $error');
    }
  }

  /// The next [count] days at [minutes] after midnight that are later than [now].
  @visibleForTesting
  static List<DateTime> upcoming(DateTime now, int minutes, {required int count, bool skipToday = false}) {
    DateTime on(int daysAhead) => DateTime(now.year, now.month, now.day + daysAhead, minutes ~/ 60, minutes % 60);
    final first = skipToday || !on(0).isAfter(now) ? 1 : 0;
    return [for (var i = 0; i < count; i++) on(first + i)];
  }
}
