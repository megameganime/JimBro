import 'dart:math';

import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';

/// The bar and the plates the user has, in one unit. Kilograms and pounds have their own plates, so
/// one is never converted into the other.
class BarSetup {
  final double bar;

  /// How many pairs there are of each plate, the heaviest first.
  final Map<double, int> pairs;

  BarSetup({required this.bar, required this.pairs});

  /// What most gyms have.
  static BarSetup usual(WeightUnit unit) => switch (unit) {
        WeightUnit.kg => BarSetup(bar: 20, pairs: {25: 4, 20: 4, 15: 4, 10: 4, 5: 4, 2.5: 4, 1.25: 4, 0.5: 0}),
        WeightUnit.lb => BarSetup(bar: 45, pairs: {45: 4, 35: 4, 25: 4, 10: 4, 5: 4, 2.5: 4, 1.25: 0}),
      };

  /// Reads what [toString] writes, which is how it's saved. Null for anything else.
  static BarSetup? tryParse(String? text) {
    final parts = text?.split('|');
    final bar = parts?.length == 2 ? double.tryParse(parts![0]) : null;
    if (bar == null) return null;
    final pairs = <double, int>{};
    for (final plate in parts![1].split(',')) {
      final [size, count, ...] = [...plate.split('x'), ''];
      final weight = double.tryParse(size), number = int.tryParse(count);
      if (weight == null || number == null) return null;
      pairs[weight] = number;
    }
    return BarSetup(bar: bar, pairs: pairs);
  }

  @override
  String toString() => '$bar|${pairs.entries.map((plate) => '${plate.key}x${plate.value}').join(',')}';

  // hundredths, because adding decimals isn't exact
  static int _exact(double weight) => (weight * 100).round();

  /// Whether [a] is easier to load than [b]: fewer plates, and heavier ones first.
  static bool _isBetter(List<double> a, List<double> b) {
    if (a.length != b.length) return a.length < b.length;
    for (final (i, plate) in a.indexed) {
      if (plate != b[i]) return plate > b[i];
    }
    return false;
  }

  /// Every weight that is possible on one side, with the best plates for it.
  late final Map<int, List<double>> _sides = () {
    var sides = <int, List<double>>{0: const []};
    for (final MapEntry(key: plate, value: count) in pairs.entries) {
      final more = {...sides};
      for (final MapEntry(key: weight, value: plates) in sides.entries) {
        for (var i = 1; i <= count; i++) {
          final sum = weight + _exact(plate) * i, known = more[sum];
          final load = [...plates, ...List.filled(i, plate)];
          if (known == null || _isBetter(load, known)) more[sum] = load;
        }
      }
      sides = more;
    }
    return sides;
  }();

  late final List<int> _sums = _sides.keys.toList()..sort();

  LoadedBar _load(int side) => LoadedBar(bar + side * 2 / 100, _sides[side]!);

  /// The heaviest one that isn't above [weight]. Null when the bar alone is.
  LoadedBar? below(double weight) {
    // half of a hundredth less, for weights that were converted
    final side = (weight - bar) * 50 + 0.5;
    final sum = _sums.where((sum) => sum <= side).lastOrNull;
    return sum == null ? null : _load(sum);
  }

  /// The lightest one that isn't below [weight]. Null when there aren't enough plates.
  LoadedBar? above(double weight) {
    final side = (weight - bar) * 50 - 0.5;
    final sum = _sums.where((sum) => sum >= side).firstOrNull;
    return sum == null ? null : _load(sum);
  }

  LoadedBar _closest(double weight) {
    final options = [?below(weight), ?above(weight)];
    return options.reduce((a, b) => (b.weight - weight).abs() < (a.weight - weight).abs() ? b : a);
  }

  /// Warm-up sets on the way to [weight]: the empty bar, half and three quarters of it.
  List<SetEntry> warmUps(double weight) {
    final sets = <SetEntry>[];
    for (final (part, reps) in const [(0.0, 10), (0.5, 6), (0.75, 3)]) {
      final load = _closest(max(bar, weight * part)).weight;
      if (load > weight - 0.01 || load < (sets.lastOrNull?.weightKg ?? 0) + 0.01) continue;
      sets.add(SetEntry(weightKg: load, reps: reps, kind: SetKind.warmUp));
    }
    return sets;
  }
}

/// A bar with [plates] on each side, the heaviest first.
class LoadedBar {
  final double weight;
  final List<double> plates;

  const LoadedBar(this.weight, this.plates);

  /// What to put on each side, such as '2 × 20 + 5'.
  String get description {
    if (plates.isEmpty) return 'Empty bar';
    return [
      for (final plate in {...plates})
        switch (plates.where((other) => other == plate).length) {
          1 => formatPlate(plate),
          final count => '$count × ${formatPlate(plate)}',
        },
    ].join(' + ');
  }
}

/// The weight of a plate without needless decimals, such as '20' or '1.25'.
String formatPlate(double plate) {
  final text = Formats.decimal(plate, 2);
  return text.contains(RegExp('[.,]')) ? text.replaceFirst(RegExp(r'[.,]?0+$'), '') : text;
}
