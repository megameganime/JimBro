import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/plates.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

/// What the user chose: another [weight], or [warmUps] to do first.
typedef PlatesChoice = ({double? weight, List<SetEntry>? warmUps});

/// Shows which plates make up [weight], which is in [unit]. Offers warm-up sets if [offerWarmUps].
Future<PlatesChoice?> showPlates(
  BuildContext context, {
  required double weight,
  required WeightUnit unit,
  required bool offerWarmUps,
}) async {
  var setup = await StorageService.getBarSetup(unit);
  if (!context.mounted) return null;
  return showGlassDialog<PlatesChoice>(
    context: context,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setDialogState) {
      final below = setup.below(weight), above = setup.above(weight);
      final isExact = below != null && above != null && (above.weight - below.weight).abs() < 0.01;
      final warmUps = offerWarmUps ? setup.warmUps(weight) : const <SetEntry>[];
      return GlassDialog(
        title: Text(unit.format(weight)),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(width: 380),
            if (isExact)
              _Bar(below, setup, unit)
            else ...[
              const Text("These plates can't make this weight. The closest ones are:"),
              for (final option in [?below, ?above]) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: () => Navigator.of(ctx).pop((weight: option.weight, warmUps: null)),
                  child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: _Bar(option, setup, unit, showWeight: true)),
                ),
              ],
            ],
            if (warmUps.isNotEmpty) ...[
              const SizedBox(height: 18),
              const Eyebrow('Warm-up'),
              const SizedBox(height: 6),
              for (final set in warmUps)
                Text(
                  '${set.reps} reps â€¢ ${unit.format(set.weightKg)} â€¢ ${setup.below(set.weightKg)!.description}',
                  style: TextStyle(color: ctx.palette.ink2, height: 1.5),
                ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Add warm-up sets'),
                onPressed: () => Navigator.of(ctx).pop((weight: null, warmUps: warmUps)),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final changed = await _editSetup(ctx, setup, unit);
              if (changed != null && ctx.mounted) setDialogState(() => setup = changed);
            },
            child: const Text('Bar and plates'),
          ),
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
        ],
      );
    }),
  );
}

/// One side of a loaded bar as a drawing and as text.
class _Bar extends StatelessWidget {
  final LoadedBar load;
  final BarSetup setup;
  final WeightUnit unit;
  final bool showWeight;

  const _Bar(this.load, this.setup, this.unit, {this.showWeight = false});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final heaviest = setup.pairs.keys.fold(1.0, max);
    Widget steel(double width, double height) =>
        Container(width: width, height: height, decoration: BoxDecoration(color: p.muted, borderRadius: BorderRadius.circular(2)));
    return Column(
      children: [
        if (showWeight) Text(unit.format(load.weight), style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
        ExcludeSemantics(
          child: SizedBox(
            height: 84,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  steel(46, 8),
                  steel(6, 22),
                  for (final plate in load.plates)
                    Container(
                      width: 9 + 11 * sqrt(plate / heaviest),
                      height: 24 + 56 * sqrt(plate / heaviest),
                      margin: const EdgeInsets.only(left: 2),
                      decoration: BoxDecoration(gradient: AppGradients.accent, borderRadius: BorderRadius.circular(4)),
                    ),
                  const SizedBox(width: 2),
                  steel(34, 12),
                ],
              ),
            ),
          ),
        ),
        Text(
          load.plates.isEmpty ? load.description : '${load.description} on each side',
          textAlign: TextAlign.center,
          style: TextStyle(color: p.ink, fontWeight: showWeight ? FontWeight.normal : FontWeight.bold),
        ),
      ],
    );
  }
}

/// Lets the user change the bar and the number of plates, which are saved. Null if cancelled.
Future<BarSetup?> _editSetup(BuildContext context, BarSetup setup, WeightUnit unit) {
  final bar = TextEditingController(text: Formats.decimal(setup.bar));
  final pairs = {...setup.pairs};
  String? error;
  return showGlassDialog<BarSetup>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => GlassDialog(
        title: const Text('Bar and plates'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(width: 380),
            TextField(
              controller: bar,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'Bar (${unit.label})', errorText: error),
            ),
            const SizedBox(height: 14),
            const Eyebrow('Pairs of plates'),
            for (final MapEntry(key: plate, value: count) in pairs.entries)
              Row(
                children: [
                  Expanded(child: Text('${formatPlate(plate)} ${unit.label}')),
                  IconButton(
                    tooltip: 'Less ${formatPlate(plate)} ${unit.label}',
                    icon: const Icon(Icons.remove),
                    onPressed: count == 0 ? null : () => setDialogState(() => pairs[plate] = count - 1),
                  ),
                  SizedBox(
                    width: MediaQuery.textScalerOf(ctx).scale(24),
                    child: Text('$count', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  IconButton(
                    tooltip: 'More ${formatPlate(plate)} ${unit.label}',
                    icon: const Icon(Icons.add),
                    onPressed: count == 9 ? null : () => setDialogState(() => pairs[plate] = count + 1),
                  ),
                ],
              ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final weight = unit.tryParse(bar.text);
              if (weight == null) return setDialogState(() => error = 'Enter a weight');
              final changed = BarSetup(bar: weight, pairs: pairs);
              await StorageService.saveBarSetup(unit, changed);
              if (ctx.mounted) Navigator.of(ctx).pop(changed);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
