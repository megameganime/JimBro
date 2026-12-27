import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/food_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/food_form.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/protein_row.dart';
import 'package:jim_bro/widgets/trend_chart.dart';
import 'package:jim_bro/widgets/week_switcher.dart';

/// Everything eaten on a day, by meal.
class FoodPage extends StatefulWidget {
  const FoodPage({super.key});

  @override
  State<FoodPage> createState() => _FoodPageState();
}

class _FoodPageState extends State<FoodPage> {
  CaloriePlan? _plan;
  WeightUnit _unit = WeightUnit.kg;
  int _daysAgo = 0;

  DateTime get _day {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - _daysAgo);
  }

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

  Future<void> _reload() async {
    await Reminders.instance.update();
    if (mounted) await _load();
  }

  Future<void> _edit(CaloriePlan plan, [FoodEntry? entry]) async {
    if (await showFoodForm(context, plan, entry: entry, day: _day)) await _load();
  }

  Future<void> _delete(FoodEntry entry) async {
    final Future<void> Function() undo;
    if (entry.isTotal) {
      await StorageService.saveCalories(CalorieEntry(entry.day, 0));
      undo = () => StorageService.saveCalories(CalorieEntry(entry.day, entry.kcal));
    } else {
      await StorageService.deleteFoods([entry.id!]);
      undo = () => StorageService.saveFoods([entry]);
    }
    await _reload();
    if (!mounted) return;
    offerUndo(context, entry.name ?? '${entry.kcal} kcal', () async {
      await undo();
      await _reload();
    });
  }

  Future<void> _logAgain(List<FoodEntry> foods) async {
    final messenger = ScaffoldMessenger.of(context), now = TimeOfDay.now();
    final ids = await StorageService.saveFoods([
      for (final food in foods) food.again(day: DateTime.now(), minutes: now.hour * 60 + now.minute),
    ]);
    await _reload();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Logged ${_sum(foods)} kcal for today'),
        persist: false,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await StorageService.deleteFoods(ids);
            await _reload();
          },
        ),
      ));
  }

  static int _sum(List<FoodEntry> foods) => foods.fold(0, (sum, food) => sum + food.kcal);

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    return GlassScaffold(
      appBar: glassAppBar(
        context,
        title: const Text('Food'),
        actions: [
          if (plan != null) IconButton(tooltip: 'Log food', icon: const Icon(Icons.add), onPressed: () => _edit(plan)),
        ],
      ),
      body: Builder(
        builder: (context) => ListView(
          padding: glassPagePadding(context, maxWidth: 720),
          children: [if (plan != null) ..._buildDay(plan)],
        ),
      ),
    );
  }

  List<Widget> _buildDay(CaloriePlan plan) {
    final foods = plan.foods.where((food) => DateUtils.isSameDay(food.day, _day)).toList();
    return [
      GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PeriodSwitcher(
              period: 'Day',
              label: switch (_daysAgo) { 0 => 'Today', 1 => 'Yesterday', _ => Formats.date(_day) },
              onBefore: () => setState(() => _daysAgo++),
              onAfter: _daysAgo == 0 ? null : () => setState(() => _daysAgo--),
            ),
            TrendValue(value: '${_sum(foods)}', unit: 'kcal'),
            ProteinRow(plan: plan, day: _day, onChanged: _load),
          ],
        ),
      ),
      for (final meal in <MealKind?>[...MealKind.values, null])
        if (foods.where((food) => food.meal == meal).toList() case final eaten when eaten.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildMeal(plan, meal, eaten),
        ],
    ];
  }

  Widget _buildMeal(CaloriePlan plan, MealKind? meal, List<FoodEntry> foods) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: SectionTitle(meal?.label ?? 'Without a meal', eyebrow: '${_sum(foods)} kcal')),
              if (_daysAgo > 0 && meal != null)
                CardAction(icon: Icons.replay, tooltip: 'Log ${meal.label.toLowerCase()} again today', onTap: () => _logAgain(foods)),
            ],
          ),
          const SizedBox(height: 4),
          for (final food in foods) _buildFood(plan, food),
        ],
      ),
    );
  }

  Widget _buildFood(CaloriePlan plan, FoodEntry food) {
    final p = context.palette, protein = food.protein;
    final details = [
      ?food.describeAmount(_unit),
      if (protein != null) '${protein.round()} g protein',
    ].join(' • ');
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _edit(plan, food),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [
                        Text(food.name ?? 'Calories', style: TextStyle(color: p.ink)),
                        Text('${food.kcal} kcal', style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
                      ],
                    ),
                  ),
                  if (details.isNotEmpty) Text(details, style: TextStyle(fontSize: 13, color: p.ink2)),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Delete ${food.name ?? 'calories'}',
          onPressed: () => _delete(food),
        ),
      ],
    );
  }
}
