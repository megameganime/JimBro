import 'dart:math';

import 'package:jim_bro/data/foods.dart';
import 'package:jim_bro/models/food.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/meal_choices.dart';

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

const _moreMains = [
  Dish('Chickpea stew with zucchini and rice', [Portion(Foods.cannedChickpeas, 150), Portion(Foods.tomatoSauce, 130), Portion(Foods.zucchini, 120), Portion(Foods.cookedRice, 180), Portion(Foods.oliveOil, 10)]),
  Dish('Black beans with rice and avocado', [Portion(Foods.cookedBlackBeans, 150), Portion(Foods.cookedRice, 200), Portion(Foods.avocado, 70), Portion(Foods.bellPepper, 100)]),
  Dish('Baked potatoes with kidney beans and corn', [Portion(Foods.bakedPotatoes, 300), Portion(Foods.cookedKidneyBeans, 130), Portion(Foods.corn, 80), Portion(Foods.oliveOil, 10)]),
  Dish('Lentils with quinoa and carrots', [Portion(Foods.cookedLentils, 200), Portion(Foods.cookedQuinoa, 150), Portion(Foods.carrots, 100), Portion(Foods.spinach, 50), Portion(Foods.oliveOil, 10)]),
  Dish('Sweet potatoes with chickpeas and spinach', [Portion(Foods.bakedSweetPotatoes, 300), Portion(Foods.cannedChickpeas, 130), Portion(Foods.spinach, 60), Portion(Foods.oliveOil, 10)]),
  Dish('Corn tortillas with beans and avocado', [Portion(Foods.cornTortilla, 96), Portion(Foods.cookedBlackBeans, 130), Portion(Foods.avocado, 70), Portion(Foods.tomatoes, 100)]),
  Dish('Buckwheat with mushrooms and peas', [Portion(Foods.cookedBuckwheat, 300), Portion(Foods.mushrooms, 150), Portion(Foods.peas, 120), Portion(Foods.oliveOil, 15)]),
];

/// Suggested on top of the others when some of those are left out, so there is enough for everyone.
/// Most have nothing that can be left out.
const _more = {
  MealKind.breakfast: [
    Dish('Buckwheat with banana and raspberries', [Portion(Foods.cookedBuckwheat, 250), Portion(Foods.banana, 118), Portion(Foods.raspberries, 100), Portion(Foods.mapleSyrup, 15)]),
    Dish('Rice cakes with avocado and tomatoes', [Portion(Foods.riceCake, 36), Portion(Foods.avocado, 100), Portion(Foods.tomatoes, 100)]),
    Dish('Quinoa with apple and raisins', [Portion(Foods.cookedQuinoa, 200), Portion(Foods.apple, 182), Portion(Foods.raisins, 30), Portion(Foods.sunflowerSeeds, 15)]),
    Dish('Fruit salad with pumpkin seeds', [Portion(Foods.banana, 118), Portion(Foods.apple, 182), Portion(Foods.grapes, 100), Portion(Foods.pumpkinSeeds, 30)]),
    Dish('Potatoes with peppers and onions', [Portion(Foods.boiledPotatoes, 300), Portion(Foods.bellPepper, 100), Portion(Foods.onions, 50), Portion(Foods.oliveOil, 15)]),
    Dish('Rice cakes with jam and kiwi', [Portion(Foods.riceCake, 27), Portion(Foods.jam, 20), Portion(Foods.kiwi, 69)]),
    Dish('Banana with rice cakes and chia seeds', [Portion(Foods.banana, 118), Portion(Foods.riceCake, 18), Portion(Foods.chiaSeeds, 10)]),
    Dish('Omelet with mushrooms and spinach', [Portion(Foods.egg, 150), Portion(Foods.mushrooms, 100), Portion(Foods.spinach, 50), Portion(Foods.oliveOil, 10)]),
    Dish('Oatmeal with soy milk and pear', [Portion(Foods.oats, 60), Portion(Foods.soyMilk, 250), Portion(Foods.pear, 178)]),
  ],
  MealKind.lunch: _moreMains,
  MealKind.dinner: _moreMains,
  MealKind.snack: [
    Dish('Apple with sunflower seeds', [Portion(Foods.apple, 182), Portion(Foods.sunflowerSeeds, 15)]),
    Dish('Rice cakes with avocado', [Portion(Foods.riceCake, 18), Portion(Foods.avocado, 60)]),
    Dish('Dates and pumpkin seeds', [Portion(Foods.dates, 48), Portion(Foods.pumpkinSeeds, 20)]),
    Dish('Banana with raisins', [Portion(Foods.banana, 118), Portion(Foods.raisins, 20)]),
    Dish('Raisins and sunflower seeds', [Portion(Foods.raisins, 40), Portion(Foods.sunflowerSeeds, 25)]),
    Dish('Corn tortillas with avocado and tomatoes', [Portion(Foods.cornTortilla, 48), Portion(Foods.avocado, 80), Portion(Foods.tomatoes, 50)]),
    Dish('Baked potatoes with hummus', [Portion(Foods.bakedPotatoes, 200), Portion(Foods.hummus, 50)]),
    Dish('Bell pepper with hummus', [Portion(Foods.bellPepper, 150), Portion(Foods.hummus, 60)]),
  ],
};

/// The names of all built-in dishes.
final dishNames = {
  for (final list in [...dishes.values, ..._more.values])
    for (final dish in list) dish.name,
};

/// Up to [count] dishes with about [kcal] calories that fit the [choices], with the amounts to get
/// there. Every [day] starts with a different one. The user's own dishes are always among them.
List<Dish> suggestDishes(MealKind kind, int kcal, DateTime day, {int count = 5, MealChoices choices = const MealChoices()}) {
  final own = [for (final entry in choices.own) if (entry.meals.contains(kind) && entry.dish.kcal > 0) entry.dish];
  final options = [...dishes[kind]!, if (choices.isPicky) ..._more[kind]!, ...own].where(choices.suits).toList();
  if (options.isEmpty) return const [];
  // lunch and dinner share their dishes, so they start at different ones
  final start = DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay + kind.index * 5;
  final tolerance = max(20, kcal * 0.1);
  final fitting = <Dish>[], others = <Dish>[];
  for (var i = 0; i < options.length; i++) {
    final dish = options[(start + i) % options.length], isOwn = own.contains(dish);
    if (fitting.length >= count && !isOwn) continue;
    // nobody wants a tenth of a sandwich or four of them
    final factor = kcal / dish.kcal, usual = factor.clamp(0.4, 2.2);
    final scaled = dish.scaled(usual);
    if (factor == usual && (scaled.kcal - kcal).abs() <= tolerance) {
      fitting.add(scaled);
    } else if (isOwn) {
      others.add(scaled);
    }
  }
  return [...fitting, ...others];
}
