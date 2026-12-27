import 'package:jim_bro/data/foods.dart';
import 'package:jim_bro/models/food.dart';
import 'package:jim_bro/models/meal.dart';

const _mains = [
  Dish('Chicken with rice and broccoli', [Portion(Foods.cookedChickenBreast, 150), Portion(Foods.cookedRice, 200), Portion(Foods.cookedBroccoli, 150), Portion(Foods.oliveOil, 10)]),
  Dish('Lentil stew with bread', [Portion(Foods.cookedLentils, 250), Portion(Foods.tomatoSauce, 100), Portion(Foods.carrots, 80), Portion(Foods.oliveOil, 10), Portion(Foods.bread, 64)]),
  Dish('Salmon with potatoes and green beans', [Portion(Foods.cookedSalmon, 130), Portion(Foods.bakedPotatoes, 250), Portion(Foods.cookedGreenBeans, 150), Portion(Foods.oliveOil, 5)]),
  Dish('Pasta with beef and tomato sauce', [Portion(Foods.cookedPasta, 220), Portion(Foods.cookedLeanGroundBeef, 100), Portion(Foods.tomatoSauce, 130)]),
  Dish('Tofu stir-fry with rice', [Portion(Foods.firmTofu, 180), Portion(Foods.cookedRice, 180), Portion(Foods.bellPepper, 100), Portion(Foods.cookedBroccoli, 100), Portion(Foods.oliveOil, 10)]),
  Dish('Tuna and chickpea salad', [Portion(Foods.cannedTuna, 120), Portion(Foods.cannedChickpeas, 150), Portion(Foods.tomatoes, 150), Portion(Foods.cucumber, 100), Portion(Foods.oliveOil, 15)]),
  Dish('Black bean and cheese burrito', [Portion(Foods.tortilla, 98), Portion(Foods.cookedBlackBeans, 130), Portion(Foods.mozzarella, 40), Portion(Foods.bellPepper, 80)]),
  Dish('Shrimp pasta with tomatoes', [Portion(Foods.cookedPasta, 220), Portion(Foods.cookedShrimp, 130), Portion(Foods.tomatoes, 100), Portion(Foods.oliveOil, 10)]),
  Dish('Beef with sweet potatoes and green beans', [Portion(Foods.cookedLeanGroundBeef, 130), Portion(Foods.bakedSweetPotatoes, 250), Portion(Foods.cookedGreenBeans, 120), Portion(Foods.oliveOil, 5)]),
  Dish('Quinoa salad with chickpeas and feta', [Portion(Foods.cookedQuinoa, 180), Portion(Foods.cannedChickpeas, 120), Portion(Foods.feta, 40), Portion(Foods.cucumber, 100), Portion(Foods.tomatoes, 100), Portion(Foods.oliveOil, 10)]),
  Dish('Cod with quinoa and spinach', [Portion(Foods.cookedCod, 180), Portion(Foods.cookedQuinoa, 200), Portion(Foods.spinach, 60), Portion(Foods.oliveOil, 10)]),
  Dish('Turkey and avocado sandwich', [Portion(Foods.bread, 64), Portion(Foods.cookedTurkeyBreast, 100), Portion(Foods.mozzarella, 30), Portion(Foods.avocado, 50), Portion(Foods.tomatoes, 50)]),
];

/// What the app suggests to eat. The amounts are scaled to the calories of the meal.
const dishes = {
  MealKind.breakfast: [
    Dish('Oatmeal with banana and almonds', [Portion(Foods.oats, 60), Portion(Foods.milk, 250), Portion(Foods.banana, 118), Portion(Foods.almonds, 15)]),
    Dish('Eggs and tomatoes on toast', [Portion(Foods.egg, 150), Portion(Foods.bread, 64), Portion(Foods.tomatoes, 100), Portion(Foods.oliveOil, 5)]),
    Dish('Greek yogurt with oats, blueberries and honey', [Portion(Foods.yogurt, 250), Portion(Foods.oats, 40), Portion(Foods.blueberries, 100), Portion(Foods.honey, 15)]),
    Dish('Toast with peanut butter and banana', [Portion(Foods.bread, 64), Portion(Foods.peanutButter, 30), Portion(Foods.banana, 118)]),
    Dish('Cottage cheese with apple and walnuts', [Portion(Foods.cottageCheese, 200), Portion(Foods.apple, 182), Portion(Foods.walnuts, 20)]),
    Dish('Avocado toast with eggs', [Portion(Foods.bread, 64), Portion(Foods.avocado, 70), Portion(Foods.egg, 100)]),
  ],
  MealKind.lunch: _mains,
  MealKind.dinner: _mains,
  MealKind.snack: [
    Dish('Apple with peanut butter', [Portion(Foods.apple, 182), Portion(Foods.peanutButter, 20)]),
    Dish('Greek yogurt with strawberries', [Portion(Foods.yogurt, 200), Portion(Foods.strawberries, 150)]),
    Dish('Almonds', [Portion(Foods.almonds, 30)]),
    Dish('Rice cakes with cottage cheese', [Portion(Foods.riceCake, 27), Portion(Foods.cottageCheese, 100)]),
    Dish('Carrots with hummus', [Portion(Foods.carrots, 150), Portion(Foods.hummus, 50)]),
    Dish('Boiled eggs', [Portion(Foods.egg, 100)]),
    Dish('Edamame', [Portion(Foods.edamame, 150)]),
    Dish('Dark chocolate and raspberries', [Portion(Foods.darkChocolate, 20), Portion(Foods.raspberries, 100)]),
    Dish('Cheese toast', [Portion(Foods.bread, 32), Portion(Foods.mozzarella, 30)]),
    Dish('Popcorn', [Portion(Foods.popcorn, 30)]),
    Dish('Peanut butter sandwich', [Portion(Foods.bread, 64), Portion(Foods.peanutButter, 30)]),
  ],
};

/// Up to [count] dishes with about [kcal] calories, with the amounts to get there. Every [day]
/// starts with a different one.
List<Dish> suggestDishes(MealKind kind, int kcal, DateTime day, {int count = 5}) {
  final options = dishes[kind]!;
  // lunch and dinner share their dishes, so they start at different ones
  final start = DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay + kind.index * 5;
  final tolerance = kcal * 0.1 < 20 ? 20 : kcal * 0.1;
  final fitting = <Dish>[];
  for (var i = 0; i < options.length && fitting.length < count; i++) {
    final dish = options[(start + i) % options.length];
    final factor = kcal / dish.kcal;
    // nobody wants a tenth of a sandwich or four of them
    if (factor < 0.4 || factor > 2.2) continue;
    final scaled = dish.scaled(factor);
    if ((scaled.kcal - kcal).abs() <= tolerance) fitting.add(scaled);
  }
  return fitting;
}
