import 'dart:math';

import 'package:jim_bro/logic/formats.dart';

/// Reads a number typed with a decimal point or comma. Returns null when [text] is not a
/// valid number or negative.
double? tryParseDecimal(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value == null || !value.isFinite || value < 0 ? null : value;
}

/// The unit weights are shown and entered in. Weights are always stored in kilograms, so
/// every weight on screen goes through here instead of spelling out a unit.
enum WeightUnit {
  kg(label: 'kg', perKg: 1, step: 2.5),
  lb(label: 'lb', perKg: 2.2046226218, step: 5);

  const WeightUnit({required this.label, required this.perKg, required this.step});

  final String label;
  final double perKg;

  /// Smallest usual increase when adding weight to an exercise.
  final double step;

  /// What people use in the country with this [code].
  static WeightUnit usedIn(String? code) => const {'US', 'LR', 'MM'}.contains(code) ? lb : kg;

  WeightUnit get other => this == kg ? lb : kg;

  double fromKg(double kg) => kg * perKg;

  double toKg(double value) => value / perKg;

  /// Formats a [value] that is already in this unit.
  String format(double value) => '${Formats.decimal(value)} $label';

  /// Converts [kg] to this unit and formats it.
  String formatKg(double kg) => format(fromKg(kg));

  /// Formats the [grams] of something to eat, in grams or ounces.
  String formatFood(double grams) => this == kg ? '${grams.round()} g' : '${Formats.decimal(grams / 28.349523)} oz';

  /// The unit for something to eat.
  String get foodLabel => this == kg ? 'g' : 'oz';

  double fromGrams(double grams) => this == kg ? grams : grams / 28.349523;

  double toGrams(double value) => this == kg ? value : value * 28.349523;

  /// Such as 2 or 1.5.
  String formatCount(double count) => Formats.decimal(count, (count - count.round()).abs() < 0.05 ? 0 : 1);

  /// Reads a weight typed in this unit. Returns null when [text] is not a valid weight.
  double? tryParse(String text) => tryParseDecimal(text);

  /// The next multiple of [step] above [value], both in this unit. [size] replaces the step.
  double nextStep(double value, [double? size]) => (((value + 0.05) / (size ?? step)).floor() + 1) * (size ?? step);

  /// The next multiple of [step] below [value], both in this unit, but never less than nothing.
  double previousStep(double value, [double? size]) =>
      max(0, (((value - 0.05) / (size ?? step)).ceil() - 1) * (size ?? step));
}
