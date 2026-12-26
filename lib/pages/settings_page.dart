import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/theme/theme_provider.dart';
import 'package:jim_bro/widgets/glass.dart';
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

  @override
  void initState() {
    super.initState();
    _loadUnitPref();
  }

  Future<void> _loadUnitPref() async {
    final unit = await StorageService.getUnit();
    if (mounted) setState(() => _unit = unit);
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

  Future<void> _confirmAndClearPrefs() async {
    final confirm = await showGlassDialog<bool>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: const Text('Clear app data'),
        content: const Text('This permanently deletes all your workouts, templates, exercises, weights and settings. Continue?'),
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
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode();
    return GlassScaffold(
      appBar: glassAppBar(context, title: const Text('Settings')),
      body: Builder(
        builder: (context) => ListView(
          padding: glassPagePadding(context, maxWidth: 720),
          children: [
            _buildGroup('Preferences', [
              SwitchListTile(
                secondary: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
                title: const Text('Dark theme'),
                value: isDarkMode,
                onChanged: (value) {
                  Provider.of<ThemeProvider>(context, listen: false).toggleTheme(value);
                },
              ),
              // Unit preference UI
              SwitchListTile(
                value: _unit == WeightUnit.lb,
                onChanged: (v) => _setUnit(v ? WeightUnit.lb : WeightUnit.kg),
                title: Text('Use pounds (${WeightUnit.lb.label})'),
                subtitle: Text('Show and enter weights in ${WeightUnit.lb.label} instead of ${WeightUnit.kg.label}'),
                secondary: const Icon(Icons.swap_vert),
              ),
            ]),
            const SizedBox(height: 20),
            _buildGroup('Data', [
              ListTile(
                leading: const Icon(Icons.flag),
                title: const Text('Edit weight details'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _openWeightEdit,
              ),
              ListTile(
                leading: Icon(Icons.delete_forever, color: context.palette.red),
                title: Text('Clear app data', style: TextStyle(color: context.palette.red)),
                onTap: _processing ? null : _confirmAndClearPrefs,
              ),
            ]),
            if (_processing) ...[
              const SizedBox(height: 12),
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGroup(String label, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(left: 8, bottom: 8), child: Eyebrow(label)),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const Divider(indent: 16, endIndent: 16),
                tiles[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
