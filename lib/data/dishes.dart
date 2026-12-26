import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/weight_unit.dart';

/// Something to eat, with its calories per 100 g from the USDA's FoodData Central (SR Legacy).
class Food {
  final String name;
  final double kcalPer100g;

  /// Set for food that is counted instead of weighed.
  final ({String one, String many, double grams})? piece;

  const Food(this.name, this.kcalPer100g, {this.piece});
}

/// An amount of a food.
class Portion {
  final Food food;
  final double grams;

  const Portion(this.food, this.grams);

  double get kcal => grams * food.kcalPer100g / 100;

  /// [factor] times as much, rounded to whole pieces or to 5 g.
  Portion scaled(double factor) {
    final step = food.piece?.grams ?? 5;
    final steps = (grams * factor / step).round();
    return Portion(food, (steps < 1 ? 1 : steps) * step);
  }

  String describe(WeightUnit unit) {
    final piece = food.piece;
    if (piece == null) return '${unit.formatFood(grams)} ${food.name}';
    final count = (grams / piece.grams).round();
    return '$count ${count == 1 ? piece.one : piece.many}';
  }
}

/// A meal or snack made of a few foods.
class Dish {
  final String name;
  final List<Portion> portions;

  const Dish(this.name, this.portions);

  int get kcal => portions.fold(0.0, (sum, portion) => sum + portion.kcal).round();

  Dish scaled(double factor) => Dish(name, [for (final portion in portions) portion.scaled(factor)]);

  String describe(WeightUnit unit) => portions.map((portion) => portion.describe(unit)).join(', ');
}

const _oats = Food('dry oats', 379);
const _milk = Food('milk (2% fat)', 50);
const _banana = Food('banana', 89, piece: (one: 'banana', many: 'bananas', grams: 118));
const _apple = Food('apple', 52, piece: (one: 'apple', many: 'apples', grams: 182));
const _egg = Food('egg', 155, piece: (one: 'egg', many: 'eggs', grams: 50));
const _bread = Food('whole-wheat bread', 252,
    piece: (one: 'slice of whole-wheat bread', many: 'slices of whole-wheat bread', grams: 32));
const _tortilla = Food('flour tortilla', 297, piece: (one: 'flour tortilla', many: 'flour tortillas', grams: 49));
const _riceCake = Food('rice cake', 387, piece: (one: 'rice cake', many: 'rice cakes', grams: 9));
const _yogurt = Food('nonfat Greek yogurt', 59);
const _cottageCheese = Food('cottage cheese (2% fat)', 81);
const _mozzarella = Food('mozzarella', 254);
const _feta = Food('feta', 265);
const _almonds = Food('almonds', 579);
const _walnuts = Food('walnuts', 654);
const _peanutButter = Food('peanut butter', 598);
const _honey = Food('honey', 304);
const _oil = Food('olive oil', 884);
const _chocolate = Food('dark chocolate', 598);
const _popcorn = Food('air-popped popcorn', 387);
const _hummus = Food('hummus', 237);
const _blueberries = Food('blueberries', 57);
const _strawberries = Food('strawberries', 32);
const _raspberries = Food('raspberries', 52);
const _avocado = Food('avocado', 160);
const _tomatoes = Food('tomatoes', 18);
const _cucumber = Food('cucumber', 15);
const _pepper = Food('bell pepper', 26);
const _carrots = Food('carrots', 41);
const _spinach = Food('spinach', 23);
const _broccoli = Food('cooked broccoli', 35);
const _greenBeans = Food('cooked green beans', 35);
const _rice = Food('cooked rice', 130);
const _pasta = Food('cooked pasta', 158);
const _quinoa = Food('cooked quinoa', 120);
const _potatoes = Food('baked potatoes', 93);
const _sweetPotatoes = Food('baked sweet potatoes', 90);
const _lentils = Food('cooked lentils', 116);
const _chickpeas = Food('canned chickpeas, drained', 139);
const _blackBeans = Food('cooked black beans', 132);
const _edamame = Food('edamame', 121);
const _tofu = Food('firm tofu', 144);
const _tomatoSauce = Food('tomato sauce', 50);
const _chicken = Food('cooked chicken breast', 165);
const _turkey = Food('cooked turkey breast', 127);
const _beef = Food('cooked lean ground beef', 230);
const _salmon = Food('cooked salmon', 206);
const _cod = Food('cooked cod', 105);
const _shrimp = Food('cooked shrimp', 99);
const _tuna = Food('canned tuna in water, drained', 116);

