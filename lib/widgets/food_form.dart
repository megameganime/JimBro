import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/calorie_stats.dart';
import 'package:jim_bro/logic/food_log.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/weight_trend.dart' show daysBetween;
import 'package:jim_bro/models/calorie_entry.dart';
import 'package:jim_bro/models/food_entry.dart';
import 'package:jim_bro/models/meal.dart';
import 'package:jim_bro/models/product.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart' show textOrNull;
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/product_dialog.dart';
import 'package:jim_bro/widgets/suggest_field.dart';

/// Lets the user log what they ate on [day], or change an [entry]. The calories alone are enough.
/// Returns whether anything changed.
Future<bool> showFoodForm(BuildContext context, CaloriePlan plan, {FoodEntry? entry, DateTime? day}) async {
  final unit = await StorageService.getUnit();
  if (!context.mounted) return false;
  final saved = await showGlassDialog<bool>(
    context: context,
    builder: (_) => _FoodForm(plan: plan, unit: unit, entry: entry, day: entry?.day ?? day ?? DateTime.now()),
  );
  return saved ?? false;
}

class _FoodForm extends StatefulWidget {
  final CaloriePlan plan;
  final WeightUnit unit;
  final FoodEntry? entry;
  final DateTime day;

  const _FoodForm({required this.plan, required this.unit, required this.entry, required this.day});

  @override
  State<_FoodForm> createState() => _FoodFormState();
}

class _FoodFormState extends State<_FoodForm> {
  late final FoodLog _log = FoodLog(widget.plan.foods);
  late final _name = TextEditingController(text: widget.entry?.name);
  late final _amount = TextEditingController();
  late final _kcal = TextEditingController(text: widget.entry?.kcal.toString());
  late final _protein = TextEditingController(text: _format(widget.entry?.protein));
  late DateTime _day = widget.day;
  late MealKind? _meal = widget.entry == null ? mealAt(_minutesNow, widget.plan.meals) : widget.entry!.meal;
  late KnownFood? _food = _log.find(_name.text);
  String? _amountError, _kcalError, _proteinError;

  /// What the user scanned, to remember what they enter for it.
  ScannedFood? _scanned;

  static int get _minutesNow => TimeOfDay.now().hour * 60 + TimeOfDay.now().minute;

  static String _format(double? grams) =>
      grams == null ? '' : Formats.decimal(grams, (grams - grams.round()).abs() < 0.05 ? 0 : 1);

  @override
  void initState() {
    super.initState();
    _showAmount(widget.entry?.grams);
  }

