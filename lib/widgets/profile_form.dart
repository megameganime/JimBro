import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/weigh_in_reminder.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

/// Lets the user edit their body details. Returns whether anything was saved.
Future<bool> showProfileForm(
  BuildContext context,
  BodyProfile profile, {
  required double? weightKg,
  required WeightUnit unit,
}) async =>
    await showGlassDialog<bool>(
      context: context,
      barrierDismissible: false, // a stray tap outside must not discard typed values
      builder: (_) => _ProfileForm(profile: profile, weightKg: weightKg, unit: unit),
    ) ??
    false;

class _ProfileForm extends StatefulWidget {
  final BodyProfile profile;
  final double? weightKg;
  final WeightUnit unit;

  const _ProfileForm({required this.profile, required this.weightKg, required this.unit});

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

/// A number the user can leave empty. [min] and [max] are in the unit it's stored in.
class _NumberField {
  final String label;
  final double min;
  final double max;
  final double Function(double) toStored;
  final double? stored;
  final String initialText;
  late final controller = TextEditingController(text: initialText);
  String? error;

  _NumberField(this.label, this.stored, {required this.min, required this.max, required double Function(double) fromStored, required this.toStored})
      : initialText = stored == null ? '' : fromStored(stored).toStringAsFixed(1);

  bool get changed => controller.text.trim() != initialText;

  double? get value {
    if (!changed) return stored; // not rounded to what is shown
    final typed = tryParseDecimal(controller.text);
    return typed == null ? null : toStored(typed);
  }

  bool validate() {
    final isEmpty = controller.text.trim().isEmpty;
    final value = this.value;
    error = isEmpty || (value != null && value >= min && value <= max) ? null : 'Check this number';
    return error == null;
  }
}

class _ProfileFormState extends State<_ProfileForm> {
  late DateTime? _birthDate = widget.profile.birthDate;
  late Gender? _gender = widget.profile.gender;
  late ActivityLevel? _activity = widget.profile.activity;
  late TrainingLevel? _training = widget.profile.training;

  late final _weight = _NumberField('Weight (${widget.unit.label})', widget.weightKg,
      min: 20, max: 500, fromStored: widget.unit.fromKg, toStored: widget.unit.toKg);
  late final _height = _length('Height', widget.profile.heightCm, min: 100, max: 260);
  late final _neck = _length('Neck', widget.profile.neckCm);
  late final _chest = _length('Chest', widget.profile.chestCm);
  late final _waist = _length('Waist', widget.profile.waistCm);
  late final _hips = _length('Hips', widget.profile.hipsCm);
  late final _arm = _length('Upper arm', widget.profile.armCm);
  late final _thigh = _length('Thigh', widget.profile.thighCm);
  late final _bodyFat = _NumberField('Body fat (%)', widget.profile.bodyFatPercent,
      min: 2, max: 65, fromStored: (value) => value, toStored: (value) => value);

  List<_NumberField> get _fields => [_weight, _height, _neck, _chest, _waist, _hips, _arm, _thigh, _bodyFat];

  _NumberField _length(String label, double? cm, {double min = 10, double max = 300}) {
    final unit = LengthUnit.matching(widget.unit);
    return _NumberField('$label (${unit.label})', cm, min: min, max: max, fromStored: unit.fromCm, toStored: unit.toCm);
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

  Future<void> _save() async {
    final valid = [for (final field in _fields) field.validate()].every((ok) => ok);
    setState(() {});
    if (!valid) return;
    final weight = _weight.value;
    if (_weight.changed && weight != null) {
      await StorageService.upsertDatedWeight(WeightEntry(DateTime.now(), weight));
      await WeighInReminder.instance.update();
    }
    await StorageService.saveProfile(BodyProfile(
      birthDate: _birthDate,
      gender: _gender,
      heightCm: _height.value,
      neckCm: _neck.value,
      chestCm: _chest.value,
      waistCm: _waist.value,
      hipsCm: _hips.value,
      armCm: _arm.value,
      thighCm: _thigh.value,
      bodyFatPercent: _bodyFat.value,
      activity: _activity,
      training: _training,
    ));
    if (mounted) Navigator.of(context).pop(true);
  }

  Widget _number(_NumberField field) => TextField(
        controller: field.controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: field.label, errorText: field.error, errorMaxLines: 2),
      );

  /// Two fields next to each other, or below each other when there is little room.
  Widget _pair(Widget first, Widget second) {
    final stacked = MediaQuery.sizeOf(context).width < MediaQuery.textScalerOf(context).scale(340);
    return stacked
        ? Column(children: [first, const SizedBox(height: 10), second])
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: first), const SizedBox(width: 10), Expanded(child: second)],
          );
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
    return GlassDialog(
      title: const Text('Body details'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 420),
          Text('Everything is optional. Leave out what you don\'t want to enter.', style: TextStyle(color: context.palette.muted)),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Date of birth'),
            subtitle: Text(birthDate == null ? 'Not set' : '${birthDate.month}/${birthDate.day}/${birthDate.year}'),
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
          _pair(_number(_height), _number(_weight)),
          gap,
          _choice('Activity', _activity, {for (final level in ActivityLevel.values) level: level.label}, (value) => _activity = value),
          gap,
          _choice('Lifting experience', _training, {for (final level in TrainingLevel.values) level: level.label}, (value) => _training = value),
          const SizedBox(height: 18),
          const Eyebrow('Measurements'),
          const SizedBox(height: 8),
          _pair(_number(_neck), _number(_chest)),
          gap,
          _pair(_number(_waist), _number(_hips)),
          gap,
          _pair(_number(_arm), _number(_thigh)),
          gap,
          _number(_bodyFat),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
