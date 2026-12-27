import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/weight_unit.dart';

/// The unit body measurements are shown and entered in. They are always stored in
/// centimetres.
enum LengthUnit {
  cm(label: 'cm', perCm: 1),
  inch(label: 'in', perCm: 0.3937007874);

  const LengthUnit({required this.label, required this.perCm});

  /// People who use pounds measure in inches.
  factory LengthUnit.matching(WeightUnit unit) => unit == WeightUnit.lb ? inch : cm;

  final String label;
  final double perCm;

  double fromCm(double cm) => cm * perCm;

  double toCm(double value) => value / perCm;

  String formatCm(double cm) => '${Formats.decimal(fromCm(cm))} $label';
}
