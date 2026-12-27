import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/menu.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

/// Bell of a card that opens the settings of the reminder that belongs to it.
CardAction reminderAction(
  BuildContext context,
  ReminderKind kind, {
  required ReminderSettings reminders,
  required Future<void> Function() onChanged,
}) {
  final isOn = switch (kind) {
    ReminderKind.weighIn => reminders.weighIn != null,
    ReminderKind.meal => reminders.meals,
    ReminderKind.burn => reminders.burn != null,
    ReminderKind.training => reminders.training != null,
  };
  return CardAction(
    icon: isOn ? Icons.notifications_active : Icons.notifications_none,
    tooltip: switch (kind) {
      ReminderKind.weighIn => 'Weigh-in reminder',
      ReminderKind.meal => 'Meal reminders',
      ReminderKind.burn => 'Reminder to burn calories',
      ReminderKind.training => 'Training reminder',
    },
    isOn: isOn,
    onTap: () async {
      await showSettingsDialog(context, title: 'Reminders', tiles: ReminderTiles(only: kind));
      await onChanged();
    },
  );
}

/// The settings for all reminders, or for [only] one of them.
class ReminderTiles extends StatefulWidget {
  final ReminderKind? only;

  const ReminderTiles({super.key, this.only});

  @override
  State<ReminderTiles> createState() => _ReminderTilesState();
}

class _ReminderTilesState extends State<ReminderTiles> {
  ReminderSettings _reminders = const ReminderSettings();
  bool _remindersBlocked = false;
  bool _remindersOnTime = true;
  List<MealTime> _meals = MealTime.recommended;
  bool _canBurn = true;
  bool _hasPlan = false;

  // notices when something was allowed in the system settings
  late final AppLifecycleListener _lifecycle;

  // minutes after midnight
  static const _defaultWeighIn = 8 * 60;
  static const _defaultBurn = 10 * 60;
  static const _defaultTraining = 17 * 60;

  @override
  void initState() {
    super.initState();
    _load();
    _lifecycle = AppLifecycleListener(onResume: _load);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final reminders = await StorageService.getReminders();
    final onTime = await Reminders.instance.areOnTime();
    final plan = await StorageService.getCaloriePlan();
    final trainingPlan = await StorageService.getTrainingPlan();
    if (!mounted) return;
    setState(() {
      _reminders = reminders;
      _remindersOnTime = onTime;
      _meals = plan.meals;
      _canBurn = plan.canBurn;
      _hasPlan = !trainingPlan.isEmpty;
    });
  }

  Future<void> _setReminders(ReminderSettings reminders) async {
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

  Future<void> _setWeighIn(int? minutes) => _setReminders(
      ReminderSettings(weighIn: minutes, meals: _reminders.meals, burn: _reminders.burn, training: _reminders.training));

  Future<void> _setMealReminders(bool on) => _setReminders(
      ReminderSettings(weighIn: _reminders.weighIn, meals: on, burn: _reminders.burn, training: _reminders.training));

  Future<void> _setBurn(int? minutes) => _setReminders(
      ReminderSettings(weighIn: _reminders.weighIn, meals: _reminders.meals, burn: minutes, training: _reminders.training));

  Future<void> _setTraining(int? minutes) => _setReminders(
      ReminderSettings(weighIn: _reminders.weighIn, meals: _reminders.meals, burn: _reminders.burn, training: minutes));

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

  bool _shows(ReminderKind kind) => widget.only == null || widget.only == kind;

  @override
  Widget build(BuildContext context) {
    final weighIn = _reminders.weighIn, burn = _reminders.burn, training = _reminders.training;
    return TileList([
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
      if (_shows(ReminderKind.weighIn)) ...[
        SwitchListTile(
          value: weighIn != null,
          onChanged: (on) => _setWeighIn(on ? _defaultWeighIn : null),
          title: const Text('Daily weigh-in'),
          secondary: const Icon(Icons.monitor_weight),
        ),
        if (weighIn != null) _buildTime('Weigh-in time', weighIn, _setWeighIn),
      ],
      if (_shows(ReminderKind.meal))
        SwitchListTile(
          value: _reminders.meals,
          onChanged: _setMealReminders,
          title: const Text('Meals'),
          subtitle: const Text('With how much to eat, and a dish that fits'),
          secondary: const Icon(Icons.restaurant),
        ),
      if (_shows(ReminderKind.meal) && _reminders.meals) ...[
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
          Builder(
            builder: (context) => ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Add meal'),
              onTap: () async {
                final kind = await openMenu(context, [
                  for (final kind in MealKind.values) PopupMenuItem(value: kind, child: Text(kind.label)),
                ]);
                if (kind != null) await _addMeal(kind);
              },
            ),
          ),
        if (!listEquals(_meals, MealTime.recommended))
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Use recommended times'),
            onTap: () => _setMeals(const []),
          ),
      ],
      if (_shows(ReminderKind.training) && _hasPlan) ...[
        SwitchListTile(
          value: training != null,
          onChanged: (on) => _setTraining(on ? _defaultTraining : null),
          title: const Text('Training'),
          subtitle: const Text('On the days of your training plan'),
          secondary: const Icon(Icons.fitness_center),
        ),
        if (training != null) _buildTime('Training time', training, _setTraining),
      ],
      // not for people who shouldn't make up for eating more
      if (_shows(ReminderKind.burn) && _canBurn) ...[
        SwitchListTile(
          value: burn != null,
          onChanged: (on) => _setBurn(on ? _defaultBurn : null),
          title: const Text('Burn calories'),
          subtitle: const Text('The day after you went over your calorie goal'),
          secondary: const Icon(Icons.local_fire_department),
        ),
        if (burn != null) _buildTime('Burn calories time', burn, _setBurn),
      ],
    ]);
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
