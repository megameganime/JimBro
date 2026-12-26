import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/weight_unit.dart';

void main() {
  test('weights convert between kg and lb and back', () {
    expect(WeightUnit.lb.fromKg(100), closeTo(220.46, 0.01));
    expect(WeightUnit.lb.toKg(WeightUnit.lb.fromKg(82.5)), closeTo(82.5, 1e-9));
    expect(WeightUnit.kg.formatKg(82.5), '82.5 kg');
    expect(WeightUnit.lb.formatKg(82.5), '181.9 lb');
  });

  test('numbers can be typed with a point or a comma', () {
    expect(tryParseDecimal(' 62,5 '), 62.5);
    expect(tryParseDecimal('62.5'), 62.5);
    for (final invalid in ['', 'abc', '-5', '1,2,3', 'Infinity', 'NaN']) {
      expect(tryParseDecimal(invalid), isNull, reason: invalid);
    }
  });

  test('the suggested next weight is a plate step heavier', () {
    expect(WeightUnit.kg.nextStep(80), 82.5);
    expect(WeightUnit.kg.nextStep(81), 82.5);
    expect(WeightUnit.lb.nextStep(185), 190);
  });

  test('pounds go with inches', () {
    expect(LengthUnit.matching(WeightUnit.kg), LengthUnit.cm);
    expect(LengthUnit.matching(WeightUnit.lb), LengthUnit.inch);
    expect(LengthUnit.inch.formatCm(180), '70.9 in');
    expect(LengthUnit.inch.toCm(LengthUnit.inch.fromCm(180)), closeTo(180, 1e-9));
  });
}
