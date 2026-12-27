import 'package:flutter/material.dart';
import 'package:jim_bro/data/dishes.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/calorie_goal_dialog.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

/// Suggests how much to eat at the next meals, and dishes with that many calories.
class MealsPage extends StatefulWidget {
  const MealsPage({super.key});

  @override
  State<MealsPage> createState() => _MealsPageState();
}

class _MealsPageState extends State<MealsPage> {
  CaloriePlan? _plan;
  WeightUnit _unit = WeightUnit.kg;
  MealTime? _selected;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final plan = await StorageService.getCaloriePlan();
    final unit = await StorageService.getUnit();
    if (!mounted) return;
    setState(() {
      _plan = plan;
      _unit = unit;
    });
  }

  Future<void> _saveEaten(int kcal) async {
    await StorageService.saveCalories(CalorieEntry(DateTime.now(), kcal));
    await Reminders.instance.update();
    if (mounted) await _load();
  }

  Future<void> _logDish(Dish dish, int eatenBefore) async {
    final messenger = ScaffoldMessenger.of(context);
    await _saveEaten(eatenBefore + dish.kcal);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Logged ${dish.kcal} kcal'),
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: () => _saveEaten(eatenBefore)),
      ));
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
      appBar: glassAppBar(context, title: const Text('What to eat')),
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
    final p = context.palette;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('About $kcal kcal', eyebrow: meal.kind.label),
          const SizedBox(height: 4),
          for (final (i, dish) in suggestDishes(meal.kind, kcal, plan.now).indexed) ...[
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
                        Text('${dish.kcal} kcal', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: p.green)),
                        const SizedBox(height: 2),
                        Text(dish.describe(_unit), style: TextStyle(fontSize: 13, color: p.ink2, height: 1.35)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: 'Log ${dish.name}',
                    onPressed: () => _logDish(dish, plan.eatenToday),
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