  @override
  void dispose() {
    for (final controller in [_name, _amount, _kcal, _protein]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _showAmount(double? grams) => _amount.text = grams == null
      ? ''
      : switch (_food?.piece) {
          final piece? => widget.unit.formatCount(grams / piece.grams),
          null => _format(widget.unit.fromGrams(grams)),
        };

  /// The typed amount in grams, or null without a valid one.
  double? get _grams {
    final value = tryParseDecimal(_amount.text);
    if (value == null || value == 0) return null;
    final piece = _food?.piece;
    return piece == null ? widget.unit.toGrams(value) : value * piece.grams;
  }

  Future<void> _scan() async {
    final scanned = await showProductDialog(context);
    if (scanned == null || !mounted) return;
    final product = scanned.product;
    setState(() {
      _scanned = scanned;
      if (product == null) return;
      _name.text = product.name;
      _fillIn(_log.findProduct(product));
    });
  }

  void _changeName(String text) {
    final food = _log.find(text), before = _food;
    if (text.trim().isEmpty) {
      _scanned = null;
    } else if (_scanned?.product != null) {
      if (food == null) return; // a better name for the same product
      _scanned = null;
    }
    if (food?.name == before?.name) return;
    setState(() => _fillIn(food));
  }

  void _fillIn(KnownFood? food) {
    _food = food;
    // without a food, these belonged to another one
    _showAmount(food?.grams);
    _kcal.text = '${food?.kcal ?? ''}';
    _protein.text = _format(food?.protein);
  }

  /// Remembers the [name] and values of what was scanned.
  Future<void> _saveProduct(String name, double? grams, int kcal, double? protein) async {
    final scanned = _scanned, food = _food, before = scanned?.product;
    if (scanned == null) return;
    double? per100g(num? value) => grams == null || value == null ? null : value * 100 / grams;
    // what wasn't changed is more exact than what was rounded for this amount
    final sameKcal = grams != null && food?.kcalOf(grams) == kcal;
    final sameProtein = grams != null && _format(food?.proteinOf(grams)) == _format(protein);
    await StorageService.saveProduct(Product(
      barcode: scanned.barcode,
      name: name,
      kcal: sameKcal || grams == null ? before?.kcal ?? per100g(kcal) : per100g(kcal),
      protein: sameProtein || grams == null ? before?.protein ?? per100g(protein) : per100g(protein),
      serving: before?.serving ?? grams,
      isLookedUp: before?.isLookedUp ?? false,
    ));
  }

  void _changeAmount(String _) {
    final food = _food, grams = _grams;
    if (food == null || grams == null) return;
    if (food.kcalOf(grams) case final kcal?) _kcal.text = '$kcal';
    if (food.proteinOf(grams) case final protein?) _protein.text = _format(protein);
  }

  int? _minutesFor(DateTime day) => DateUtils.isSameDay(day, DateTime.now()) ? _minutesNow : null;

  Future<void> _close() async {
    await Reminders.instance.update();
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _save() async {
    final entry = widget.entry, kcal = tryParseCalories(_kcal.text) ?? 0;
    final amountText = _amount.text.trim(), proteinText = _protein.text.trim();
    final protein = proteinText.isEmpty ? null : tryParseDecimal(proteinText);
    setState(() {
      _kcalError = kcal == 0 ? 'Enter a valid number' : null;
      _amountError = amountText.isNotEmpty && _grams == null ? 'Enter a valid number' : null;
      _proteinError = proteinText.isNotEmpty && (protein == null || protein > 1000) ? 'Enter a valid number' : null;
    });
    if (_kcalError != null || _amountError != null || _proteinError != null) return;
    if (entry != null && entry.isTotal) await StorageService.saveCalories(CalorieEntry(entry.day, 0));
    // a scanned product may have got a better name
    final typed = textOrNull(_name.text), name = _scanned == null ? _food?.name ?? typed : _log.find(_name.text)?.name ?? typed;
    if (name != null) await _saveProduct(name, _grams, kcal, protein);
    await StorageService.saveFoods([
      FoodEntry(
        id: entry?.id,
        day: _day,
        minutes: entry != null && DateUtils.isSameDay(entry.day, _day) ? entry.minutes : _minutesFor(_day),
        meal: _meal,
        name: name,
        grams: name == null ? null : _grams,
        kcal: kcal,
        protein: protein,
      ),
    ]);
    await _close();
  }

  Future<void> _logAgain(List<FoodEntry> foods) async {
    await StorageService.saveFoods([for (final food in foods) food.again(day: _day, minutes: _minutesFor(_day))]);
    await _close();
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry, meal = _meal, hasName = _name.text.trim().isNotEmpty;
    final last = entry == null && meal != null ? _log.lastMeal(meal, _day) : null;
    final recent = {for (final food in widget.plan.foods.reversed.take(20)) '${food.kcal}'};
    return GlassDialog(
      title: Text(entry == null ? 'Log food' : 'Edit food'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(width: 400),
          DayTile(day: _day, onChanged: (day) => setState(() => _day = day)),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final kind in MealKind.values)
                ChoiceChip(
                  label: Text(kind.label),
                  selected: kind == meal,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _meal = kind),
                ),
            ],
          ),
          if (last != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.replay, size: 18),
              label: Text(
                'Like ${daysBetween(last.day, DateTime.now()) == 1 ? 'yesterday' : Formats.shortDate(last.day)}, ${last.kcal} kcal',
              ),
              onPressed: () => _logAgain(last.foods),
            ),
          ],
          const SizedBox(height: 14),
          SuggestField(
            controller: _name,
            options: _log.names,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Food (optional)',
              helperText: _scanned?.product?.isLookedUp ?? false ? 'From Open Food Facts' : null,
              suffixIcon: IconButton(tooltip: 'Scan a barcode', icon: const Icon(Icons.qr_code_scanner), onPressed: _scan),
            ),
            onChanged: (text) {
              _changeName(text);
              setState(() {}); // the amount belongs to a food
            },
          ),
          if (hasName) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: _food?.piece != null ? 'How many' : 'Amount in ${widget.unit.foodLabel} (optional)',
                errorText: _amountError,
              ),
              onChanged: _changeAmount,
            ),
          ],
          const SizedBox(height: 10),
          SuggestField(
            controller: _kcal,
            options: recent,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'Calories (kcal)', errorText: _kcalError),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _protein,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Protein in g (optional)', errorText: _proteinError),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
