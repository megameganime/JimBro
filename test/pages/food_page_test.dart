import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/food_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightEntry;

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  String text(WidgetTester tester, String label) => tester.widget<TextField>(field(label)).controller!.text;

  testWidgets('a food fills in its calories and protein, which follow the amount', (tester) async {
    await startApp(tester);
    await tap(tester, find.byTooltip('Log food'));
    expect(field('Amount in g (optional)'), findsNothing);
    await type(tester, field('Food (optional)'), 'chicken bre');
    await tap(tester, find.text('cooked chicken breast'));
    expect([text(tester, 'Amount in g (optional)'), text(tester, 'Calories (kcal)'), text(tester, 'Protein in g (optional)')], ['100', '165', '31']);
    await type(tester, field('Amount in g (optional)'), '150');
    expect(text(tester, 'Calories (kcal)'), '248');
    await tap(tester, find.text('Dinner'));
    await tap(tester, find.text('Save'));
    final food = (await StorageService.getFoods()).single;
    expect([food.name, food.grams, food.kcal, food.meal, food.minutes != null], ['cooked chicken breast', 150, 248, MealKind.dinner, true]);
    expect(food.protein, closeTo(46.5, 0.01));
    expect(find.text('248'), findsWidgets);
    expect(find.text('47 g'), findsOneWidget);

    // foods of their own are known the next time
    await tap(tester, find.byTooltip('Log food'));
    await type(tester, field('Food (optional)'), 'Grandma\'s stew');
    expect(text(tester, 'Calories (kcal)'), '');
    await type(tester, field('Amount in g (optional)'), '300');
    await type(tester, field('Calories (kcal)'), '450');
    await tap(tester, find.text('Save'));
    await tap(tester, find.byTooltip('Log food'));
    await type(tester, field('Food (optional)'), 'grandma');
    await tap(tester, find.text('Grandma\'s stew'));
    await type(tester, field('Amount in g (optional)'), '200');
    expect(text(tester, 'Calories (kcal)'), '300');
  });

  testWidgets('entries can be changed, deleted and brought back', (tester) async {
    await StorageService.saveCalories(CalorieEntry(daysAgo(0), 500));
    await StorageService.saveFoods([FoodEntry(day: daysAgo(0), meal: MealKind.breakfast, name: 'egg', grams: 100, kcal: 155, protein: 12.6)]);
    await startApp(tester);
    expect(find.text('655'), findsOneWidget);
    await tap(tester, find.byTooltip('Everything eaten'));
    expect([find.text('655'), find.text('2 eggs • 13 g protein'), find.text('Without a meal')], everyElement(findsOneWidget));

    await tap(tester, find.text('egg'));
    await type(tester, field('How many'), '3');
    await tap(tester, find.text('Save'));
    expect(find.text('733'), findsOneWidget);
    await tap(tester, find.byTooltip('Delete egg'));
    expect(find.text('500'), findsOneWidget);
    await tap(tester, find.text('Undo'));
    expect(find.text('733'), findsOneWidget);

    // the number for the whole day becomes a normal entry
    await tap(tester, find.text('Calories'));
    await tap(tester, find.widgetWithText(ChoiceChip, 'Lunch'));
    await type(tester, field('Calories (kcal)'), '600');
    await tap(tester, find.text('Save'));
    expect(find.text('Without a meal'), findsNothing);
    expect((await StorageService.getCalories()).single.kcal, 833);
    expect((await StorageService.getFoods()).any((food) => food.isTotal), isFalse);
  });

  testWidgets('breakfast of yesterday takes three taps', (tester) async {
    await StorageService.saveFoods([
      FoodEntry(day: daysAgo(1), meal: MealKind.breakfast, name: 'egg', grams: 100, kcal: 155, protein: 12.6),
      FoodEntry(day: daysAgo(1), meal: MealKind.breakfast, name: 'banana', grams: 118, kcal: 105, protein: 1.3),
    ]);
    await startApp(tester);
    await tap(tester, find.byTooltip('Log food'));
    await tap(tester, find.widgetWithText(ChoiceChip, 'Breakfast'));
    await tap(tester, find.text('Like yesterday, 260 kcal'));
    expect(find.text('260'), findsWidgets);
    expect((await StorageService.getFoods()).map((food) => food.name), ['egg', 'banana', 'egg', 'banana']);

    await tap(tester, find.byTooltip('Everything eaten'));
    await tap(tester, find.byTooltip('Day before'));
    await tap(tester, find.byTooltip('Log breakfast again today'));
    expect((await StorageService.getCalories()).last.kcal, 520);
    await tap(tester, find.text('Undo'));
    expect((await StorageService.getCalories()).last.kcal, 260);
  });

  testWidgets('the protein goal follows the weight until it is changed', (tester) async {
    await StorageService.saveFoods([FoodEntry(day: daysAgo(0), name: 'egg', kcal: 155, protein: 12.6)]);
    await StorageService.upsertDatedWeight(WeightEntry(daysAgo(0), 80));
    await startApp(tester);
    await tap(tester, find.text('13 of 130 g'));
    await type(tester, field('Per day (g)'), '0');
    await tap(tester, find.text('Save'));
    expect(find.text('Enter a number up to 500'), findsOneWidget);
    await type(tester, field('Per day (g)'), '150');
    await tap(tester, find.text('Save'));
    expect(find.text('13 of 150 g'), findsOneWidget);
    await tap(tester, find.text('13 of 150 g'));
    await tap(tester, find.text('Recommended: 130 g'));
    await tap(tester, find.text('Save'));
    expect(await StorageService.getProteinGoal(), isNull);

    await StorageService.saveProfile(BodyProfile(birthDate: DateTime(DateTime.now().year - 15)));
    await tester.pumpWidget(const SizedBox());
    await startApp(tester);
    expect(find.text('13 g'), findsOneWidget, reason: 'no goal for young people');
  });
}
