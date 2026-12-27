import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/measurement.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/number_input.dart';

/// Lets the user add what they measured, or change an [entry]. The values from the [last] time are
/// shown as hints. Returns whether anything changed.
Future<bool> showMeasurementForm(
  BuildContext context, {
  required LengthUnit unit,
  Map<BodyMeasure, double> last = const {},
  Measurement? entry,
}) async =>
    await showGlassDialog<bool>(
      context: context,
      barrierDismissible: false, // a stray tap outside must not discard typed values
      builder: (_) => _MeasurementForm(unit: unit, last: last, entry: entry),
    ) ??
    false;

class _MeasurementForm extends StatefulWidget {
  final LengthUnit unit;
  final Map<BodyMeasure, double> last;
  final Measurement? entry;

  const _MeasurementForm({required this.unit, required this.last, required this.entry});

  @override
  State<_MeasurementForm> createState() => _MeasurementFormState();
}

class _MeasurementFormState extends State<_MeasurementForm> {
  late DateTime _day = widget.entry?.day ?? DateTime.now();
  late final _inputs = {
    for (final measure in BodyMeasure.values)
      measure: NumberInput.of(measure, widget.unit, widget.entry?.values[measure], last: widget.last[measure]),
  };
  bool _isEmpty = false;

  @override
  void dispose() {
    for (final input in _inputs.values) {
      input.controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final valid = [for (final input in _inputs.values) input.validate()].every((ok) => ok);
    final values = {
      for (final MapEntry(key: measure, value: input) in _inputs.entries) measure: ?input.value,
    };
    setState(() => _isEmpty = valid && values.isEmpty);
    if (!valid || values.isEmpty) return;
    await StorageService.saveMeasurement(Measurement(_day, values), instead: widget.entry?.day);
    await Reminders.instance.update();
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return GlassDialog(
      title: Text(widget.entry == null ? 'Add measurements' : 'Edit measurements'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 420),
          DayTile(day: _day, onChanged: (day) => setState(() => _day = day)),
          const SizedBox(height: 10),
          MeasureFields(_inputs),
          if (_isEmpty) ...[
            const SizedBox(height: 10),
            Text('Enter at least one.', style: TextStyle(color: context.palette.red)),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
