import 'package:flutter/material.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/logic/burn_rate.dart';
import 'package:jim_bro/logic/calorie_stats.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/suggest_field.dart';

enum ActivityChange { saved, deleted }

/// Lets the user log something they did, or change [entry]. [earlier] is what was logged so far,
/// for suggestions. Returns null when nothing was changed.
Future<ActivityChange?> showActivityForm(
  BuildContext context, {
  required BurnRate burnRate,
  required LengthUnit unit,
  required List<ActivityEntry> earlier,
  ActivityEntry? entry,
}) =>
    showGlassDialog<ActivityChange>(
      context: context,
      barrierDismissible: false, // a stray tap outside must not discard typed values
      builder: (_) => _ActivityForm(burnRate: burnRate, unit: unit, earlier: earlier, entry: entry),
    );

/// Lets the user add something they do every week, or change [entry]. Returns null when nothing
/// was changed.
Future<ActivityChange?> showTrainingForm(
  BuildContext context, {
  required BodyAnalysis analysis,
  required LengthUnit unit,
  TrainingEntry? entry,
}) =>
    showGlassDialog<ActivityChange>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _TrainingForm(analysis: analysis, unit: unit, entry: entry),
    );

class _ActivityForm extends StatefulWidget {
  final BurnRate burnRate;
  final LengthUnit unit;
  final List<ActivityEntry> earlier;
  final ActivityEntry? entry;

  const _ActivityForm({required this.burnRate, required this.unit, required this.earlier, required this.entry});

