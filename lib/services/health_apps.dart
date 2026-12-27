import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:health/health.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/models/health_session.dart';
import 'package:url_launcher/url_launcher.dart';

/// Whether steps and activities can be read on this device.
enum HealthAccess {
  /// It has no place where apps share them, like computers, browsers and old phones.
  unsupported,

  /// Health Connect has to be installed or updated first.
  missing,

  /// The user didn't allow it.
  denied,
  allowed,
}

/// Reads what other apps recorded: from Health Connect on Android, where Samsung Health, Fitbit,
/// Garmin and others share it, and from Apple Health on iPhones.
class HealthApps {
  static const _channel = MethodChannel('jim_bro/health');

  late final _health = Health();
  Future<void>? _ready;
  final _appNames = <String, String>{};

  // "kIsWeb ||" and "!kIsWeb &&" keep the package out of the web version, where it can't run
  static bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static bool get _isApple => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// Where the data comes from.
  String get name => _isApple ? 'Apple Health' : 'Health Connect';

  static List<HealthDataType> get _types => [
        HealthDataType.STEPS,
        HealthDataType.WORKOUT,
        // part of the workouts on iPhones
        if (_isAndroid) HealthDataType.TOTAL_CALORIES_BURNED,
      ];

  Future<void> _init() => _ready ??= _health.configure();

  /// Apple doesn't tell apps whether the user allowed it, so that counts as [HealthAccess.allowed].
  Future<HealthAccess> access() async {
    if (_isApple) return HealthAccess.allowed;
    if (!_isAndroid) return HealthAccess.unsupported;
    try {
      await _init();
      return switch (await _health.getHealthConnectSdkStatus()) {
        HealthConnectSdkStatus.sdkAvailable => await _mayReadAny() ? HealthAccess.allowed : HealthAccess.denied,
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired => HealthAccess.missing,
        _ => HealthAccess.unsupported,
      };
    } catch (error) {
      debugPrint('$name not available: $error');
      return HealthAccess.unsupported;
    }
  }

  Future<bool> _mayReadAny() async =>
      await _mayRead(HealthDataType.STEPS) || await _mayRead(HealthDataType.WORKOUT);

  Future<bool> _mayRead(HealthDataType type) async => await _health.hasPermissions([type]) ?? true;

  /// Asks the user for access, or to install Health Connect. Call this in response to a tap.
  Future<HealthAccess> requestAccess() async {
    final before = await access();
    if (kIsWeb || before == HealthAccess.unsupported) return before;
    try {
      await _init();
      if (before == HealthAccess.missing) {
        await _health.installHealthConnect();
        return before;
      }
      return await _health.requestAuthorization(_types) ? await access() : HealthAccess.denied;
    } catch (error) {
      debugPrint('No access to $name: $error');
      return HealthAccess.denied;
    }
  }

  /// Opens the place where the user can allow what they denied before.
  Future<void> openSettings() async {
    try {
      if (_isAndroid) await _channel.invokeMethod<void>('openSettings');
      if (_isApple) await launchUrl(Uri.parse('x-apple-health://'));
    } catch (error) {
      debugPrint('$name not opened: $error');
    }
  }

  /// The steps of each day from [first] up to now. Null when there are none or they can't be read.
  Future<Map<DateTime, int>?> steps(DateTime first) async {
    if (!_isAndroid && !_isApple || !await _mayRead(HealthDataType.STEPS)) return null;
    final now = DateTime.now(), steps = <DateTime, int>{};
    for (var day = first; day.isBefore(now);) {
      final next = DateTime(day.year, day.month, day.day + 1);
      // always the whole day: Samsung Health may save one entry for all of it, and Health Connect
      // only counts the part of an entry that is inside the time asked for
      final count = await _health.getTotalStepsInInterval(day, next);
      if (count > 0) steps[day] = count;
      day = next;
    }
    return steps.isEmpty ? null : steps;
  }

  /// The activities from [first] up to now. Null when there are none or they can't be read.
  Future<List<HealthSession>?> sessions(DateTime first) async {
    if (!_isAndroid && !_isApple || !await _mayRead(HealthDataType.WORKOUT)) return null;
    final points = await _health.getHealthDataFromTypes(
      types: const [HealthDataType.WORKOUT],
      startTime: first,
      endTime: DateTime.now(),
    );
    final sessions = <HealthSession>[];
    for (final point in points) {
      final value = point.value;
      if (value is! WorkoutHealthValue) continue;
      final (activity, otherName) = activityOf(value.workoutActivityType);
      sessions.add(HealthSession(
        id: point.uuid,
        start: point.dateFrom,
        end: point.dateTo,
        activity: activity,
        otherName: otherName,
        kcal: value.totalEnergyBurned,
        includesRest: _isAndroid,
        steps: value.totalSteps,
        app: await _appName(point.sourceName),
      ));
    }
    return sessions.isEmpty ? null : sessions;
  }

