import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/dishes.dart';
import 'package:jim_bro/data/foods.dart';
import 'package:jim_bro/logic/body_analysis.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/food.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/meal_choices.dart';

void main() {
  final day = DateTime(2026, 12, 27);
  const sizes = {
    MealKind.breakfast: (300, 800),
    MealKind.lunch: (400, 1200),
    MealKind.dinner: (400, 1200),
    MealKind.snack: (80, 450),
  };

  test('the marks fit the names of the foods', () {
    for (final (words, mark) in [
      ('chicken|turkey|beef|pork|ham|bacon|sausage|salami|burger', FoodMark.meat),
      ('pork|ham|bacon|sausage|salami', FoodMark.pork),
      ('salmon|cod|shrimp|tuna|sardines|fish', FoodMark.fish),
      ('cheddar|cheese|cream|yogurt|whey|butter|feta|gouda|parmesan|mozzarella|ricotta|milk chocolate|pancakes', FoodMark.milk),
      ('egg|eggs|mayonnaise|pancakes', FoodMark.eggs),
      ('almonds|almond|walnuts|cashews|hazelnuts|pistachios|peanuts|peanut', FoodMark.nuts),
      ('bread|bagel|croissant|flour|pasta|couscous|bulgur|pretzels|beer|oats|granola|cookies|pizza|noodle|pancakes', FoodMark.gluten),
      ('soy|tofu|tempeh|edamame', FoodMark.soy),
      ('honey', FoodMark.honey),
    ]) {
      for (final food in Foods.all) {
        // butter made of nuts has no milk, and neither has a drink made of them
        if (mark == FoodMark.milk && RegExp('peanut|almond').hasMatch(food.name)) continue;
        if (RegExp('\\b($words)\\b').hasMatch(food.name)) {
          expect(food.contains, contains(mark), reason: food.name);
        }
      }
    }
    for (final food in Foods.all) {
      if (food.contains?.contains(FoodMark.pork) ?? false) expect(food.contains, contains(FoodMark.meat), reason: food.name);
    }
  });

  test('a food without marks is never suitable', () {
    const unknown = Dish('?', [Portion(Foods.apple, 100), Portion(Food('something', 100, 1), 100)]);
    expect(unknown.isFreeOf({}), isTrue);
    for (final mark in FoodMark.values) {
      expect(unknown.isFreeOf({mark}), isFalse);
    }
  });

  test('no choice gets something it leaves out, and each has enough for every meal', () {
    final choices = [
      for (final mark in FoodMark.values) {mark},
      FoodMark.vegetarian,
      FoodMark.vegan,
      {...FoodMark.values},
    ];
    for (final leftOut in choices) {
      for (final MapEntry(key: kind, value: (from, to)) in sizes.entries) {
        for (var kcal = from; kcal <= to; kcal += 25) {
          final suggested = suggestDishes(kind, kcal, day, count: 100, choices: MealChoices(leftOut: leftOut));
          expect({for (final dish in suggested) dish.name}.length, greaterThanOrEqualTo(3), reason: '$leftOut $kind $kcal');
          for (final dish in suggested) {
            for (final portion in dish.portions) {
              expect(portion.food.contains!.intersection(leftOut), isEmpty, reason: '${dish.name}: ${portion.food.name}');
            }
          }
        }
      }
    }
  });

  test('without a choice only the usual dishes are suggested', () {
    for (final MapEntry(key: kind, value: (from, to)) in sizes.entries) {
      final usual = {for (final dish in dishes[kind]!) dish.name};
      for (var kcal = from; kcal <= to; kcal += 50) {
        expect(usual, containsAll(suggestDishes(kind, kcal, day, count: 100).map((dish) => dish.name)));
      }
    }
  });

  test('hidden dishes stay away, and own ones are always there', () {
    final first = suggestDishes(MealKind.lunch, 650, day).first.name;
    Iterable<String> names(MealChoices choices, [MealKind kind = MealKind.lunch, int kcal = 650]) =>
        suggestDishes(kind, kcal, day, choices: choices).map((dish) => dish.name);
    expect(names(MealChoices(hidden: {first})), isNot(contains(first)));
    const OwnDish shake = (id: 1, meals: {MealKind.lunch, MealKind.snack}, dish: Dish('Shake', [Portion(Foods.milk, 300), Portion(Foods.wheyProteinPowder, 30)]));
    expect(names(const MealChoices(own: [shake])), contains('Shake'));
    expect(names(const MealChoices(own: [shake]), MealKind.lunch, 3000), ['Shake'], reason: 'also when it is too small');
    expect(names(const MealChoices(own: [shake]), MealKind.dinner), isNot(contains('Shake')));
    expect(names(const MealChoices(own: [shake], leftOut: {FoodMark.milk})), isNot(contains('Shake')));
  });

  test('reminders never name something that is left out', () {
    CaloriePlan plan(MealChoices choices) => CaloriePlan(
          analysis: BodyAnalysis(profile: const BodyProfile(), now: day),
          goal: 2200,
          choices: choices,
          now: day,
        );
    List<String> texts(MealChoices choices) => [
          for (final reminder in planReminders(settings: const ReminderSettings(meals: true), plan: plan(choices), weighedToday: true, days: 14))
            reminder.body,
        ];
    final vegan = texts(const MealChoices(leftOut: FoodMark.vegan));
    expect(vegan, isNotEmpty);
    expect(vegan, everyElement(contains('for example')));
    for (final text in vegan) {
      expect(text, isNot(matches(RegExp('chicken|beef|turkey|salmon|cod|tuna|shrimp|egg|yogurt|cheese|honey|feta'))));
    }
    expect(vegan, isNot(texts(const MealChoices())));
  });
}
