import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/food.dart';
import 'package:jim_bro/models/meal_choices.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/dish_form.dart';
import 'package:jim_bro/widgets/glass.dart';

/// What may be suggested to eat: what to leave out, the user's own dishes, and the hidden ones.
class FoodChoicesPage extends StatefulWidget {
  const FoodChoicesPage({super.key});

  @override
  State<FoodChoicesPage> createState() => _FoodChoicesPageState();
}

class _FoodChoicesPageState extends State<FoodChoicesPage> {
  MealChoices? _choices;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final choices = await StorageService.getMealChoices();
    if (mounted) setState(() => _choices = choices);
  }

  Future<void> _change(Future<void> Function() change) async {
    await change();
    // the planned ones name a dish
    await Reminders.instance.update();
    if (mounted) await _load();
  }

  /// Leaves out [marks], or allows [allowed] again.
  Future<void> _leaveOut(MealChoices choices, bool leaveOut, Set<FoodMark> marks, [Set<FoodMark>? allowed]) =>
      _change(() => StorageService.saveLeftOut(
          leaveOut ? choices.leftOut.union(marks) : choices.leftOut.difference(allowed ?? marks)));

  Future<void> _editDish(MealChoices choices, [OwnDish? own]) async {
    if (await showDishForm(context, choices, own: own)) await _load();
  }

  Future<void> _deleteDish(OwnDish own) async {
    await _change(() => StorageService.deleteOwnDish(own.id!));
    if (!mounted) return;
    offerUndo(context, own.dish.name, () => _change(() => StorageService.saveOwnDish(own)));
  }

  @override
  Widget build(BuildContext context) {
    final choices = _choices;
    return GlassScaffold(
      appBar: glassAppBar(context, title: const Text('Food choices')),
      body: Builder(
        builder: (context) => ListView(
          padding: glassPagePadding(context, maxWidth: 720),
          children: [
            if (choices != null) ...[
              _buildLeftOut(choices),
              const SizedBox(height: 16),
              _buildOwn(choices),
              if (choices.hidden.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildHidden(choices),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLeftOut(MealChoices choices) {
    final leftOut = choices.leftOut;
    Widget chip(String label, Set<FoodMark> marks, [Set<FoodMark>? allowed]) => FilterChip(
          label: Text(label),
          selected: leftOut.containsAll(marks),
          onSelected: (selected) => _leaveOut(choices, selected, marks, allowed),
        );
    return GlassCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('Leave out'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                chip('Vegetarian', FoodMark.vegetarian),
                chip('Vegan', FoodMark.vegan, FoodMark.vegan.difference(FoodMark.vegetarian)),
              ],
            ),
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final mark in FoodMark.values) chip(mark.label, {mark})],
            ),
            const SizedBox(height: 12),
            Text(
              'Products differ and can contain traces, which the app can’t know. With an allergy, always read the label.',
              style: TextStyle(fontSize: 13, color: context.palette.ink2, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOwn(MealChoices choices) {
    final p = context.palette;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: SectionTitle('My dishes')),
              IconButton(tooltip: 'Add dish', icon: const Icon(Icons.add), onPressed: () => _editDish(choices)),
            ],
          ),
          for (final own in choices.own)
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _editDish(choices, own),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(own.dish.name, style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
                          Text(
                            '${own.dish.kcal} kcal • ${own.meals.map((kind) => kind.label).join(', ')}',
                            style: TextStyle(fontSize: 13, color: p.ink2),
                          ),
                          if (!own.dish.isFreeOf(choices.leftOut))
                            Text('Contains something you leave out', style: TextStyle(fontSize: 13, color: p.red)),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete ${own.dish.name}',
                  onPressed: () => _deleteDish(own),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildHidden(MealChoices choices) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Not suggested'),
          const SizedBox(height: 4),
          for (final name in choices.hidden)
            Row(
              children: [
                Expanded(child: Text(name, style: TextStyle(color: context.palette.ink))),
                IconButton(
                  icon: const Icon(Icons.undo),
                  tooltip: 'Suggest $name again',
                  onPressed: () => _change(() => StorageService.showDish(name)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