  @override
  State<_ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends State<_ActivityForm> {
  // by the user, newest first, without the workouts
  late final _logged =
      widget.earlier.reversed.where((entry) => entry.id != null && entry.workoutId == null).toList();

  late DateTime _day = widget.entry?.day ?? DateTime.now();
  late Activity _activity = widget.entry?.activity ?? _logged.firstOrNull?.activity ?? running;
  late Effort? _effort = widget.entry == null ? _lastEffort(_activity) : widget.entry!.effort;
  late final _name = TextEditingController(text: widget.entry?.otherName);
  late final _minutes = TextEditingController(text: '${widget.entry?.minutes ?? ''}');
  late final _kcal = TextEditingController(text: widget.entry?.isMeasured ?? false ? '${widget.entry!.kcal}' : '');
  String? _minutesError;
  String? _kcalError;

  bool get _isWorkout => widget.entry?.workoutId != null;

  /// Whether another app recorded it.
  bool get _isRecorded => widget.entry?.healthId != null;

  Effort? _lastEffort(Activity activity) =>
      _logged.where((entry) => entry.activity == activity).firstOrNull?.effort ?? activity.usual;

  @override
  void dispose() {
    _name.dispose();
    _minutes.dispose();
    _kcal.dispose();
    super.dispose();
  }

  /// The other activities say themselves what they are.
  String? get _otherName {
    final name = _name.text.trim();
    return _activity != otherActivity || name.isEmpty ? null : name;
  }

  String? get _estimate {
    final minutes = _parseMinutes(_minutes.text), effort = _effort;
    final kcal = minutes == null || effort == null ? null : widget.burnRate.kcal(effort, minutes, _day);
    return kcal == null ? null : 'About ${kcal.round()}';
  }

  Future<void> _save() async {
    final minutes = _parseMinutes(_minutes.text), typed = _kcal.text.trim();
    final kcal = tryParseCalories(typed);
    setState(() {
      _minutesError = minutes == null ? 'Enter the minutes' : null;
      _kcalError = switch (kcal) {
        null when typed.isNotEmpty => 'Enter a valid number',
        null when _effort == null => 'Enter the calories',
        _ => null,
      };
    });
    if (minutes == null || _kcalError != null) return;

    final entry = widget.entry;
    // what wasn't changed goes on following the workout or the other app
    final isSame = (_isWorkout || _isRecorded) &&
        entry!.id == null &&
        DateUtils.isSameDay(entry.day, _day) &&
        (entry.activity, entry.otherName, entry.effort, entry.minutes) == (_activity, _otherName, _effort, minutes) &&
        kcal == (entry.isMeasured ? entry.kcal : null);
    if (!isSame) {
      await StorageService.saveActivity(ActivityEntry(
        id: entry?.id,
        day: _day,
        activity: _activity,
        effort: _effort,
        minutes: minutes,
        kcal: kcal,
        isMeasured: kcal != null,
        workoutId: entry?.workoutId,
        healthId: entry?.healthId,
        otherName: _otherName,
      ));
      await Reminders.instance.update();
    }
    if (mounted) Navigator.of(context).pop(ActivityChange.saved);
  }

  Future<void> _delete(ActivityEntry entry) async {
    await StorageService.deleteActivity(entry);
    await Reminders.instance.update();
    if (mounted) Navigator.of(context).pop(_isWorkout ? ActivityChange.saved : ActivityChange.deleted);
  }

  @override
  Widget build(BuildContext context) {
    final same = _logged.where((entry) => entry.activity == _activity);
    final entry = widget.entry, isSaved = entry?.id != null || _isRecorded;
    return GlassDialog(
      title: Text(isSaved || _isWorkout ? 'Edit Activity' : 'Log Activity'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 420),
          // a workout stays on its day
          if (!_isWorkout) DayTile(day: _day, onChanged: (value) => setState(() => _day = value)),
          _ActivityPicker(
            options: {..._logged.map((entry) => entry.activity).toSet().take(3), ...activities},
            activity: _activity,
            effort: _effort,
            unit: widget.unit,
            onChanged: (activity, effort) => setState(() {
              _activity = activity;
              _effort = effort ?? _lastEffort(activity);
            }),
          ),
          if (_activity == otherActivity) ...[
            const SizedBox(height: 10),
            SuggestField(
              controller: _name,
              options: {for (final entry in widget.earlier.reversed) ?entry.otherName},
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Name (optional)'),
            ),
          ],
          const SizedBox(height: 10),
          FieldPair(
            _MinutesField(
              controller: _minutes,
              earlier: same.map((entry) => entry.minutes),
              error: _minutesError,
              onChanged: () => setState(() {}),
            ),
            SuggestField(
              controller: _kcal,
              options: {for (final entry in same) if (entry.isMeasured) '${entry.kcal}'},
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Burned (kcal)',
                hintText: _estimate,
                floatingLabelBehavior: FloatingLabelBehavior.always,
                errorText: _kcalError,
                errorMaxLines: 2,
              ),
            ),
          ),
          if (_effort != null && widget.burnRate.weights.isEmpty) const _NeedsWeight(),
        ],
      ),
      actions: [
        if (isSaved)
          TextButton(
            onPressed: () => _delete(entry!),
            child: _isWorkout
                ? const Text('Use estimate')
                : Text('Delete', style: TextStyle(color: context.palette.red)),
          ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

class _TrainingForm extends StatefulWidget {
  final BodyAnalysis analysis;
  final LengthUnit unit;
  final TrainingEntry? entry;

  const _TrainingForm({required this.analysis, required this.unit, required this.entry});

  @override
  State<_TrainingForm> createState() => _TrainingFormState();
}

class _TrainingFormState extends State<_TrainingForm> {
  // the calories of "Other" are only known afterwards
  static final _options = activities.where((activity) => activity.efforts.isNotEmpty);

  late Activity _activity = widget.entry?.activity ?? _firstNew;
  late Effort _effort = widget.entry?.effort ?? _activity.usual!;
  late final _times = TextEditingController(text: '${widget.entry?.timesPerWeek ?? ''}');
  late final _minutes = TextEditingController(text: '${widget.entry?.minutes ?? ''}');
  String? _timesError;
  String? _minutesError;

  Activity get _firstNew {
    final added = {for (final entry in widget.analysis.trainingWeek) entry.activity};
    return [weightLifting, running, ..._options].firstWhere((option) => !added.contains(option), orElse: () => running);
  }

  int? get _timesPerWeek {
    final times = int.tryParse(_times.text.trim()) ?? 0;
    return times >= 1 && times <= 21 ? times : null;
  }

  @override
  void dispose() {
    _times.dispose();
    _minutes.dispose();
    super.dispose();
  }

  TrainingEntry? get _entry {
    final times = _timesPerWeek, minutes = _parseMinutes(_minutes.text);
    if (times == null || minutes == null) return null;
    return TrainingEntry(id: widget.entry?.id, activity: _activity, effort: _effort, timesPerWeek: times, minutes: minutes);
  }

  Future<void> _save() async {
    final entry = _entry;
    setState(() {
      _timesError = _timesPerWeek == null ? 'Enter how often' : null;
      _minutesError = _parseMinutes(_minutes.text) == null ? 'Enter the minutes' : null;
    });
    if (entry == null) return;
    await StorageService.saveTraining(entry);
    if (mounted) Navigator.of(context).pop(ActivityChange.saved);
  }

  Future<void> _delete(int id) async {
    await StorageService.deleteTraining(id);
    if (mounted) Navigator.of(context).pop(ActivityChange.deleted);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final entry = _entry, id = widget.entry?.id;
    final perDay = entry == null ? null : widget.analysis.perDay(entry);
    return GlassDialog(
      title: const Text('Weekly Training'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 420),
          _ActivityPicker(
            options: _options,
            activity: _activity,
            effort: _effort,
            unit: widget.unit,
            onChanged: (activity, effort) => setState(() {
              _activity = activity;
              _effort = effort ?? activity.usual!;
            }),
          ),
          const SizedBox(height: 10),
          FieldPair(
            SuggestField(
              controller: _times,
              options: [for (var times = 1; times <= 7; times++) '$times'],
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Times per week', errorText: _timesError, errorMaxLines: 2),
              onChanged: (_) => setState(() {}),
            ),
            _MinutesField(controller: _minutes, error: _minutesError, onChanged: () => setState(() {})),
          ),
          if (perDay != null) ...[
            const SizedBox(height: 14),
            Text(
              '+${perDay.round()} kcal per day',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: p.green),
            ),
          ] else if (widget.analysis.weightKg == null)
            const _NeedsWeight(),
        ],
      ),
      actions: [
        if (id != null)
          TextButton(onPressed: () => _delete(id), child: Text('Delete', style: TextStyle(color: p.red))),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

int? _parseMinutes(String text) {
  final minutes = int.tryParse(text.trim()) ?? 0;
  return minutes >= 1 && minutes <= 24 * 60 ? minutes : null;
}

class _NeedsWeight extends StatelessWidget {
  const _NeedsWeight();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Text('Log your weight to see the calories.', style: TextStyle(fontSize: 13, color: context.palette.muted)),
      );
}

class _MinutesField extends StatelessWidget {
  final TextEditingController controller;

  /// What was logged before, newest first.
  final Iterable<int> earlier;
  final String? error;
  final VoidCallback onChanged;

  const _MinutesField({required this.controller, this.earlier = const [], required this.error, required this.onChanged});

  @override
  Widget build(BuildContext context) => SuggestField(
        controller: controller,
        options: {for (final minutes in [...earlier, 30, 45, 60, 75, 90, 120]) '$minutes'},
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: 'Minutes', errorText: error, errorMaxLines: 2),
        onChanged: (_) => onChanged(),
      );
}

/// Dropdowns for what the user does and how hard. The effort in [onChanged] is null when another
/// activity was picked.
class _ActivityPicker extends StatelessWidget {
  final Iterable<Activity> options;
  final Activity activity;
  final Effort? effort;
  final LengthUnit unit;
  final void Function(Activity activity, Effort? effort) onChanged;

  const _ActivityPicker({
    required this.options,
    required this.activity,
    required this.effort,
    required this.unit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DropdownButtonFormField<Activity>(
          isExpanded: true,
          initialValue: activity,
          decoration: const InputDecoration(labelText: 'Activity'),
          items: [
            for (final option in options)
              DropdownMenuItem(
                value: option,
                child: Row(
                  children: [
                    Icon(option.icon, size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text(option.name, overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ),
          ],
          onChanged: (value) => onChanged(value!, null),
        ),
        if (activity.efforts.length > 1) ...[
          const SizedBox(height: 10),
          DropdownButtonFormField<Effort>(
            key: ValueKey(activity.id), // starts over with the efforts of another activity
            isExpanded: true,
            initialValue: effort,
            decoration: const InputDecoration(labelText: 'Effort'),
            items: [
              for (final option in activity.efforts)
                DropdownMenuItem(value: option, child: Text(option.describe(unit), overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (value) => onChanged(activity, value),
          ),
        ],
      ],
    );
  }
}
