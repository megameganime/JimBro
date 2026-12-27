import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/theme/theme_provider.dart';
import 'package:jim_bro/widgets/backup_tiles.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/health_tiles.dart';
import 'package:jim_bro/widgets/reminder_tiles.dart';
import 'package:jim_bro/widgets/update_tile.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {

  const SettingsPage({
    super.key,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _processing = false;

  // unit preference local state
  WeightUnit _unit = WeightUnit.kg;

  bool _aiFeatures = true;
  bool _hasHealthApps = false;

  // changes when everything was cleared, so the reminders and other apps are read again
  int _clears = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final unit = await StorageService.getUnit();
    final aiFeatures = await StorageService.getAiFeatures();
    final hasHealthApps = await HealthSync.instance.apps.access() != HealthAccess.unsupported;
    if (!mounted) return;
    setState(() {
      _unit = unit;
      _aiFeatures = aiFeatures;
      _hasHealthApps = hasHealthApps;
    });
  }

  Future<void> _setAiFeatures(bool enabled) async {
    await StorageService.setAiFeatures(enabled);
    if (mounted) setState(() => _aiFeatures = enabled);
  }

  Future<void> _setUnit(WeightUnit unit) async {
    await StorageService.setUnit(unit);

    if (!mounted) return;

    setState(() => _unit = unit);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Units set to ${unit.label}'),
      ),
    );
  }

  /// Shows the settings of a backup that was restored.
  Future<void> _reload() async {
    await Provider.of<ThemeProvider>(context, listen: false).load();
    await Reminders.instance.update();
    if (!mounted) return;
    setState(() => _clears++);
    await _load();
  }

  Future<void> _confirmAndClearPrefs() async {
    final confirm = await showGlassDialog<bool>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: const Text('Clear app data'),
        content: const Text('This permanently deletes all your workouts, templates, exercises, activities, steps, weights, foods, body details, photos and settings. Continue?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Clear')),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _processing = true);
    try {
      await StorageService.clearAll();
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('App data cleared.')),
      );
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to clear data: $err')),
      );
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  void _openWeightEdit() {
    Navigator.of(context).pushNamed('/weight-edit');
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;
    return GlassScaffold(
      appBar: glassAppBar(context, title: const Text('Settings')),
      body: Builder(
        builder: (context) => SingleChildScrollView(
          padding: glassPagePadding(context, maxWidth: 720),
          child: Column(
            children: [
              _buildGroup('Preferences', TileList([
                SwitchListTile(
                  secondary: tileIcon(context, isDarkMode ? Icons.dark_mode : Icons.light_mode),
                  title: const Text('Dark theme'),
                  value: isDarkMode,
                  onChanged: (value) {
                    Provider.of<ThemeProvider>(context, listen: false).toggleTheme(value);
                  },
                ),
                SwitchListTile(
                  secondary: tileIcon(context, Icons.contrast),
                  title: const Text('Solid cards'),
                  subtitle: const Text('Easier to read, and faster on older devices'),
                  value: context.palette.solid,
                  onChanged: Provider.of<ThemeProvider>(context, listen: false).setSolidCards,
                ),
                // Unit preference UI
                SwitchListTile(
                  value: _unit == WeightUnit.lb,
                  onChanged: (v) => _setUnit(v ? WeightUnit.lb : WeightUnit.kg),
                  title: Text('Use pounds (${WeightUnit.lb.label})'),
                  subtitle: Text('Also shows body measurements in inches (${LengthUnit.matching(WeightUnit.lb).label})'),
                  secondary: tileIcon(context, Icons.swap_vert),
                ),
                SwitchListTile(
                  value: _aiFeatures,
                  onChanged: _setAiFeatures,
                  title: const Text('AI features'),
                  subtitle: const Text('There are none yet. Turn this off to keep future ones hidden.'),
                  secondary: tileIcon(context, Icons.auto_awesome),
                ),
              ])),
              const SizedBox(height: 20),
              _buildGroup('Reminders', ReminderTiles(key: ValueKey(_clears))),
              const SizedBox(height: 20),
              if (_hasHealthApps) ...[
                _buildGroup('Other apps', HealthTiles(key: ValueKey(_clears))),
                const SizedBox(height: 20),
              ],
              _buildGroup('Data', TileList([
                ListTile(
                  leading: tileIcon(context, Icons.accessibility_new),
                  title: const Text('Body details'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).pushNamed('/stats'),
                ),
                ListTile(
                  leading: tileIcon(context, Icons.flag),
                  title: const Text('Edit weight details'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _openWeightEdit,
                ),
                ListTile(
                  leading: tileIcon(context, Icons.restaurant),
                  title: const Text('Food choices'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).pushNamed('/food-choices'),
                ),
                ListTile(
                  leading: tileIcon(context, Icons.delete_forever, color: context.palette.red),
                  title: Text('Clear app data', style: TextStyle(color: context.palette.red)),
                  onTap: _processing ? null : _confirmAndClearPrefs,
                ),
              ])),
              const SizedBox(height: 20),
              _buildGroup('Backup', BackupTiles(key: ValueKey('backup $_clears'), onRestored: _reload)),
              const SizedBox(height: 20),
              _buildGroup('App', const TileList([UpdateTile()])),
              if (_processing) ...[
                const SizedBox(height: 12),
                const Center(child: CircularProgressIndicator()),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGroup(String label, Widget tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // screen readers read the title and each setting on their own
        Semantics(
          container: true,
          header: true,
          child: Padding(padding: const EdgeInsets.only(left: 8, bottom: 8), child: Eyebrow(label, onBackdrop: true)),
        ),
        GlassCard(padding: const EdgeInsets.symmetric(vertical: 6), child: tiles),
      ],
    );
  }
}
