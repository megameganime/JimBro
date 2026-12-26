import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// What the system can do while the app is closed.
enum Scheduling {
  /// Repeat a notification every day.
  repeating,

  /// Show notifications at times planned ahead.
  single,

  /// Nothing; notifications only appear while the app is open.
  none,
}

/// Shows and schedules notifications on every platform.
class Notifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<bool>? _ready;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails('weigh_in', 'Weigh-in reminder', importance: Importance.high, priority: Priority.high),
    iOS: DarwinNotificationDetails(),
    linux: LinuxNotificationDetails(),
    windows: WindowsNotificationDetails(),
    web: WebNotificationDetails(),
  );

  Scheduling get scheduling {
    if (kIsWeb) return Scheduling.none;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android || TargetPlatform.iOS => Scheduling.repeating,
      TargetPlatform.windows => Scheduling.single,
      _ => Scheduling.none,
    };
  }

  Future<bool> _init() => _ready ??= () async {
        final ready = await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@drawable/ic_notification'),
            // permission is asked for when the user turns the reminder on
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
              groupName: 'weigh_in',
            ),
            web: WebInitializationSettings(),
          ),
        );
        if (scheduling == Scheduling.repeating) await _setTimeZone();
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
        TargetPlatform.android => await _plugin
                .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
                ?.requestNotificationsPermission() ??
            false,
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

  Future<void> cancelAll() async {
    try {
      if (await _init()) await _plugin.cancelAll();
    } catch (error) {
      debugPrint('Notifications not available: $error');
    }
  }

  Future<void> show(String title, String body) async {
    if (await _init()) await _plugin.show(id: 0, title: title, body: body, notificationDetails: _details);
  }

  /// Shows a notification at the time of [first] on that day and every day after it.
  Future<void> repeatDaily(DateTime first, String title, String body) async {
    if (!await _init()) return;
    await _plugin.zonedSchedule(
      id: 0,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(first, tz.local),
      notificationDetails: _details,
      // may be a few minutes late, but needs no extra permission
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleAll(List<DateTime> times, String title, String body) async {
    if (!await _init()) return;
    for (final (i, time) in times.indexed) {
      await _plugin.zonedSchedule(
        id: i,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(time, tz.UTC),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
