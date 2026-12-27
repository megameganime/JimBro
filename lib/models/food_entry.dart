import 'package:jim_bro/data/foods.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/weight_unit.dart';

/// Something the user ate.
class FoodEntry {
  /// Null until it is saved, and for the calories of a whole day.
  final int? id;
  final DateTime day;

  /// After midnight, when it was logged. Null when that was on another day.
  final int? minutes;
  final MealKind? meal;

  /// Null when only the calories are known.
  final String? name;
  final double? grams;
  final int kcal;

  /// In grams, or null when it's unknown.
  final double? protein;

  /// Whether this is all the calories of a day in one number, from before foods could be logged.
  final bool isTotal;

  const FoodEntry({
    this.id,
    required this.day,
    this.minutes,
    this.meal,
    this.name,
    this.grams,
    required this.kcal,
    this.protein,
    this.isTotal = false,
  });

  /// The same food, eaten again.
  FoodEntry again({required DateTime day, int? minutes, MealKind? meal}) => FoodEntry(
        day: day,
        minutes: minutes,
        meal: meal ?? this.meal,
        name: name,
        grams: grams,
        kcal: kcal,
        protein: protein,
      );

  /// Such as "2 eggs" or "200 g", or null without an amount.
  String? describeAmount(WeightUnit unit) {
    final grams = this.grams;
    if (grams == null) return null;
    final food = Foods.find(name);
    return food?.piece == null ? unit.formatFood(grams) : food!.describe(grams, unit);
  }
}
