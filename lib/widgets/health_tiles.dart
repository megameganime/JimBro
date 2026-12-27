import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/health_feature.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

/// The settings for reading what other apps recorded, and for sharing with them.
class HealthTiles extends StatefulWidget {
  const HealthTiles({super.key});

  @override
  State<HealthTiles> createState() => _HealthTilesState();
}

class _HealthTilesState extends State<HealthTiles> {
  var _access = <HealthFeature, HealthAccess>{};
  var _on = <HealthFeature>{};
  final _asked = <HealthFeature>{};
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
    final access = {
      for (final feature in HealthFeature.values) feature: await HealthSync.instance.apps.access(feature),
    };
    final on = {
      for (final feature in HealthFeature.values)
        if (await StorageService.isHealthOn(feature)) feature,
    };
    final isEmpty = await StorageService.getLastHealthDay() == null;
    if (!mounted) return;
    setState(() {
      _access = access;
      _on = on;
      _isEmpty = isEmpty;
    });
  }

  Future<void> _set(HealthFeature feature, bool on) async {
    on ? await HealthSync.instance.turnOn(feature) : await HealthSync.instance.turnOff(feature);
    on ? _asked.add(feature) : _asked.remove(feature);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final apps = HealthSync.instance.apps, isApple = apps.name == 'Apple Health';
    final isMissing = _access.values.contains(HealthAccess.missing) && (_on.isNotEmpty || _asked.isNotEmpty);
    return TileList([
      for (final feature in HealthFeature.values) ...[
        _buildSwitch(feature, apps.name),
        if (feature == HealthFeature.activities && isMissing)
          ListTile(
            leading: tileIcon(context, Icons.download, color: context.palette.red),
            title: Text(
              '${apps.name} has to be installed or updated first.',
              style: TextStyle(fontSize: 14, color: context.palette.red),
            ),
          )
        else if ((_on.contains(feature) || _asked.contains(feature)) && _access[feature] == HealthAccess.denied)
          _buildDenied(feature, isApple)
        else if (feature == HealthFeature.activities && _on.contains(feature) && _isEmpty)
          ListTile(
            leading: tileIcon(context, Icons.info_outline),
            title: Text(
              isApple
                  ? 'Nothing found yet. Allow it in $_inHealthApp.'
                  : 'Nothing found yet. In Samsung Health, allow it under Settings > Health Connect.',
              style: const TextStyle(fontSize: 14),
            ),
          ),
      ],
    ]);
  }

  static const _inHealthApp = 'the Health app under Sharing > Apps';

  Widget _buildSwitch(HealthFeature feature, String name) {
    final (title, subtitle, icon) = switch (feature) {
      HealthFeature.activities => (
          name,
          name == 'Apple Health'
              ? 'Steps and activities from your iPhone, watch and other apps'
              : 'Steps and activities from Samsung Health and other apps',
          Icons.directions_walk,
        ),
      HealthFeature.weight => ('Smart scale', 'Weight and body fat from other apps', Icons.monitor_weight),
      HealthFeature.shareWorkouts => ('Share workouts', 'Time and calories, when you log while training', Icons.fitness_center),
      HealthFeature.shareWeights => ('Share weight', 'What you type in', Icons.upload),
    };
    return SwitchListTile(
      value: _on.contains(feature),
      onChanged: (on) => _set(feature, on),
      title: Text(title),
      subtitle: Text(subtitle),
      secondary: tileIcon(context, icon),
    );
  }

  Widget _buildDenied(HealthFeature feature, bool isApple) {
    final red = context.palette.red;
    return ListTile(
      leading: tileIcon(context, Icons.block, color: red),
      title: Text(
        'JimBro may not ${feature.isShared ? 'share' : 'read'} ${feature == HealthFeature.shareWeights ? 'it' : 'them'} yet. '
        'Allow it in ${isApple ? _inHealthApp : 'Health Connect under App permissions'}.',
        style: TextStyle(fontSize: 14, color: red),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: HealthSync.instance.apps.openSettings,
    );
  }
}
