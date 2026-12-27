import 'package:flutter/material.dart';
import 'package:jim_bro/data/dishes.dart';
import 'package:jim_bro/data/foods.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/food.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/meal_choices.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/suggest_field.dart';

/// Lets the user add a dish made of the foods in the app, or change their [own]. Returns whether
/// anything changed.
Future<bool> showDishForm(BuildContext context, MealChoices choices, {OwnDish? own}) async {
  final unit = await StorageService.getUnit();
  if (!context.mounted) return false;
  final saved = await showGlassDialog<bool>(
    context: context,
    // a tap next to it would lose everything that was typed
    barrierDismissible: false,
    builder: (_) => _DishForm(choices: choices, unit: unit, own: own),
  );
  return saved ?? false;
}

class _Ingredient {
  final TextEditingController name, amount;
  String? nameError, amountError;

  _Ingredient([String name = '', String amount = ''])
      : name = TextEditingController(text: name),
        amount = TextEditingController(text: amount);

  Food? get food => Foods.find(name.text);
  bool get isEmpty => name.text.trim().isEmpty && amount.text.trim().isEmpty;

  /// Null until both fields are valid.
  Portion? portion(WeightUnit unit) {
    final food = this.food, value = tryParseDecimal(amount.text);
    if (food == null || value == null || value == 0) return null;
    return Portion(food, value * (food.piece?.grams ?? unit.toGrams(1)));
  }

  void dispose() {
    name.dispose();
    amount.dispose();
  }
}

class _DishForm extends StatefulWidget {
  final MealChoices choices;
  final WeightUnit unit;
  final OwnDish? own;

  const _DishForm({required this.choices, required this.unit, required this.own});

  @override
  State<_DishForm> createState() => _DishFormState();
}

class _DishFormState extends State<_DishForm> {
  late final _name = TextEditingController(text: widget.own?.dish.name);
  late final Set<MealKind> _meals = {...?widget.own?.meals};
  late final List<_Ingredient> _ingredients = [
    for (final portion in widget.own?.dish.portions ?? const <Portion>[]) _Ingredient(portion.food.name, _format(portion)),
    if (widget.own == null) _Ingredient(),
  ];
  // their fields are still on the screen when they are removed
  final _removed = <_Ingredient>[];
  String? _nameError, _error;

  static final _foodNames = [for (final food in Foods.all) food.name];

  String _format(Portion portion) => switch (portion.food.piece) {
        final piece? => widget.unit.formatCount(portion.grams / piece.grams),
        null => Formats.decimal(widget.unit.fromGrams(portion.grams), widget.unit == WeightUnit.kg ? 0 : 1),
      };

  @override
  void dispose() {
    _name.dispose();
    for (final ingredient in [..._ingredients, ..._removed]) {
      ingredient.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim(), used = _ingredients.where((ingredient) => !ingredient.isEmpty).toList();
    final names = {...dishNames, for (final own in widget.choices.own) if (own.id != widget.own?.id) own.dish.name};
    setState(() {
      _nameError = name.isEmpty
          ? 'Enter a name'
          : names.any((other) => other.toLowerCase() == name.toLowerCase())
              ? 'There is already a dish with this name'
              : null;
      for (final ingredient in used) {
        final value = tryParseDecimal(ingredient.amount.text);
        ingredient.nameError = ingredient.food == null ? 'Choose a food from the list' : null;
        ingredient.amountError = value == null || value == 0 ? 'Enter a valid number' : null;
      }
      _error = _meals.isEmpty
          ? 'Choose at least one meal.'
          : used.isEmpty
              ? 'Add at least one food.'
              : null;
    });
    final portions = [for (final ingredient in used) ?ingredient.portion(widget.unit)];
    if (_nameError != null || _error != null || portions.length < used.length) return;
    await StorageService.saveOwnDish((id: widget.own?.id, meals: _meals, dish: Dish(name, portions)));
    await Reminders.instance.update();
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dish = Dish('', [for (final ingredient in _ingredients) ?ingredient.portion(widget.unit)]);
    return GlassDialog(
      title: Text(widget.own == null ? 'New dish' : 'Edit dish'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 400),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: 'Name', errorText: _nameError, errorMaxLines: 3),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final kind in MealKind.values)
                FilterChip(
                  label: Text(kind.label),
                  selected: _meals.contains(kind),
                  onSelected: (selected) => setState(() => selected ? _meals.add(kind) : _meals.remove(kind)),
                ),
            ],
          ),
          for (final ingredient in _ingredients) _buildIngredient(ingredient),
          const SizedBox(height: 8),
          TextButton.icon(
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add food'),
            onPressed: () => setState(() => _ingredients.add(_Ingredient())),
          ),
          if (dish.portions.isNotEmpty)
            Text('${dish.kcal} kcal • ${dish.protein.round()} g protein',
                style: TextStyle(fontWeight: FontWeight.bold, color: p.green)),
          if (_error case final error?) ...[
            const SizedBox(height: 8),
            Text(error, style: TextStyle(color: p.red)),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }

  Widget _buildIngredient(_Ingredient ingredient) {
    return Padding(
      key: ObjectKey(ingredient),
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        children: [
          SuggestField(
            controller: ingredient.name,
            options: _foodNames,
            decoration: InputDecoration(labelText: 'Food', errorText: ingredient.nameError, errorMaxLines: 3),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ingredient.amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: ingredient.food?.piece != null ? 'How many' : 'Amount in ${widget.unit.foodLabel}',
                    errorText: ingredient.amountError,
                    errorMaxLines: 3,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Remove ${ingredient.name.text.trim().isEmpty ? 'food' : ingredient.name.text.trim()}',
                onPressed: () => setState(() {
                  _ingredients.remove(ingredient);
                  _removed.add(ingredient);
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
