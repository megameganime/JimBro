import 'package:flutter/widgets.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/health_data.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/reminders.dart';

/// Keeps a copy of the steps and activities other apps recorded, once the user turned that on.
/// Tells its listeners when something in it changed.
class HealthSync extends ChangeNotifier {
  /// The one used by the whole app.
  static HealthSync instance = HealthSync(HealthApps());

  final HealthApps apps;

  HealthSync(this.apps);

  Future<void>? _lastUpdate;

  /// Health Connect has nothing from more than 30 days before it was allowed.
  static const _allDays = 30;

  /// Reads what is new now, and each time the user comes back to the app.
  Future<void> start() {
    AppLifecycleListener(onResume: update);
    return update(days: _allDays);
  }

  /// Asks the user for access. Nothing is turned on unless they allow it.
  Future<HealthAccess> turnOn() async {
    final access = await apps.requestAccess();
    if (access == HealthAccess.allowed) {
      await StorageService.setHealthApps(true);
      await update(days: _allDays);
    }
    return access;
  }

  /// What was read so far stays.
  Future<void> turnOff() => StorageService.setHealthApps(false);

  /// Reads at least the last [days] again, because watches and other apps can be days late.
  Future<void> update({int days = 7}) {
    // one after the other, so an older answer never replaces a newer one
    final previous = _lastUpdate;
    return _lastUpdate = () async {
      if (previous != null) await previous;
      await _read(days);
    }();
  }

  Future<void> _read(int days) async {
    try {
      if (!await StorageService.getHealthApps()) return;
      final now = DateTime.now(), last = await StorageService.getLastHealthDay();
      var first = DateTime(now.year, now.month, now.day - (last == null ? _allDays : days));
      if (last != null && last.isBefore(first)) first = last;
      final sessions = await apps.sessions(first);
      final changed = await StorageService.saveHealthData(
        steps: await apps.steps(first),
        sessions: sessions == null ? null : withoutDuplicates(sessions),
      );
      if (!changed) return;
      notifyListeners();
      await Reminders.instance.update();
    } catch (error) {
      // the app works without them
      debugPrint('Steps and activities not read: $error');
    }
  }
}
