import 'package:flutter/material.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/muscle_sets.dart' show mondayOf;
import 'package:jim_bro/theme/theme.dart';

/// Names the shown [label], with buttons for what is before and after it.
class PeriodSwitcher extends StatelessWidget {
  final String label;

  /// Such as "Week".
  final String period;
  final VoidCallback? onBefore, onAfter;

  const PeriodSwitcher({super.key, required this.label, required this.period, required this.onBefore, required this.onAfter});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          IconButton(tooltip: '$period before', icon: const Icon(Icons.chevron_left), onPressed: onBefore),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, color: context.palette.ink),
            ),
          ),
          IconButton(tooltip: '$period after', icon: const Icon(Icons.chevron_right), onPressed: onAfter),
        ],
      );
}

/// Names the shown week, with buttons for the ones before and after it.
class WeekSwitcher extends StatelessWidget {
  final int weeksAgo;
  final void Function(int weeksAgo) onChanged;

  const WeekSwitcher({super.key, required this.weeksAgo, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final monday = mondayOf(DateTime.now(), weeksAgo: weeksAgo);
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    return PeriodSwitcher(
      period: 'Week',
      label: weeksAgo == 0 ? 'This week' : '${Formats.shortDate(monday)} – ${Formats.shortDate(sunday)}',
      onBefore: () => onChanged(weeksAgo + 1),
      onAfter: weeksAgo == 0 ? null : () => onChanged(weeksAgo - 1),
    );
  }
}
