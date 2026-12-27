import 'package:jim_bro/models/weight_unit.dart';

/// What some people don't eat.
enum FoodMark {
  meat('Meat'),
  pork('Pork'),
  fish('Fish and seafood'),
  milk('Milk'),
  eggs('Eggs'),
  nuts('Nuts and peanuts'),
  gluten('Gluten'),
  soy('Soy'),
  honey('Honey');

  const FoodMark(this.label);

  final String label;

  static const vegetarian = {meat, pork, fish}, vegan = {...vegetarian, milk, eggs, honey};
}

/// Something to eat, with its calories and grams of protein per 100 g.
class Food {
  final String name;
  final double kcalPer100g;
  final double proteinPer100g;

  /// Set for food that is counted instead of weighed.
  final ({String one, String many, double grams})? piece;

  /// Null when that differs too much, or isn't known.
  final Set<FoodMark>? contains;

  const Food(this.name, this.kcalPer100g, this.proteinPer100g, {this.piece, this.contains});

  /// Whether it surely has nothing of [marks].
  bool isFreeOf(Set<FoodMark> marks) => marks.isEmpty || (contains?.intersection(marks).isEmpty ?? false);

  /// Such as "2 eggs" or "200 g cooked rice".
  String describe(double grams, WeightUnit unit) {
    final piece = this.piece;
    if (piece == null) return '${unit.formatFood(grams)} $name';
    final count = grams / piece.grams, isWhole = (count - count.round()).abs() < 0.05;
    return '${unit.formatCount(count)} ${isWhole && count.round() == 1 ? piece.one : piece.many}';
  }
}

/// An amount of a food.
class Portion {
  final Food food;
  final double grams;

  const Portion(this.food, this.grams);

  double get kcal => grams * food.kcalPer100g / 100;
  double get protein => grams * food.proteinPer100g / 100;

  /// [factor] times as much, rounded to whole pieces or to 5 g.
  Portion scaled(double factor) {
    final step = food.piece?.grams ?? 5;
    final steps = (grams * factor / step).round();
    return Portion(food, (steps < 1 ? 1 : steps) * step);
  }

  String describe(WeightUnit unit) => food.describe(grams, unit);
}

/// A meal or snack made of a few foods.
class Dish {
  final String name;
  final List<Portion> portions;

  const Dish(this.name, this.portions);

  int get kcal => portions.fold(0.0, (sum, portion) => sum + portion.kcal).round();
  double get protein => portions.fold(0.0, (sum, portion) => sum + portion.protein);

  bool isFreeOf(Set<FoodMark> marks) => portions.every((portion) => portion.food.isFreeOf(marks));

  Dish scaled(double factor) => Dish(name, [for (final portion in portions) portion.scaled(factor)]);

  String describe(WeightUnit unit) => portions.map((portion) => portion.describe(unit)).join(', ');
}
