import 'package:jim_bro/data/foods.dart';
import 'package:jim_bro/models/food.dart';
import 'package:jim_bro/models/food_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/product.dart';

/// A food the app has or the user logged before.
class KnownFood {
  final String name;

  /// Per gram, or null when the user never entered an amount.
  final double? _kcal, _protein;
  final ({String one, String many, double grams})? piece;

  /// The amount and values of the last time, or of a usual amount.
  final double? grams;
  final int? kcal;
  final double? protein;

  const KnownFood._(this.name, this._kcal, this._protein, this.piece, this.grams, this.kcal, this.protein);

  factory KnownFood._from(Food food, FoodEntry? last) {
    final grams = last?.grams ?? food.piece?.grams ?? 100;
    final kcal = food.kcalPer100g / 100, protein = food.proteinPer100g / 100;
    return KnownFood._(food.name, kcal, protein, food.piece, grams, (kcal * grams).round(), protein * grams);
  }

  factory KnownFood._own(FoodEntry last) {
    final grams = last.grams, protein = last.protein;
    double? perGram(num? value) => grams == null || grams == 0 || value == null ? null : value / grams;
    return KnownFood._(last.name!, perGram(last.kcal), perGram(protein), null, grams, last.kcal, protein);
  }

  /// A product with a barcode. Its values are more exact than the ones of the [last] time.
  factory KnownFood.product(Product product, FoodEntry? last) {
    final grams = last?.grams ?? product.serving ?? 100;
    final kcal = product.kcal == null ? null : product.kcal! / 100;
    final protein = product.protein == null ? null : product.protein! / 100;
    return KnownFood._(
      product.name,
      kcal,
      protein,
      null,
      grams,
      kcal == null ? null : (kcal * grams).round(),
      protein == null ? null : protein * grams,
    );
  }

  /// The calories of another amount, if that can be known.
  int? kcalOf(double grams) => _kcal == null ? null : (_kcal * grams).round();
  double? proteinOf(double grams) => _protein == null ? null : _protein * grams;
}

/// What the user ate, to log it again.
class FoodLog {
  /// Oldest first.
  final List<FoodEntry> entries;

  FoodLog(this.entries);

  static String _key(String name) => name.trim().toLowerCase();

  late final Map<String, FoodEntry> _last = {
    for (final entry in entries)
      if (entry.name case final name?) _key(name): entry,
  };

  /// The most used foods first, then all others.
  late final List<String> names = () {
    final counts = <String, int>{};
    for (final entry in entries) {
      if (entry.name case final name?) counts[_key(name)] = (counts[_key(name)] ?? 0) + 1;
    }
    final used = counts.keys.toList()..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return [
      for (final key in used) Foods.find(key)?.name ?? _last[key]!.name!,
      for (final food in Foods.all)
        if (!counts.containsKey(_key(food.name))) food.name,
    ];
  }();

  /// What the barcode of [product] stands for. The user may have given it the name of another food.
  KnownFood? findProduct(Product product) {
    if (Foods.find(product.name) != null) return find(product.name);
    if (product.kcal == null && !product.isLookedUp) return find(product.name);
    return KnownFood.product(product, _last[_key(product.name)]);
  }

  KnownFood? find(String name) {
    final last = _last[_key(name)], food = Foods.find(name);
    if (food != null) return KnownFood._from(food, last);
    return last == null ? null : KnownFood._own(last);
  }

  /// The latest [meal] in the two weeks before [day], or null when there was none.
  ({DateTime day, List<FoodEntry> foods, int kcal})? lastMeal(MealKind meal, DateTime day) {
    final date = DateTime(day.year, day.month, day.day), earliest = DateTime(day.year, day.month, day.day - 14);
    final latest = entries.where((entry) => entry.meal == meal && entry.day.isBefore(date) && !entry.day.isBefore(earliest)).lastOrNull;
    if (latest == null) return null;
    final foods = entries.where((entry) => entry.meal == meal && entry.day == latest.day).toList();
    return (day: latest.day, foods: foods, kcal: foods.fold(0, (sum, food) => sum + food.kcal));
  }
}

/// The meal that is usually eaten closest to [minutes] after midnight.
MealKind mealAt(int minutes, List<MealTime> meals) => meals.isEmpty
    ? MealKind.snack
    : meals.reduce((a, b) => (a.minutes - minutes).abs() <= (b.minutes - minutes).abs() ? a : b).kind;
