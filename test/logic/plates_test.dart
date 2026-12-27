import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/plates.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

void main() {
  final kg = BarSetup.usual(WeightUnit.kg), lb = BarSetup.usual(WeightUnit.lb);

  test('the plates for each side are found in both units', () {
    expect(kg.below(62.5)!.plates, [20, 1.25]);
    expect(kg.above(62.5)!.weight, 62.5);
    expect(kg.below(60)!.description, '20');
    expect(kg.below(130)!.description, '2 × 25 + 5');
    expect(kg.below(20)!.description, 'Empty bar');
    expect(lb.below(135)!.plates, [45]);
    expect(lb.below(185)!.plates, [45, 25]);
  });

  test('limited plates are combined in the best way', () {
    final setup = BarSetup(bar: 20, pairs: {25: 1, 15: 2});
    expect(setup.below(80)!.plates, [15, 15], reason: 'starting with the 25 would not work');
    expect(setup.above(80)!.weight, 80);
    expect(setup.below(130)!.plates, [25, 15, 15]);
    expect(setup.above(200), isNull, reason: 'not enough plates');
    expect(setup.below(200)!.weight, 130);
  });

  test('weights that are not possible have one below and one above', () {
    expect([kg.below(61)!.weight, kg.above(61)!.weight], [60, 62.5]);
    expect([lb.below(48)!.weight, lb.above(48)!.weight], [45, 50]);
  });

  test('nothing is lighter than the bar', () {
    expect(kg.below(15), isNull);
    expect(kg.above(15)!.plates, isEmpty);
    expect(kg.warmUps(15), isEmpty);
    expect(kg.warmUps(20), isEmpty);
  });

  test('small mistakes from converting do not matter', () {
    final weight = WeightUnit.lb.fromKg(WeightUnit.lb.toKg(185));
    expect(lb.below(weight)!.plates, [45, 25]);
    expect(lb.above(weight)!.plates, [45, 25]);
  });

  test('warm-ups lead to the working weight and can be loaded', () {
    List<(double, int)> warmUps(BarSetup setup, double weight) =>
        [for (final set in setup.warmUps(weight)) (set.weightKg, set.reps)];
    expect(warmUps(kg, 100), [(20, 10), (50, 6), (75, 3)]);
    expect(warmUps(kg, 40), [(20, 10), (30, 3)]);
    expect(warmUps(kg, 22.5), [(20, 10)]);
    expect(warmUps(lb, 185), [(45, 10), (90, 6), (140, 3)]);
    expect(kg.warmUps(100).every((set) => set.kind == SetKind.warmUp), isTrue);
  });

  test('is saved as text', () {
    expect(BarSetup.tryParse('$kg')!.below(62.5)!.plates, [20, 1.25]);
    expect('${BarSetup.tryParse('$lb')}', '$lb');
    for (final text in [null, '', '20', 'x|25x1', '20|25', '20|ax1']) {
      expect(BarSetup.tryParse(text), isNull, reason: text);
    }
  });
}
