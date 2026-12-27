import 'package:flutter/material.dart';
import 'package:jim_bro/models/rep_target.dart';
import 'package:jim_bro/widgets/glass.dart';

/// Lets the user set how many sets and reps to aim for. Returns null if they cancel, and an empty
/// text to have no target.
Future<String?> showTargetDialog(BuildContext context, {String? target}) => showGlassDialog<String>(
      context: context,
      barrierDismissible: false, // a stray tap outside must not discard typed values
      builder: (_) => _TargetDialog(target),
    );

class _TargetDialog extends StatefulWidget {
  final String? target;

  const _TargetDialog(this.target);

  @override
  State<_TargetDialog> createState() => _TargetDialogState();
}

class _TargetDialogState extends State<_TargetDialog> {
  late final _controllers = () {
    final target = RepTarget.tryParse(widget.target);
    TextEditingController controller(int? value) => TextEditingController(text: value == null || value == 0 ? '' : '$value');
    // the highest is only needed when it's different
    int? highest(int? min, int? max) => min == max ? null : max;
    return [
      for (final (min, max) in [
        (target?.minSets, target?.maxSets),
        (target?.minReps, target?.maxReps),
        (target?.minWarmUps, target?.maxWarmUps),
      ])
        (controller(min), controller(highest(min, max))),
    ];
  }();
  final _errors = <String?>[null, null, null];

  @override
  void dispose() {
    for (final (min, max) in _controllers) {
      min.dispose();
      max.dispose();
    }
    super.dispose();
  }

  void _save() {
    final ranges = [
      for (final (min, max) in _controllers)
        () {
          final from = int.tryParse(min.text.trim()) ?? 0, to = int.tryParse(max.text.trim()) ?? from;
          return (min: from, max: to);
        }(),
    ];
    final [sets, reps, warmUps] = ranges;
    setState(() {
      for (final (i, range) in ranges.indexed) {
        _errors[i] = i < 2 && range.min < 1
            ? 'Enter a number'
            : range.max < range.min
                ? 'Must be ${range.min} or more'
                : null;
      }
      // at least one set has to be left for working
      if (_errors[2] == null && warmUps.max >= sets.max) _errors[2] = 'Fewer than the sets';
    });
    if (_errors.nonNulls.isNotEmpty) return;
    Navigator.of(context).pop('${RepTarget(
      minSets: sets.min,
      maxSets: sets.max,
      minReps: reps.min,
      maxReps: reps.max,
      minWarmUps: warmUps.min,
      maxWarmUps: warmUps.max,
    )}');
  }

  Widget _field(TextEditingController controller, String label, [String? error]) => TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label, errorText: error, errorMaxLines: 2),
      );

  @override
  Widget build(BuildContext context) {
    return GlassDialog(
      title: const Text('Target'),
      content: Column(
        children: [
          const SizedBox(width: 380),
          for (final (i, label) in const ['Sets', 'Reps', 'Warm-up sets'].indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            FieldPair(_field(_controllers[i].$1, label, _errors[i]), _field(_controllers[i].$2, 'Up to')),
          ],
        ],
      ),
      actions: [
        if (widget.target != null) TextButton(onPressed: () => Navigator.of(context).pop(''), child: const Text('No target')),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
