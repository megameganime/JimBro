import 'package:flutter/widgets.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/health_data.dart';
import 'package:jim_bro/models/health_feature.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/reminders.dart';

/// Keeps a copy of what other apps recorded, and gives them what the user logs, once that is turned
/// on.
/// Tells its listeners when something in it changed.
class HealthSync extends ChangeNotifier {
  /// The one used by the whole app.
  static HealthSync instance = HealthSync(HealthApps());

  final HealthApps apps;

  HealthSync(this.apps);

  Future<void>? _lastJob;
  AppLifecycleListener? _listener;

  /// Health Connect has nothing from more than 30 days before it was allowed.
  static const _allDays = 30;

  /// Reads what is new now, and each time the user comes back to the app. What they logged is
  /// shared when they leave it, so it's there in the app they open next.
  Future<void> start() {
    _listener ??= AppLifecycleListener(onResume: update, onHide: share);
    return update(days: _allDays);
  }

  /// Asks the user for access. Nothing is turned on unless they allow it.
  Future<HealthAccess> turnOn([HealthFeature feature = HealthFeature.activities]) async {
    final access = await apps.requestAccess(feature);
    if (access == HealthAccess.allowed) {
      await StorageService.setHealthFeature(feature, true);
      await update(days: _allDays);
    }
    return access;
  }

  /// What was read and shared so far stays.
  Future<void> turnOff([HealthFeature feature = HealthFeature.activities]) =>
      StorageService.setHealthFeature(feature, false);

  /// Reads at least the last [days] again, because watches and other apps can be days late.
  Future<void> update({int days = 7}) => _run(() async {
        await _read(days);
        await _share();
      });

  /// Shares what the user logged.
  Future<void> share() => _run(_share);

  /// One after the other, so an older answer never replaces a newer one.
  Future<void> _run(Future<void> Function() job) {
    final previous = _lastJob;
    return _lastJob = () async {
      if (previous != null) await previous;
      await job();
    }();
  }

  Future<void> _read(int days) async {
    final hasActivities = await _tryTo('Steps and activities not read', () => _readActivities(days));
    final hasWeights = await _tryTo('Weights not read', _readScale);
    if (!hasActivities && !hasWeights) return;
    notifyListeners();
    await Reminders.instance.update();
  }

  /// The app works without other apps. Returns whether [job] changed anything.
  static Future<bool> _tryTo(String problem, Future<bool> Function() job) async {
    try {
      return await job();
    } catch (error) {
      debugPrint('$problem: $error');
      return false;
    }
  }

  Future<bool> _readActivities(int days) async {
      if (!await StorageService.getHealthApps()) return false;
      final now = DateTime.now(), last = await StorageService.getLastHealthDay();
      var first = DateTime(now.year, now.month, now.day - (last == null ? _allDays : days));
      if (last != null && last.isBefore(first)) first = last;
      final sessions = await apps.sessions(first);
      return StorageService.saveHealthData(
        steps: await apps.steps(first),
        sessions: sessions == null ? null : withoutDuplicates(sessions),
      );
  }

  Future<bool> _readScale() async {
    if (!await StorageService.isHealthOn(HealthFeature.weight)) return false;
    final now = DateTime.now(), first = DateTime(now.year, now.month, now.day - _allDays);
    var changed = false;
    for (final kind in ScaleValue.values) {
      final readings = await apps.scaleReadings(kind, first);
      if (readings != null) changed = await StorageService.saveScaleReadings(kind, firstOfDays(kind, readings)) || changed;
    }
    return changed;
  }

  Future<void> _share() async {
    for (final feature in HealthFeature.values.where((feature) => feature.isShared)) {
      await _tryTo('Not shared', () async {
        if (!await StorageService.isHealthOn(feature) || await apps.access(feature) != HealthAccess.allowed) return false;
        final (:records, :gone) = await StorageService.getRecordsToShare(feature);
        final shared = await StorageService.getSharedRecords(feature);
        for (final item in gone) {
          await apps.remove(feature, item, shared[item]!.recordId);
          await StorageService.deleteSharedRecord(feature, item);
        }
        for (final record in records) {
          final before = shared[record.item];
          if (before?.content == record.content) continue;
          if (before != null) {
            await apps.remove(feature, record.item, before.recordId);
            await StorageService.deleteSharedRecord(feature, record.item);
          }
          final id = await apps.write(feature, record);
          if (id != null) await StorageService.saveSharedRecord(feature, record, id);
        }
        return true;
      });
    }
  }
}
