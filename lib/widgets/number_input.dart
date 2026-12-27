import 'package:flutter/material.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/measurement.dart';
import 'package:jim_bro/models/weight_unit.dart' show tryParseDecimal;
import 'package:jim_bro/widgets/glass.dart';

/// A number the user can leave empty. [min] and [max] are in the unit it's stored in.
class NumberInput {
  final String label;
  final double min;
  final double max;
  final double Function(double) toStored;
  final double? stored;
  final String initialText;

  /// Shown while it's empty.
  final String? hint;
  late final controller = TextEditingController(text: initialText);
  String? error;

  NumberInput(this.label, this.stored, {required this.min, required this.max, required double Function(double) fromStored, required this.toStored, this.hint})
      : initialText = stored == null ? '' : Formats.decimal(fromStored(stored));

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

  /// A [measure] in the [unit] of the user, with the value from [last] time as a hint.
  factory NumberInput.of(BodyMeasure measure, LengthUnit unit, double? stored, {double? last}) => NumberInput(
        '${measure.label} (${measure.unitLabel(unit)})',
        stored,
        min: measure.min,
        max: measure.max,
        fromStored: (value) => measure.fromStored(value, unit),
        toStored: (value) => measure.toStored(value, unit),
        hint: last == null ? null : Formats.decimal(measure.fromStored(last, unit)),
      );

  Widget build() => TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, hintText: hint, errorText: error, errorMaxLines: 2),
      );
}

/// The fields for everything that can be measured, two in a row.
class MeasureFields extends StatelessWidget {
  final Map<BodyMeasure, NumberInput> inputs;

  const MeasureFields(this.inputs, {super.key});

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 10);
    Widget pair(BodyMeasure first, BodyMeasure second) => FieldPair(inputs[first]!.build(), inputs[second]!.build());
    return Column(
      children: [
        pair(BodyMeasure.neck, BodyMeasure.chest),
        gap,
        pair(BodyMeasure.waist, BodyMeasure.hips),
        gap,
        pair(BodyMeasure.thigh, BodyMeasure.bodyFat),
        gap,
        // its name needs more room
        inputs[BodyMeasure.arm]!.build(),
      ],
    );
  }
}
