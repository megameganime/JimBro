import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/length_unit.dart';

/// What can be measured on a body. Lengths are stored in centimetres, body fat in percent.
enum BodyMeasure {
  neck('Neck'),
  chest('Chest'),
  waist('Waist'),
  hips('Hips'),
  arm('Upper arm'),
  thigh('Thigh'),
  bodyFat('Body fat', min: 2, max: 65);

  const BodyMeasure(this.label, {this.min = 10, this.max = 300});

  final String label;

  /// The lowest and highest value that makes sense.
  final double min, max;

  bool get isLength => this != bodyFat;

  String unitLabel(LengthUnit unit) => isLength ? unit.label : '%';
  double fromStored(double value, LengthUnit unit) => isLength ? unit.fromCm(value) : value;
  double toStored(double value, LengthUnit unit) => isLength ? unit.toCm(value) : value;

  /// Such as "95.0 cm" or "18.0%".
  String format(double value, LengthUnit unit) => isLength ? unit.formatCm(value) : '${Formats.decimal(value)}%';
}

/// Everything that was measured on a day.
class Measurement {
  final DateTime day;
  final Map<BodyMeasure, double> values;

  const Measurement(this.day, this.values);

  String describe(LengthUnit unit) => [
        for (final measure in BodyMeasure.values)
          if (values[measure] case final value?) '${measure.label} ${measure.format(value, unit)}',
      ].join(', ');
}
