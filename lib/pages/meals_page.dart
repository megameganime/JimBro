import 'package:flutter/material.dart';
import 'package:jim_bro/data/dishes.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/models/food.dart';
import 'package:jim_bro/models/food_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/meal_choices.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/calorie_goal_dialog.dart';
import 'package:jim_bro/widgets/dish_form.dart';
import 'package:jim_bro/widgets/day_change.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

/// Suggests how much to eat at the next meals, and dishes with that many calories.
class MealsPage extends StatefulWidget {
  const MealsPage({super.key});

  @override
  State<MealsPage> createState() => _MealsPageState();
}

class _MealsPageState extends State<MealsPage> with DayChange {
  CaloriePlan? _plan;
  WeightUnit _unit = WeightUnit.kg;
  MealTime? _selected;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void onNewDay(DateTime lastDay) => _load();

  Future<void> _load() async {
    final plan = await StorageService.getCaloriePlan();
    final unit = await StorageService.getUnit();
    if (!mounted) return;
    setState(() {
      _plan = plan;
      _unit = unit;
    });
  }

  Future<void> _reload() async {
    await Reminders.instance.update();
    if (mounted) await _load();
  }

  Future<void> _logDish(Dish dish, MealKind meal) async {
    final now = DateTime.now();
    final foods = [
      for (final portion in dish.portions)
        FoodEntry(
          day: now,
          minutes: now.hour * 60 + now.minute,
          meal: meal,
          name: portion.food.name,
          grams: portion.grams,
          kcal: portion.kcal.round(),
          protein: portion.protein,
        ),
    ];
    final ids = await StorageService.saveFoods(foods);
    await _reload();
    if (!mounted) return;
    showUndo(context, 'Logged ${foods.fold(0, (sum, food) => sum + food.kcal)} kcal', () async {
      await StorageService.deleteFoods(ids);
      await _reload();
    });
  }

  Future<void> _hideDish(String name) async {
    await StorageService.hideDish(name);
    await _reload();
    if (!mounted) return;
    showUndo(context, '$name won’t be suggested again', () async {
      await StorageService.showDish(name);
      await _reload();
    });
  }

  Future<void> _editDish(OwnDish own, MealChoices choices) async {
    if (await showDishForm(context, choices, own: own)) await _load();
  }

  Future<void> _openChoices() async {
    await Navigator.of(context).pushNamed('/food-choices');
    if (mounted) await _load();
  }

  Future<void> _setGoal(CaloriePlan plan) async {
    if (await showCalorieGoalDialog(context, goal: plan.goal, recommended: plan.analysis.recommendedCalories)) await _load();
  }

  Future<void> _openStats() async {
    await Navigator.of(context).pushNamed('/stats');
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    return GlassScaffold(
      appBar: glassAppBar(
        context,
        title: const Text('What to eat'),
        actions: [IconButton(tooltip: 'Food choices', icon: const Icon(Icons.tune), onPressed: _openChoices)],
      ),
      body: Builder(
        builder: (context) => ListView(
          padding: glassPagePadding(context, maxWidth: 720),
          children: [
            if (plan != null)
              if (plan.target == null) _buildNoTarget(plan) else ..._buildPlan(plan),
          ],
        ),
      ),
    );
  }

  Widget _buildNoTarget(CaloriePlan plan) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Set a calorie goal, or add your body details to get a recommended one.',
            style: TextStyle(fontSize: 16, color: context.palette.ink2, height: 1.4),
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: () => _setGoal(plan), child: const Text('Set calorie goal')),
          const SizedBox(height: 8),
          TextButton(onPressed: _openStats, child: const Text('Add body details')),
        ],
      ),
    );
  }

  List<Widget> _buildPlan(CaloriePlan plan) {
    final left = plan.left!, budget = plan.budget!;
    final goal = '${plan.goal == null ? 'Recommended' : 'Goal'} ${plan.target}';
    final burned = plan.burnedToday, extra = plan.extraBurnedToday;
    final meals = plan.mealsLeft;
    final selected = meals.where((entry) => entry.meal == _selected).firstOrNull ?? meals.firstOrNull;
    return [
      GlassCard(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('Today'),
              TrendValue(value: '${left.abs()}', unit: left < 0 ? 'kcal over' : 'kcal left'),
              GoalProgress(
                value: plan.eatenToday / budget,
                semanticLabel: 'Calories eaten today compared to the goal',
                start: 'Eaten ${plan.eatenToday} kcal',
                state: '${(plan.eatenToday / budget * 100).round()}%',
                end: extra == 0 ? '$goal kcal' : '$goal + $extra ${extra < burned ? 'of $burned ' : ''}burned',
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      if (selected != null) ...[
        if (meals.length > 1) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (:meal, kcal: _) in meals)
                ChoiceChip(
                  label: Text('${meal.kind.label} ${_formatTime(meal.minutes)}'),
                  selected: meal == selected.meal,
                  showCheckmark: false,
                  shape: const StadiumBorder(),
                  onSelected: (_) => setState(() => _selected = meal),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        _buildDishes(plan, selected.meal, selected.kcal),
      ],
    ];
  }

  String _formatTime(int minutes) => TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);

  Widget _buildDishes(CaloriePlan plan, MealTime meal, int kcal) {
    final p = context.palette, choices = plan.choices;
    final suggested = suggestDishes(meal.kind, kcal, plan.now, choices: choices);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('About $kcal kcal', eyebrow: meal.kind.label),
          const SizedBox(height: 4),
          if (suggested.isEmpty) ...[
            const SizedBox(height: 4),
            Text(
              dishes[meal.kind]!.any(choices.suits) ? 'No single dish has that many calories.' : 'No dish fits your choices.',
              style: TextStyle(color: p.ink2),
            ),
          ],
          for (final (i, dish) in suggested.indexed) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dish.name, style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
                        const SizedBox(height: 2),
                        Text('${dish.kcal} kcal • ${dish.protein.round()} g protein', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: p.green)),
                        const SizedBox(height: 2),
                        Text(dish.describe(_unit), style: TextStyle(fontSize: 13, color: p.ink2, height: 1.35)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        tooltip: 'Log ${dish.name}',
                        onPressed: () => _logDish(dish, meal.kind),
                      ),
                      if (choices.own.where((own) => own.dish.name == dish.name).firstOrNull case final own?)
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          tooltip: 'Edit ${dish.name}',
                          onPressed: () => _editDish(own, choices),
                        )
                      else
                        IconButton(
                          icon: const Icon(Icons.not_interested),
                          tooltip: 'Don’t suggest ${dish.name} again',
                          onPressed: () => _hideDish(dish.name),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
