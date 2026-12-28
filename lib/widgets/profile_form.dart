import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/typing_mistakes.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/measurement.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/number_input.dart';
import 'package:jim_bro/widgets/typing_question.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry, getLoggedWeights;

/// Lets the user edit their body details. Returns whether anything was saved.
Future<bool> showProfileForm(
  BuildContext context,
  BodyAnalysis analysis, {
  required WeightUnit unit,
}) async =>
    await showGlassDialog<bool>(
      context: context,
      barrierDismissible: false, // a stray tap outside must not discard typed values
      builder: (_) => _ProfileForm(analysis: analysis, unit: unit),
    ) ??
    false;

class _ProfileForm extends StatelessWidget {
  final BodyAnalysis analysis;
  final WeightUnit unit;
  final _fields = GlobalKey<ProfileFieldsState>();

  _ProfileForm({required this.analysis, required this.unit});

  @override
  Widget build(BuildContext context) => GlassDialog(
        title: const Text('Body details'),
        content: ProfileFields(key: _fields, analysis: analysis, unit: unit),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (await _fields.currentState!.save() && context.mounted) Navigator.of(context).pop(true);
            },
            child: const Text('Save'),
          ),
        ],
      );
}

/// The body details of the user, to be saved with [ProfileFieldsState.save].
class ProfileFields extends StatefulWidget {
  final BodyAnalysis analysis;
  final WeightUnit unit;

  /// For new users: with the weight goal, but without the measurements.
  final bool isFirst;

  const ProfileFields({super.key, required this.analysis, required this.unit, this.isFirst = false});

  BodyProfile get profile => analysis.profile;

  @override
  State<ProfileFields> createState() => ProfileFieldsState();
}

class ProfileFieldsState extends State<ProfileFields> {
  late DateTime? _birthDate = widget.profile.birthDate;
  late Gender? _gender = widget.profile.gender;
  late DailyLife? _dailyLife = widget.profile.dailyLife;
  late TrainingLevel? _training = widget.profile.training;

  late final _weight = NumberInput('Weight (${widget.unit.label})', widget.analysis.weightKg,
      min: minBodyKg, max: maxBodyKg, fromStored: widget.unit.fromKg, toStored: widget.unit.toKg);
  late final _goal = NumberInput('Weight goal (${widget.unit.label})', widget.analysis.goalKg,
      min: minBodyKg, max: maxBodyKg, fromStored: widget.unit.fromKg, toStored: widget.unit.toKg);
  late final _height = _length('Height', widget.profile.heightCm, min: 100, max: 260);
  late final _measures = {
    for (final measure in BodyMeasure.values)
      measure: NumberInput.of(measure, LengthUnit.matching(widget.unit), widget.profile.measures[measure]),
  };

  List<NumberInput> get _fields => [_weight, _goal, _height, ..._measures.values];

  NumberInput _length(String label, double? cm, {double min = 10, double max = 300}) {
    final unit = LengthUnit.matching(widget.unit);
    return NumberInput('$label (${unit.label})', cm, min: min, max: max, fromStored: unit.fromCm, toStored: unit.toCm);
  }

  @override
  void dispose() {
    for (final field in _fields) {
      field.controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 110),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'Date of birth',
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  // they are still growing
  bool get _isMinor => (BodyProfile(birthDate: _birthDate).ageOn(DateTime.now()) ?? 18) < 18;

  /// Saves everything that was entered. Returns false if something isn't valid.
  Future<bool> save() async {
    final valid = [for (final field in _fields) field.validate()].every((ok) => ok);
    setState(() {});
    if (!valid) return false;
    final weight = _weight.value;
    if (_weight.changed && weight != null) {
      final question = askAboutBodyWeight(weight, DateTime.now(), await getLoggedWeights(), widget.unit);
      if (!mounted || !await confirmTyped(context, [?question])) return false;
      await StorageService.upsertDatedWeight(WeightEntry(DateTime.now(), weight));
    }
    if (widget.isFirst && _goal.changed && !_isMinor) {
      if (_goal.value case final goal?) await StorageService.saveWeightGoal(goal);
    }
    await StorageService.saveProfile(BodyProfile(
      birthDate: _birthDate,
      gender: _gender,
      heightCm: _height.value,
      neckCm: _measures[BodyMeasure.neck]!.value,
      chestCm: _measures[BodyMeasure.chest]!.value,
      waistCm: _measures[BodyMeasure.waist]!.value,
      hipsCm: _measures[BodyMeasure.hips]!.value,
      armCm: _measures[BodyMeasure.arm]!.value,
      thighCm: _measures[BodyMeasure.thigh]!.value,
      bodyFatPercent: _measures[BodyMeasure.bodyFat]!.value,
      dailyLife: _dailyLife,
      training: _training,
    ));
    await Reminders.instance.update();
    return true;
  }

  Widget _choice<T>(String label, T? value, Map<T, String> options, ValueChanged<T?> onChanged) => DropdownButtonFormField<T?>(
        isExpanded: true,
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: [
          const DropdownMenuItem(value: null, child: Text('Not set')),
          for (final MapEntry(key: option, value: text) in options.entries)
            DropdownMenuItem(value: option, child: Text(text, overflow: TextOverflow.ellipsis)),
        ],
        onChanged: onChanged,
      );

  @override
  Widget build(BuildContext context) {
    final birthDate = _birthDate;
    const gap = SizedBox(height: 10);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(width: 420),
        Text('Everything is optional. Leave out what you don\'t want to enter.', style: TextStyle(color: context.palette.muted)),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Date of birth'),
          subtitle: Text(birthDate == null ? 'Not set' : Formats.date(birthDate)),
          onTap: _pickBirthDate,
          trailing: birthDate == null
              ? const Icon(Icons.calendar_today)
              : IconButton(
                  tooltip: 'Remove date of birth',
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _birthDate = null),
                ),
        ),
        _choice('Gender', _gender, {for (final gender in Gender.values) gender: gender.label}, (value) => _gender = value),
        gap,
        FieldPair(_height.build(), _weight.build()),
        gap,
        if (widget.isFirst && !_isMinor) ...[_goal.build(), gap],
        // the steps show it when other apps count them
        if (widget.analysis.measuredSteps == null) ...[
          _choice('Daily life, without training', _dailyLife, {for (final life in DailyLife.values) life: life.label}, (value) => _dailyLife = value),
          gap,
        ],
        _choice('Lifting experience', _training, {for (final level in TrainingLevel.values) level: level.label}, (value) => _training = value),
        if (!widget.isFirst) ...[
          const SizedBox(height: 18),
          const Eyebrow('Measurements'),
          const SizedBox(height: 8),
          MeasureFields(_measures),
        ],
      ],
    );
  }
}
