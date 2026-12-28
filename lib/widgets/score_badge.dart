import 'package:flutter/material.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

/// Score of an exercise, workout or cardio and how it compares to [previous]. Tapping it explains it.
class ScoreBadge extends StatelessWidget {
  final int score;

  /// Score of last time, or null when there is none.
  final int? previous;

  /// Not everything is logged yet, so the score isn't rated as better or worse.
  final bool inProgress;

  /// Cardio is rated in another way, so its score says what it is.
  final bool isCardio;

  const ScoreBadge({super.key, required this.score, this.previous, this.inProgress = false, this.isCardio = false});

  String get _name => isCardio ? 'Cardio score' : 'Score';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final previous = this.previous;
    final change = previous == null || (inProgress && score < previous) ? null : score - previous;
    final color = switch (change) { null || 0 => p.muted, > 0 => p.green, _ => p.red };
    final style = TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color);
    final comparison = switch (change) {
      null => previous == null ? '' : ', last time $previous',
      0 => ', same as last time',
      > 0 => ', $change better than last time',
      _ => ', ${-change} worse than last time',
    };

    return Semantics(
      button: true,
      label: '$_name $score$comparison',
      excludeSemantics: true,
      child: Material(
        color: color.withValues(alpha: 0.12),
        shape: StadiumBorder(side: BorderSide(color: color.withValues(alpha: 0.3))),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _explain(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('$_name $score', style: style),
                if (change == null) ...[
                  if (previous != null) Text(' / $previous last time', style: style),
                ] else if (change == 0)
                  Text(' = last time', style: style)
                else ...[
                  Icon(change > 0 ? Icons.arrow_drop_up : Icons.arrow_drop_down, size: 18, color: color),
                  Text('${change.abs()}', style: style),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _explain(BuildContext context) => showGlassDialog(
        context: context,
        builder: (ctx) => GlassDialog(
          title: Text(_name),
          content: Text(
            isCardio
                ? 'Longer and harder cardio raises the score. It isn\'t part of the score of your workouts.\n\n'
                    'The arrow shows the change since the last time you did the same.'
                : 'More weight, more reps, longer sets and more sets all raise the score.\n\n'
                    'The arrow shows the change since the last time you did the same exercise or workout.',
          ),
          actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close'))],
        ),
      );
}