  /// Android only tells the id of the app, like com.sec.android.app.shealth.
  Future<String> _appName(String source) async {
    if (!_isAndroid) return source;
    return _appNames[source] ??= await _channel.invokeMethod<String>('appName', source) ?? name;
  }

  static const _activities = {
    'weights': [
      HealthWorkoutActivityType.STRENGTH_TRAINING,
      HealthWorkoutActivityType.WEIGHTLIFTING,
      HealthWorkoutActivityType.TRADITIONAL_STRENGTH_TRAINING,
      HealthWorkoutActivityType.FUNCTIONAL_STRENGTH_TRAINING,
    ],
    'body_weight': [HealthWorkoutActivityType.CALISTHENICS],
    'walking': [HealthWorkoutActivityType.WALKING, HealthWorkoutActivityType.WALKING_TREADMILL],
    'running': [HealthWorkoutActivityType.RUNNING, HealthWorkoutActivityType.RUNNING_TREADMILL],
    'cycling': [HealthWorkoutActivityType.BIKING],
    'swimming': [
      HealthWorkoutActivityType.SWIMMING,
      HealthWorkoutActivityType.SWIMMING_POOL,
      HealthWorkoutActivityType.SWIMMING_OPEN_WATER,
    ],
    'rowing': [HealthWorkoutActivityType.ROWING_MACHINE],
    'elliptical': [HealthWorkoutActivityType.ELLIPTICAL],
    'exercise_bike': [HealthWorkoutActivityType.BIKING_STATIONARY],
    'stairs': [HealthWorkoutActivityType.STAIR_CLIMBING, HealthWorkoutActivityType.STAIRS],
    'stair_machine': [HealthWorkoutActivityType.STAIR_CLIMBING_MACHINE],
    'rope': [HealthWorkoutActivityType.JUMP_ROPE],
    'hiit': [HealthWorkoutActivityType.HIGH_INTENSITY_INTERVAL_TRAINING],
    'dancing': [
      HealthWorkoutActivityType.DANCING,
      HealthWorkoutActivityType.CARDIO_DANCE,
      HealthWorkoutActivityType.SOCIAL_DANCE,
    ],
    'hiking': [HealthWorkoutActivityType.HIKING],
    'football': [HealthWorkoutActivityType.SOCCER],
    'basketball': [HealthWorkoutActivityType.BASKETBALL],
    'volleyball': [HealthWorkoutActivityType.VOLLEYBALL],
    'tennis': [HealthWorkoutActivityType.TENNIS],
    'badminton': [HealthWorkoutActivityType.BADMINTON],
    'table_tennis': [HealthWorkoutActivityType.TABLE_TENNIS],
    'boxing': [HealthWorkoutActivityType.BOXING],
    'martial_arts': [HealthWorkoutActivityType.MARTIAL_ARTS],
    'climbing': [HealthWorkoutActivityType.ROCK_CLIMBING, HealthWorkoutActivityType.CLIMBING],
    'ice_skating': [HealthWorkoutActivityType.ICE_SKATING],
    'skiing': [
      HealthWorkoutActivityType.SKIING,
      HealthWorkoutActivityType.DOWNHILL_SKIING,
      HealthWorkoutActivityType.SNOWBOARDING,
    ],
    'cross_country_skiing': [HealthWorkoutActivityType.CROSS_COUNTRY_SKIING],
    'yoga': [HealthWorkoutActivityType.YOGA],
    'pilates': [HealthWorkoutActivityType.PILATES],
  };

  /// What [type] is called in JimBro. The name is only there when the activity doesn't say it.
  @visibleForTesting
  static (Activity, String?) activityOf(HealthWorkoutActivityType type) {
    for (final MapEntry(key: id, value: types) in _activities.entries) {
      if (types.contains(type)) return (findActivity(id), null);
    }
    if (type == HealthWorkoutActivityType.OTHER) return (otherActivity, null);
    final name = type.name.replaceAll('_', ' ').toLowerCase();
    return (otherActivity, name[0].toUpperCase() + name.substring(1));
  }
}