const _mains = [
  Dish('Chicken with rice and broccoli', [Portion(_chicken, 150), Portion(_rice, 200), Portion(_broccoli, 150), Portion(_oil, 10)]),
  Dish('Lentil stew with bread', [Portion(_lentils, 250), Portion(_tomatoSauce, 100), Portion(_carrots, 80), Portion(_oil, 10), Portion(_bread, 64)]),
  Dish('Salmon with potatoes and green beans', [Portion(_salmon, 130), Portion(_potatoes, 250), Portion(_greenBeans, 150), Portion(_oil, 5)]),
  Dish('Pasta with beef and tomato sauce', [Portion(_pasta, 220), Portion(_beef, 100), Portion(_tomatoSauce, 130)]),
  Dish('Tofu stir-fry with rice', [Portion(_tofu, 180), Portion(_rice, 180), Portion(_pepper, 100), Portion(_broccoli, 100), Portion(_oil, 10)]),
  Dish('Tuna and chickpea salad', [Portion(_tuna, 120), Portion(_chickpeas, 150), Portion(_tomatoes, 150), Portion(_cucumber, 100), Portion(_oil, 15)]),
  Dish('Black bean and cheese burrito', [Portion(_tortilla, 98), Portion(_blackBeans, 130), Portion(_mozzarella, 40), Portion(_pepper, 80)]),
  Dish('Shrimp pasta with tomatoes', [Portion(_pasta, 220), Portion(_shrimp, 130), Portion(_tomatoes, 100), Portion(_oil, 10)]),
  Dish('Beef with sweet potatoes and green beans', [Portion(_beef, 130), Portion(_sweetPotatoes, 250), Portion(_greenBeans, 120), Portion(_oil, 5)]),
  Dish('Quinoa salad with chickpeas and feta', [Portion(_quinoa, 180), Portion(_chickpeas, 120), Portion(_feta, 40), Portion(_cucumber, 100), Portion(_tomatoes, 100), Portion(_oil, 10)]),
  Dish('Cod with quinoa and spinach', [Portion(_cod, 180), Portion(_quinoa, 200), Portion(_spinach, 60), Portion(_oil, 10)]),
  Dish('Turkey and avocado sandwich', [Portion(_bread, 64), Portion(_turkey, 100), Portion(_mozzarella, 30), Portion(_avocado, 50), Portion(_tomatoes, 50)]),
];

/// What the app suggests to eat. The amounts are scaled to the calories of the meal.
const dishes = {
  MealKind.breakfast: [
    Dish('Oatmeal with banana and almonds', [Portion(_oats, 60), Portion(_milk, 250), Portion(_banana, 118), Portion(_almonds, 15)]),
    Dish('Eggs and tomatoes on toast', [Portion(_egg, 150), Portion(_bread, 64), Portion(_tomatoes, 100), Portion(_oil, 5)]),
    Dish('Greek yogurt with oats, blueberries and honey', [Portion(_yogurt, 250), Portion(_oats, 40), Portion(_blueberries, 100), Portion(_honey, 15)]),
    Dish('Toast with peanut butter and banana', [Portion(_bread, 64), Portion(_peanutButter, 30), Portion(_banana, 118)]),
    Dish('Cottage cheese with apple and walnuts', [Portion(_cottageCheese, 200), Portion(_apple, 182), Portion(_walnuts, 20)]),
    Dish('Avocado toast with eggs', [Portion(_bread, 64), Portion(_avocado, 70), Portion(_egg, 100)]),
  ],
  MealKind.lunch: _mains,
  MealKind.dinner: _mains,
  MealKind.snack: [
    Dish('Apple with peanut butter', [Portion(_apple, 182), Portion(_peanutButter, 20)]),
    Dish('Greek yogurt with strawberries', [Portion(_yogurt, 200), Portion(_strawberries, 150)]),
    Dish('Almonds', [Portion(_almonds, 30)]),
    Dish('Rice cakes with cottage cheese', [Portion(_riceCake, 27), Portion(_cottageCheese, 100)]),
    Dish('Carrots with hummus', [Portion(_carrots, 150), Portion(_hummus, 50)]),
    Dish('Boiled eggs', [Portion(_egg, 100)]),
    Dish('Edamame', [Portion(_edamame, 150)]),
    Dish('Dark chocolate and raspberries', [Portion(_chocolate, 20), Portion(_raspberries, 100)]),
    Dish('Cheese toast', [Portion(_bread, 32), Portion(_mozzarella, 30)]),
    Dish('Popcorn', [Portion(_popcorn, 30)]),
    Dish('Peanut butter sandwich', [Portion(_bread, 64), Portion(_peanutButter, 30)]),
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
