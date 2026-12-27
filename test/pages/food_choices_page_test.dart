import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/food.dart';
import 'package:jim_bro/models/meal.dart';

import '../helpers.dart';

void main() {
  setUpAll(loadFonts);
  setUp(useEmptyApp);

  Future<void> openMeals(WidgetTester tester) async {
    await StorageService.saveMealTimes([const MealTime(MealKind.lunch, 23 * 60 + 59)]);
    await StorageService.saveCalorieGoal(700);
    await startApp(tester);
    await tap(tester, find.text('What to eat'));
  }

  testWidgets('shortcuts leave out several foods at once', (tester) async {
    await openMeals(tester);
    await tap(tester, find.byTooltip('Food choices'));
    await tap(tester, find.widgetWithText(FilterChip, 'Vegan'));
    expect((await StorageService.getMealChoices()).leftOut, FoodMark.vegan);
    await tap(tester, find.widgetWithText(FilterChip, 'Vegan'));
    expect((await StorageService.getMealChoices()).leftOut, FoodMark.vegetarian);
    await tap(tester, find.widgetWithText(FilterChip, 'Vegetarian'));
    await tap(tester, find.widgetWithText(FilterChip, 'Nuts and peanuts'));
    expect((await StorageService.getMealChoices()).leftOut, {FoodMark.nuts});
    expect(find.textContaining('always read the label'), findsOneWidget);
  });

  testWidgets('a dish can be hidden and brought back', (tester) async {
    await openMeals(tester);
    final hide = find.byIcon(Icons.not_interested).first;
    final name = find.byWidgetPredicate((widget) => widget is IconButton && (widget.tooltip?.startsWith('Don’t suggest') ?? false));
    final dish = tester.widget<IconButton>(name.first).tooltip!.replaceAll('Don’t suggest ', '').replaceAll(' again', '');
    await tap(tester, hide);
    expect(find.text(dish), findsNothing);
    await tap(tester, find.text('Undo'));
    expect(find.text(dish), findsOneWidget);
    await tap(tester, find.byTooltip('Don’t suggest $dish again'));
    await tap(tester, find.byTooltip('Food choices'));
    expect(find.text('Not suggested'), findsOneWidget);
    await tap(tester, find.byTooltip('Suggest $dish again'));
    expect(find.text('Not suggested'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(dish), findsOneWidget);
  });

  testWidgets('own dishes are made of the foods in the app', (tester) async {
    await openMeals(tester);
    await tap(tester, find.byTooltip('Food choices'));
    await tap(tester, find.byTooltip('Add dish'));
    await type(tester, field('Name'), 'chicken with rice and broccoli');
    await tap(tester, find.text('Save'));
    expect(find.text('There is already a dish with this name'), findsOneWidget);
    expect(find.text('Choose at least one meal.'), findsOneWidget);
    await type(tester, field('Name'), 'Egg fried rice');
    await tap(tester, find.widgetWithText(FilterChip, 'Lunch'));
    await type(tester, field('Food'), 'egg fried');
    await type(tester, field('Amount in g'), '0');
    await tap(tester, find.text('Save'));
    expect([find.text('Choose a food from the list'), find.text('Enter a valid number')], everyElement(findsOneWidget));
    await type(tester, field('Food'), 'egg');
    await type(tester, field('How many'), '2');
    await tap(tester, find.text('Add food'));
    await type(tester, field('Food').last, 'cooked rice');
    await type(tester, field('Amount in g'), '200');
    expect(find.text('415 kcal • 18 g protein'), findsOneWidget);
    await tap(tester, find.text('Save'));
    expect(find.text('415 kcal • Lunch'), findsOneWidget);

    await tap(tester, find.widgetWithText(FilterChip, 'Eggs'));
    expect(find.text('Contains something you leave out'), findsOneWidget);
    await tap(tester, find.widgetWithText(FilterChip, 'Eggs'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byTooltip('Edit Egg fried rice'), 100, scrollable: find.byType(Scrollable).first);
    await tap(tester, find.byTooltip('Edit Egg fried rice'));
    await tap(tester, find.byTooltip('Remove egg'));
    await tap(tester, find.text('Save'));
    final own = (await StorageService.getMealChoices()).own.single;
    expect([own.dish.kcal, own.meals], [260, {MealKind.lunch}]);

    await tap(tester, find.byTooltip('Food choices'));
    await tap(tester, find.byTooltip('Delete Egg fried rice'));
    expect(find.text('Egg fried rice'), findsNothing);
    await tap(tester, find.text('Undo'));
    expect(find.text('Egg fried rice'), findsOneWidget);
  });
}
