import 'package:flutter/material.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/muscle_sets.dart' show mondayOf;
import 'package:jim_bro/theme/theme.dart';

/// Names the shown week, with buttons for the ones before and after it.
class WeekSwitcher extends StatelessWidget {
  final int weeksAgo;
  final void Function(int weeksAgo) onChanged;

  const WeekSwitcher({super.key, required this.weeksAgo, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final monday = mondayOf(DateTime.now(), weeksAgo: weeksAgo);
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    return Row(
      children: [
        IconButton(tooltip: 'Week before', icon: const Icon(Icons.chevron_left), onPressed: () => onChanged(weeksAgo + 1)),
        Expanded(
          child: Text(
            weeksAgo == 0 ? 'This week' : '${Formats.shortDate(monday)} – ${Formats.shortDate(sunday)}',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold, color: context.palette.ink),
          ),
        ),
        IconButton(
          tooltip: 'Week after',
          icon: const Icon(Icons.chevron_right),
          onPressed: weeksAgo == 0 ? null : () => onChanged(weeksAgo - 1),
        ),
      ],
    );
  }
}
