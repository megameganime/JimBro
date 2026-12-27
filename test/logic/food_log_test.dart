import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/foods.dart';
import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/food_log.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/food_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/weight_unit.dart';

void main() {
  final today = DateTime(2026, 12, 27);
  DateTime day(int ago) => DateTime(today.year, today.month, today.day - ago);
  FoodEntry ate(String? name, int kcal, {double? grams, double? protein, int ago = 0, MealKind? meal = MealKind.lunch}) =>
      FoodEntry(day: day(ago), name: name, kcal: kcal, grams: grams, protein: protein, meal: meal);

  test('every food has plausible values and its own name', () {
    expect({for (final food in Foods.all) food.name.toLowerCase()}, hasLength(Foods.all.length));
    for (final food in Foods.all) {
      expect(food.kcalPer100g, inInclusiveRange(1, 900), reason: food.name);
      // 4 kcal per gram, and 2 for the parts of vegetables that can't be digested
      expect(food.proteinPer100g * 4, lessThanOrEqualTo(food.kcalPer100g * 1.12 + 2), reason: food.name);
      if (food.piece case final piece?) expect(piece.grams, inInclusiveRange(5, 200), reason: food.name);
    }
  });

  test('the most used foods come first', () {
    final log = FoodLog([ate('banana', 105), ate('Protein bar', 210), ate('protein bar', 210), ate(null, 500)]);
    expect(log.names.take(3), ['protein bar', 'banana', Foods.all.first.name]);
    expect(log.names, hasLength(Foods.all.length + 1));
  });

  test('foods remember their last amount and follow a new one', () {
    final log = FoodLog([
      ate('Banana', 210, grams: 236),
      ate('Protein bar', 200, grams: 50, protein: 20),
      ate('Soup', 300, protein: 9),
    ]);
    final banana = log.find('BANANA ')!, bar = log.find('protein bar')!, soup = log.find('soup')!;
    expect([banana.grams, banana.kcal, banana.piece?.many], [236, 210, 'bananas']);
    expect([bar.kcalOf(75), bar.proteinOf(75)], [300, 30]);
    expect([soup.kcal, soup.protein, soup.kcalOf(100)], [300, 9, null]);
    expect(log.find('Pizz'), isNull);
    expect(FoodLog(const []).find('egg')!.kcal, 78);
  });

  test('the last meal of the same kind can be logged again', () {
    final log = FoodLog([
      ate('A', 100, ago: 20, meal: MealKind.dinner),
      ate('B', 200, ago: 3),
      ate('C', 300, ago: 2),
      ate('D', 50, ago: 2),
      ate('E', 70, ago: 2, meal: MealKind.snack),
      ate('F', 900),
    ]);
    final lunch = log.lastMeal(MealKind.lunch, today)!;
    expect([lunch.day, lunch.kcal, for (final food in lunch.foods) food.name], [day(2), 350, 'C', 'D']);
    expect(log.lastMeal(MealKind.lunch, day(2))!.kcal, 200);
    expect(log.lastMeal(MealKind.dinner, today), isNull, reason: 'too long ago');
    expect(mealAt(9 * 60, MealTime.recommended), MealKind.breakfast);
    expect(mealAt(22 * 60, MealTime.recommended), MealKind.dinner);
  });

  test('amounts are shown as pieces or in the unit of the user', () {
    expect(ate('egg', 155, grams: 100).describeAmount(WeightUnit.kg), '2 eggs');
    expect(ate('egg', 116, grams: 75).describeAmount(WeightUnit.kg), '1.5 eggs');
    expect(ate('Bar', 200, grams: 50).describeAmount(WeightUnit.lb), '1.8 oz');
    expect(ate('Bar', 200).describeAmount(WeightUnit.kg), isNull);
  });

  test('protein: a goal for adults by weight, none for others', () {
    CaloriePlan plan({double? weight = 80, int age = 30, int? own}) => CaloriePlan(
          analysis: BodyAnalysis(profile: BodyProfile(birthDate: DateTime(2026 - age, 1, 1), heightCm: 180), weightKg: weight, now: today),
          ownProteinGoal: own,
          foods: [ate('A', 400, protein: 30.4), ate('B', 100, protein: 10.4), ate('C', 100), ate('D', 100, protein: 50, ago: 1)],
          now: today,
        );
    expect([plan().proteinGoal, plan(own: 100).proteinGoal, plan(weight: null).proteinGoal], [130, 100, null]);
    expect([plan(age: 16).proteinGoal, plan(age: 16, own: 100).proteinGoal], [null, null]);
    expect(plan(weight: 150).proteinGoal, 155, reason: 'fat needs little');
    expect([plan().proteinOn(today), plan().proteinOn(day(1)), plan().knowsProtein], [41, 50, true]);
  });

  test('a meal that was logged is not ahead anymore', () {
    CaloriePlan plan(List<FoodEntry> foods) => CaloriePlan(
          analysis: BodyAnalysis(profile: const BodyProfile(), now: today),
          goal: 2000,
          foods: foods,
          now: DateTime(2026, 12, 27, 11),
        );
    List<MealKind> ahead(List<FoodEntry> foods) => [for (final entry in plan(foods).mealsLeft) entry.meal.kind];
    expect(ahead([]), [MealKind.lunch, MealKind.snack, MealKind.dinner]);
    expect(ahead([ate('Early lunch', 100)]), [MealKind.snack, MealKind.dinner]);
    expect(ahead([ate('Lunch', 700, ago: 1)]), [MealKind.lunch, MealKind.snack, MealKind.dinner]);
  });
}
