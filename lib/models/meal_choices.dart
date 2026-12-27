import 'package:jim_bro/models/food.dart';
import 'package:jim_bro/models/meal.dart';

/// A dish the user added.
typedef OwnDish = ({int? id, Set<MealKind> meals, Dish dish});

/// What the user wants to get suggested, and what not.
class MealChoices {
  final Set<FoodMark> leftOut;

  /// Names of dishes that aren't suggested anymore.
  final Set<String> hidden;
  final List<OwnDish> own;

  const MealChoices({this.leftOut = const {}, this.hidden = const {}, this.own = const []});

  /// Whether some of the usual dishes are left out.
  bool get isPicky => leftOut.isNotEmpty || hidden.isNotEmpty;

  bool suits(Dish dish) => !hidden.contains(dish.name) && dish.isFreeOf(leftOut);
}
