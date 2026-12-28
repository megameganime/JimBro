import 'package:flutter/material.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/menu.dart';

String formatRepsLeft(int left) => left == 5 ? '5+' : '$left';

/// The number of a set, or a letter for one that isn't a working set. Tapping it changes what it is.
class SetKindButton extends StatelessWidget {
  final int number;
  final SetKind? kind;
  final int? repsLeft;
  final void Function(SetKind kind, int? repsLeft) onChanged;

  /// Which set it is, for screen readers.
  final String name;

  const SetKindButton({
    super.key,
    required this.number,
    required this.kind,
    required this.repsLeft,
    required this.name,
    required this.onChanged,
  });

  Future<void> _change(BuildContext context) async {
    final current = kind ?? SetKind.working;
    final chosen = await openMenu<SetKind?Function()>(context, [
      for (final option in SetKind.values)
        CheckedPopupMenuItem(value: () => option, checked: option == current, child: Text(option.label)),
      if (current != SetKind.failure)
        CheckedPopupMenuItem(
          value: () => null,
          child: Text(repsLeft == null ? 'Reps left' : 'Reps left: ${formatRepsLeft(repsLeft!)}'),
        ),
    ]);
    if (chosen == null) return;
    // nothing is left after going to failure
    if (chosen() case final option?) return onChanged(option, option == SetKind.failure ? null : repsLeft);
    if (!context.mounted) return;
    final left = await _askRepsLeft(context);
    if (left != null) onChanged(current, left < 0 ? null : left);
  }

  /// Returns -1 when the user doesn't want to say it, and null if cancelled.
  Future<int?> _askRepsLeft(BuildContext context) => showGlassDialog<int>(
        context: context,
        builder: (ctx) => GlassDialog(
          title: const Text('How many more reps were possible?'),
          content: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var left = 0; left <= 5; left++)
                ChoiceChip(
                  label: Text(formatRepsLeft(left)),
                  showCheckmark: false,
                  selected: left == repsLeft,
                  onSelected: (_) => Navigator.of(ctx).pop(left),
                ),
            ],
          ),
          actions: [
            if (repsLeft != null) TextButton(onPressed: () => Navigator.of(ctx).pop(-1), child: const Text('Reset')),
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = context.palette, mark = kind?.mark ?? '';
    return Tooltip(
      message: 'Type of $name',
      child: Builder(
        builder: (context) => InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _change(context),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: context.buttonSize, minHeight: context.buttonSize),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    mark.isEmpty ? '$number' : mark,
                    style: TextStyle(color: mark.isEmpty ? p.muted : p.ink, fontWeight: mark.isEmpty ? null : FontWeight.bold),
                  ),
                  Icon(Icons.arrow_drop_down, size: 18, color: p.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Between two exercises that are done in turns.
class SupersetLink extends StatelessWidget {
  const SupersetLink({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.link, size: 18, color: p.ink2),
          const SizedBox(width: 6),
          Text('Superset', style: TextStyle(color: p.ink2, fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
