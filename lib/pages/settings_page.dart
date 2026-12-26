import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/weigh_in_reminder.dart';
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

  // minutes after midnight, null when the reminder is off
  int? _reminder;
  bool _reminderBlocked = false;
  bool _aiFeatures = true;

  static const _defaultReminder = 8 * 60;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final unit = await StorageService.getUnit();
    final reminder = await StorageService.getReminderMinutes();
    final aiFeatures = await StorageService.getAiFeatures();
    if (!mounted) return;
    setState(() {
      _unit = unit;
      _reminder = reminder;
      _aiFeatures = aiFeatures;
    });
  }

  Future<void> _setReminder(int? minutes) async {
    final reminder = WeighInReminder.instance;
    var allowed = true;
    if (minutes == null) {
      await reminder.turnOff();
    } else {
      allowed = await reminder.turnOn(minutes);
    }
    if (!mounted) return;
    setState(() {
      _reminderBlocked = !allowed;
      if (allowed) _reminder = minutes;
    });
  }

  Future<void> _pickReminderTime() async {
    final current = _reminder ?? _defaultReminder;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
      builder: (context, child) => _FitTimePicker(child: child!),
    );
    if (picked != null) await _setReminder(picked.hour * 60 + picked.minute);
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

  Future<void> _confirmAndClearPrefs() async {
    final confirm = await showGlassDialog<bool>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: const Text('Clear app data'),
        content: const Text('This permanently deletes all your workouts, templates, exercises, weights, calories, body details and settings. Continue?'),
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
      await WeighInReminder.instance.turnOff();
      if (!mounted) return;
      await _load();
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
                subtitle: Text('Also shows body measurements in inches (${LengthUnit.matching(WeightUnit.lb).label})'),
                secondary: const Icon(Icons.swap_vert),
              ),
              SwitchListTile(
                value: _aiFeatures,
                onChanged: _setAiFeatures,
                title: const Text('AI features'),
                subtitle: const Text('There are none yet. Turn this off to keep future ones hidden.'),
                secondary: const Icon(Icons.auto_awesome),
              ),
            ]),
            const SizedBox(height: 20),
            _buildGroup('Reminder', [
              SwitchListTile(
                value: _reminder != null,
                onChanged: (on) => _setReminder(on ? _defaultReminder : null),
                title: const Text('Daily weigh-in'),
                subtitle: _reminderBlocked
                    ? Text(
                        'Notifications are blocked. Allow them for JimBro in your device or browser settings.',
                        style: TextStyle(color: context.palette.red),
                      )
                    : WeighInReminder.instance.worksWhenClosed
                        ? null
                        : const Text('Only arrives while JimBro is open on this device.'),
                secondary: const Icon(Icons.notifications),
              ),
              if (_reminder case final minutes?)
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: const Text('Time'),
                  trailing: Text(
                    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context),
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: context.palette.ink),
                  ),
                  onTap: _pickReminderTime,
                ),
            ]),
            const SizedBox(height: 20),
            _buildGroup('Data', [
              ListTile(
                leading: const Icon(Icons.accessibility_new),
                title: const Text('Body details'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).pushNamed('/stats'),
              ),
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

/// Scales the time picker down on screens that are too small for it, where it would be cut off.
class _FitTimePicker extends StatelessWidget {
  final Widget child;

  const _FitTimePicker({required this.child});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final needed = media.orientation == Orientation.portrait ? const Size(344, 524) : const Size(560, 396);
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = min(1.0, min(constraints.maxWidth / needed.width, constraints.maxHeight / needed.height));
        return FittedBox(
          child: SizedBox.fromSize(
            size: constraints.biggest / scale,
            child: MediaQuery(
              data: media.copyWith(size: media.size / scale, viewInsets: media.viewInsets / scale),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
