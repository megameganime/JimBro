import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/theme/theme_provider.dart';
import 'package:jim_bro/widgets/glass.dart';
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

  ReminderSettings _reminders = const ReminderSettings();
  bool _remindersBlocked = false;
  bool _remindersOnTime = true;
  List<MealTime> _meals = MealTime.recommended;
  bool _canBurn = true;
  bool _aiFeatures = true;

  HealthAccess _healthAccess = HealthAccess.unsupported;
  bool _healthOn = false;
  bool _healthAsked = false;
  bool _healthIsEmpty = false;

  // notices when something was allowed in the system settings
  late final _lifecycle = AppLifecycleListener(onResume: _load);

  // minutes after midnight
  static const _defaultWeighIn = 8 * 60;
  static const _defaultBurn = 10 * 60;

  @override
  void initState() {
    super.initState();
    _load();
    _lifecycle;
    HealthSync.instance.addListener(_load);
  }

  @override
  void dispose() {
    HealthSync.instance.removeListener(_load);
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final unit = await StorageService.getUnit();
    final reminders = await StorageService.getReminders();
    final onTime = await Reminders.instance.areOnTime();
    final plan = await StorageService.getCaloriePlan();
    final aiFeatures = await StorageService.getAiFeatures();
    final healthAccess = await HealthSync.instance.apps.access();
    final healthOn = await StorageService.getHealthApps();
    final healthIsEmpty = await StorageService.getLastHealthDay() == null;
    if (!mounted) return;
    setState(() {
      _unit = unit;
      _reminders = reminders;
      _remindersOnTime = onTime;
      _meals = plan.meals;
      _canBurn = plan.canBurn;
      _aiFeatures = aiFeatures;
      _healthAccess = healthAccess;
      _healthOn = healthOn;
      _healthIsEmpty = healthIsEmpty;
    });
  }

  Future<void> _setHealth(bool on) async {
    on ? await HealthSync.instance.turnOn() : await HealthSync.instance.turnOff();
    _healthAsked = on;
    await _load();
  }

  Future<void> _setReminders({required int? weighIn, required bool meals, required int? burn}) async {
    final reminders = ReminderSettings(weighIn: weighIn, meals: meals, burn: burn);
    final allowed = await Reminders.instance.save(reminders);
    if (!mounted) return;
    setState(() {
      _remindersBlocked = !allowed;
      if (allowed) _reminders = reminders;
    });
  }

  Future<void> _allowOnTime() async {
    await Reminders.instance.requestOnTime();
    final onTime = await Reminders.instance.areOnTime();
    if (mounted) setState(() => _remindersOnTime = onTime);
  }

  Future<void> _setWeighIn(int? minutes) =>
      _setReminders(weighIn: minutes, meals: _reminders.meals, burn: _reminders.burn);

  Future<void> _setMealReminders(bool on) =>
      _setReminders(weighIn: _reminders.weighIn, meals: on, burn: _reminders.burn);

  Future<void> _setBurn(int? minutes) =>
      _setReminders(weighIn: _reminders.weighIn, meals: _reminders.meals, burn: minutes);

  /// Saves the meal schedule. An empty one stands for the recommended times.
  Future<void> _setMeals(List<MealTime> meals) async {
    await StorageService.saveMealTimes(meals);
    await Reminders.instance.update();
    final saved = await StorageService.getMealTimes();
    if (mounted) setState(() => _meals = saved);
  }

  Future<void> _moveMeal(int index) async {
    final meal = _meals[index];
    final minutes = await _pickTime(meal.minutes);
    if (minutes != null) await _setMeals([..._meals]..[index] = MealTime(meal.kind, minutes));
  }

  Future<void> _addMeal(MealKind kind) async {
    final minutes = await _pickTime(MealTime.recommended.firstWhere((meal) => meal.kind == kind).minutes);
    if (minutes != null) await _setMeals([..._meals, MealTime(kind, minutes)]);
  }

  /// Asks for a time of day, in minutes after midnight.
  Future<int?> _pickTime(int current) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
      builder: (context, child) => _FitTimePicker(child: child!),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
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
        content: const Text('This permanently deletes all your workouts, templates, exercises, activities, steps, weights, calories, body details and settings. Continue?'),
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
      await Reminders.instance.update();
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
            _buildGroup('Reminders', _buildReminders()),
            const SizedBox(height: 20),
            if (_healthAccess != HealthAccess.unsupported) ...[
              _buildGroup('Other apps', _buildHealth()),
              const SizedBox(height: 20),
            ],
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
            const SizedBox(height: 20),
            _buildGroup('App', const [UpdateTile()]),
            if (_processing) ...[
              const SizedBox(height: 12),
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildHealth() {
    final apps = HealthSync.instance.apps, red = context.palette.red;
    final isApple = apps.name == 'Apple Health';
    const inHealthApp = 'the Health app under Sharing > Apps';
    return [
      SwitchListTile(
        value: _healthOn,
        onChanged: _setHealth,
        title: Text(apps.name),
        subtitle: Text(
          isApple
              ? 'Steps and activities from your iPhone, watch and other apps'
              : 'Steps and activities from Samsung Health and other apps',
        ),
        secondary: const Icon(Icons.directions_walk),
      ),
      if ((_healthOn || _healthAsked) && _healthAccess == HealthAccess.missing)
        ListTile(
          leading: Icon(Icons.download, color: red),
          title: Text(
            '${apps.name} has to be installed or updated first.',
            style: TextStyle(fontSize: 14, color: red),
          ),
        )
      else if ((_healthOn || _healthAsked) && _healthAccess == HealthAccess.denied)
        ListTile(
          leading: Icon(Icons.block, color: red),
          title: Text(
            'JimBro may not read them yet. Allow it in ${isApple ? inHealthApp : 'Health Connect under App permissions'}.',
            style: TextStyle(fontSize: 14, color: red),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: apps.openSettings,
        )
      else if (_healthOn && _healthIsEmpty)
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(
            isApple
                ? 'Nothing found yet. Allow it in $inHealthApp.'
                : 'Nothing found yet. In Samsung Health, allow it under Settings > Health Connect.',
            style: const TextStyle(fontSize: 14),
          ),
        ),
    ];
  }

  List<Widget> _buildReminders() {
    final weighIn = _reminders.weighIn, burn = _reminders.burn;
    return [
      if (_remindersBlocked)
        ListTile(
          leading: Icon(Icons.notifications_off, color: context.palette.red),
          title: Text(
            'Notifications are blocked. Allow them for JimBro in your device or browser settings.',
            style: TextStyle(fontSize: 14, color: context.palette.red),
          ),
        )
      else if (!Reminders.instance.worksWhenClosed)
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('Reminders only arrive while JimBro is open on this device.', style: TextStyle(fontSize: 14)),
        )
      else if (!_remindersOnTime && !_reminders.isEmpty)
        ListTile(
          leading: const Icon(Icons.alarm_on),
          title: const Text('Remind me on time'),
          subtitle: const Text('Android can be up to an hour late unless you allow this'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _allowOnTime,
        ),
      SwitchListTile(
        value: weighIn != null,
        onChanged: (on) => _setWeighIn(on ? _defaultWeighIn : null),
        title: const Text('Daily weigh-in'),
        secondary: const Icon(Icons.monitor_weight),
      ),
      if (weighIn != null) _buildTime('Weigh-in time', weighIn, _setWeighIn),
      SwitchListTile(
        value: _reminders.meals,
        onChanged: _setMealReminders,
        title: const Text('Meals'),
        subtitle: const Text('With how much to eat, and a dish that fits'),
        secondary: const Icon(Icons.restaurant),
      ),
      if (_reminders.meals) ...[
        for (final (i, meal) in _meals.indexed)
          ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(meal.kind.label),
            subtitle: Text(_formatTime(meal.minutes)),
            trailing: _meals.length == 1
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Remove ${meal.kind.label.toLowerCase()} at ${_formatTime(meal.minutes)}',
                    onPressed: () => _setMeals([..._meals]..removeAt(i)),
                  ),
            onTap: () => _moveMeal(i),
          ),
        if (_meals.length < MealTime.maxPerDay)
          PopupMenuButton<MealKind>(
            tooltip: '',
            onSelected: _addMeal,
            itemBuilder: (context) => [
              for (final kind in MealKind.values) PopupMenuItem(value: kind, child: Text(kind.label)),
            ],
            child: const ListTile(leading: Icon(Icons.add), title: Text('Add meal')),
          ),
        if (!listEquals(_meals, MealTime.recommended))
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Use recommended times'),
            onTap: () => _setMeals(const []),
          ),
      ],
      // not for people who shouldn't make up for eating more
      if (_canBurn) ...[
        SwitchListTile(
          value: burn != null,
          onChanged: (on) => _setBurn(on ? _defaultBurn : null),
          title: const Text('Burn calories'),
          subtitle: const Text('The day after you went over your calorie goal'),
          secondary: const Icon(Icons.local_fire_department),
        ),
        if (burn != null) _buildTime('Burn calories time', burn, _setBurn),
      ],
    ];
  }

  String _formatTime(int minutes) => TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);

  Widget _buildTime(String tooltip, int minutes, Future<void> Function(int) onChanged) {
    return Tooltip(
      message: tooltip,
      child: ListTile(
        leading: const Icon(Icons.schedule),
        title: const Text('Time'),
        trailing: Text(
          _formatTime(minutes),
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: context.palette.ink),
        ),
        onTap: () async {
          final picked = await _pickTime(minutes);
          if (picked != null) await onChanged(picked);
        },
      ),
    );
  }

  Widget _buildGroup(String label, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // screen readers read the title and each setting on their own
        Semantics(
          container: true,
          header: true,
          child: Padding(padding: const EdgeInsets.only(left: 8, bottom: 8), child: Eyebrow(label)),
        ),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const Divider(indent: 16, endIndent: 16),
                Semantics(container: true, child: tiles[i]),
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
