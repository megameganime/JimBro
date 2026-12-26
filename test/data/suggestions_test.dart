import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/data/dishes.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/weight_unit.dart';

void main() {
  final day = DateTime(2026, 12, 23);

  test('dishes have about the calories that were asked for', () {
    for (final (kind, from, to) in [
      (MealKind.breakfast, 300, 800),
      (MealKind.lunch, 400, 1200),
      (MealKind.dinner, 400, 1200),
      (MealKind.snack, 80, 450),
    ]) {
      for (var kcal = from; kcal <= to; kcal += 10) {
        for (final date in [day, day.add(const Duration(days: 3))]) {
          final suggested = suggestDishes(kind, kcal, date);
          expect(suggested, isNotEmpty, reason: '$kind $kcal');
          for (final dish in suggested) {
            expect((dish.kcal - kcal).abs(), lessThanOrEqualTo(kcal * 0.1 < 20 ? 20 : kcal * 0.1), reason: dish.name);
          }
        }
      }
    }
  });

  test('there is something else every day, also for lunch and dinner', () {
    String first(MealKind kind, int daysAhead) =>
        suggestDishes(kind, 650, day.add(Duration(days: daysAhead))).first.name;
    expect({for (var i = 0; i < 7; i++) first(MealKind.lunch, i)}.length, greaterThan(4));
    for (var i = 0; i < 7; i++) {
      expect(first(MealKind.lunch, i), isNot(first(MealKind.dinner, i)));
    }
  });

  test('amounts are whole pieces or 5 g, in the unit of the user', () {
    const eggs = Food('egg', 155, piece: (one: 'egg', many: 'eggs', grams: 50));
    const rice = Food('cooked rice', 130);
    const dish = Dish('Egg fried rice', [Portion(eggs, 100), Portion(rice, 200)]);
    expect(dish.kcal, 415);
    expect(dish.describe(WeightUnit.kg), '2 eggs, 200 g cooked rice');
    expect(dish.scaled(0.5).describe(WeightUnit.kg), '1 egg, 100 g cooked rice');
    expect(dish.scaled(0.1).describe(WeightUnit.lb), '1 egg, 0.7 oz cooked rice');
  });

  test('burning calories takes longer for lighter people and easier activities', () {
    // (8.5 - 1) kcal per kilogram and hour more than at rest
    expect(jogging.minutesFor(300, weightKg: 80), 30);
    expect(jogging.minutesFor(300, weightKg: 60), 40);
    expect(briskWalking.minutesFor(300, weightKg: 80), greaterThan(jogging.minutesFor(300, weightKg: 80)));
  });

  test('more than an hour is split', () {
    expect([20, 60, 61, 200].map(formatSessions), ['20 min', '60 min', '2 × 31 min', '4 × 50 min']);
  });

  test('the pace is in the unit of the user', () {
    expect(briskWalking.pace(LengthUnit.cm), '5.6–6.3 km/h');
    expect(briskWalking.pace(LengthUnit.inch), '3.5–3.9 mph');
    for (final activity in activities) {
      expect(activity.pace(LengthUnit.cm), isNotEmpty);
    }
  });
}
