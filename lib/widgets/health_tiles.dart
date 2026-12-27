import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

/// The settings for reading what other apps recorded.
class HealthTiles extends StatefulWidget {
  const HealthTiles({super.key});

  @override
  State<HealthTiles> createState() => _HealthTilesState();
}

class _HealthTilesState extends State<HealthTiles> {
  HealthAccess _access = HealthAccess.allowed;
  bool _isOn = false;
  bool _asked = false;
  bool _isEmpty = false;

  // notices when something was allowed in the system settings
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _load();
    _lifecycle = AppLifecycleListener(onResume: _load);
    HealthSync.instance.addListener(_load);
  }

  @override
  void dispose() {
    HealthSync.instance.removeListener(_load);
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final access = await HealthSync.instance.apps.access();
    final isOn = await StorageService.getHealthApps();
    final isEmpty = await StorageService.getLastHealthDay() == null;
    if (!mounted) return;
    setState(() {
      _access = access;
      _isOn = isOn;
      _isEmpty = isEmpty;
    });
  }

  Future<void> _set(bool on) async {
    on ? await HealthSync.instance.turnOn() : await HealthSync.instance.turnOff();
    _asked = on;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final apps = HealthSync.instance.apps, red = context.palette.red;
    final isApple = apps.name == 'Apple Health';
    const inHealthApp = 'the Health app under Sharing > Apps';
    return TileList([
      SwitchListTile(
        value: _isOn,
        onChanged: _set,
        title: Text(apps.name),
        subtitle: Text(
          isApple
              ? 'Steps and activities from your iPhone, watch and other apps'
              : 'Steps and activities from Samsung Health and other apps',
        ),
        secondary: tileIcon(context, Icons.directions_walk),
      ),
      if ((_isOn || _asked) && _access == HealthAccess.missing)
        ListTile(
          leading: tileIcon(context, Icons.download, color: red),
          title: Text(
            '${apps.name} has to be installed or updated first.',
            style: TextStyle(fontSize: 14, color: red),
          ),
        )
      else if ((_isOn || _asked) && _access == HealthAccess.denied)
        ListTile(
          leading: tileIcon(context, Icons.block, color: red),
          title: Text(
            'JimBro may not read them yet. Allow it in ${isApple ? inHealthApp : 'Health Connect under App permissions'}.',
            style: TextStyle(fontSize: 14, color: red),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: apps.openSettings,
        )
      else if (_isOn && _isEmpty)
        ListTile(
          leading: tileIcon(context, Icons.info_outline),
          title: Text(
            isApple
                ? 'Nothing found yet. Allow it in $inHealthApp.'
                : 'Nothing found yet. In Samsung Health, allow it under Settings > Health Connect.',
            style: const TextStyle(fontSize: 14),
          ),
        ),
    ]);
  }
}
