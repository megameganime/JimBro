import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// What the system can do while the app is closed.
enum Scheduling {
  /// Repeat a notification every week.
  weekly,

  /// Show notifications at times planned ahead.
  single,

  /// Nothing; notifications only appear while the app is open.
  none,
}

/// Shows and schedules notifications on every platform.
class Notifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<bool>? _ready;

  static NotificationDetails _detailsOf(ReminderKind kind) => NotificationDetails(
        android: AndroidNotificationDetails(kind.id, kind.label, importance: Importance.high, priority: Priority.high),
        iOS: const DarwinNotificationDetails(),
        linux: const LinuxNotificationDetails(),
        windows: const WindowsNotificationDetails(),
        web: const WebNotificationDetails(),
      );

  Scheduling get scheduling {
    if (kIsWeb) return Scheduling.none;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android || TargetPlatform.iOS => Scheduling.weekly,
      TargetPlatform.windows => Scheduling.single,
      _ => Scheduling.none,
    };
  }

  Future<bool> _init() => _ready ??= () async {
        final ready = await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@drawable/ic_notification'),
            // permission is asked for when the user turns a reminder on
            iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
            linux: LinuxInitializationSettings(defaultActionName: 'Open JimBro'),
            windows: WindowsInitializationSettings(
              appName: 'JimBro',
              appUserModelId: 'com.example.jim_bro',
              guid: '5f0c0b7e-6a0d-4c61-9a5b-2f7d2f7c1e64',
              groupName: 'reminders',
            ),
            web: WebInitializationSettings(),
          ),
        );
        if (scheduling == Scheduling.weekly) await _setTimeZone();
        return ready ?? true;
      }();

  /// Repeating notifications follow the local clock, also after it changes to summer time.
  static Future<void> _setTimeZone() async {
    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
    } catch (_) {
      // unknown time zone: the time is still right until the clock changes
    }
  }

  /// Asks for permission if needed. Call this in response to a tap.
  Future<bool> requestPermission() async {
    try {
      if (!await _init()) return false;
      if (kIsWeb) {
        return await _plugin
                .resolvePlatformSpecificImplementation<WebFlutterLocalNotificationsPlugin>()
                ?.requestNotificationsPermission() ??
            false;
      }
      return switch (defaultTargetPlatform) {
        TargetPlatform.android => await _android?.requestNotificationsPermission() ?? false,
        TargetPlatform.iOS => await _plugin
                .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
                ?.requestPermissions(alert: true, sound: true) ??
            false,
        _ => true,
      };
    } catch (error) {
      debugPrint('Notifications not available: $error');
      return false;
    }
  }

  static AndroidFlutterLocalNotificationsPlugin? get _android => kIsWeb || defaultTargetPlatform != TargetPlatform.android
      ? null
      : FlutterLocalNotificationsPlugin().resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// Whether planned notifications arrive on time. Recent versions of Android only do that if the
  /// user allows it, and can be up to an hour late otherwise.
  Future<bool> areOnTime() async {
    try {
      return await _android?.canScheduleExactNotifications() ?? true;
    } catch (error) {
      debugPrint('Exact times not available: $error');
      return false;
    }
  }

  /// Opens the system setting to allow that, until the user comes back.
  Future<void> requestOnTime() async {
    try {
      await _android?.requestExactAlarmsPermission();
    } catch (error) {
      debugPrint('Exact times not available: $error');
    }
  }

  Future<void> show(PlannedReminder reminder) async {
    if (!await _init()) return;
    await _plugin.show(
      id: reminder.kind.index,
      title: reminder.title,
      body: reminder.body,
      notificationDetails: _detailsOf(reminder.kind),
    );
  }

  /// Far from the ids of the reminders.
  static const _restId = 1000;

  static const _restDetails = NotificationDetails(
    android: AndroidNotificationDetails('rest', 'Rest timer', importance: Importance.high, priority: Priority.high),
    iOS: DarwinNotificationDetails(),
    linux: LinuxNotificationDetails(),
    windows: WindowsNotificationDetails(),
    web: WebNotificationDetails(),
  );
  Timer? _restTimer;

  /// Shows the time left until [end], also when Android would announce the end too late.
  Future<void> _showCountdown(DateTime end, {required String next}) => _plugin.show(
        id: _restId + 1,
        title: 'Rest',
        body: next,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'rest_countdown',
            'Rest countdown',
            importance: Importance.low,
            priority: Priority.low,
            when: end.millisecondsSinceEpoch,
            usesChronometer: true,
            chronometerCountDown: true,
            timeoutAfter: end.difference(DateTime.now()).inMilliseconds,
          ),
        ),
      );

  /// Tells the user at [end] that the rest between two sets is over.
  Future<void> planRest(DateTime end, {required String next}) async {
    const title = 'Rest is over';
    _restTimer?.cancel();
    try {
      if (!await _init()) return;
      if (scheduling == Scheduling.none) {
        // the app keeps running there
        _restTimer = Timer(end.difference(DateTime.now()), () async {
          try {
            await _plugin.show(id: _restId, title: title, body: next, notificationDetails: _restDetails);
          } catch (error) {
            debugPrint('Rest timer not shown: $error');
          }
        });
        return;
      }
      if (!end.isAfter(DateTime.now())) return;
      await _plugin.zonedSchedule(
        id: _restId,
        title: title,
        body: next,
        scheduledDate: tz.TZDateTime.from(end, tz.UTC),
        notificationDetails: _restDetails,
        androidScheduleMode:
            await areOnTime() ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
      );
      if (_android != null) await _showCountdown(end, next: next);
    } catch (error) {
      debugPrint('Rest timer not planned: $error');
    }
  }

  Future<void> cancelRest() async {
    _restTimer?.cancel();
    try {
      if (!await _init()) return;
      await _plugin.cancel(id: _restId);
      if (_android != null) await _plugin.cancel(id: _restId + 1);
    } catch (error) {
      debugPrint('Rest timer not cancelled: $error');
    }
  }

  /// Plans [reminders] instead of everything that was planned before.
  Future<void> replaceAll(List<PlannedReminder> reminders) async {
    if (!await _init()) return;
    final onTime = await areOnTime();
    await _plugin.cancelAll();
    for (final (id, reminder) in reminders.indexed) {
      await _plugin.zonedSchedule(
        id: id,
        title: reminder.title,
        body: reminder.body,
        scheduledDate: tz.TZDateTime.from(reminder.time, scheduling == Scheduling.weekly ? tz.local : tz.UTC),
        notificationDetails: _detailsOf(reminder.kind),
        androidScheduleMode: onTime ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: reminder.repeats ? DateTimeComponents.dayOfWeekAndTime : null,
      );
    }
  }
}
