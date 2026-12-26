import 'package:flutter/material.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

const _monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// Lets the user pick a day from a calendar that highlights the [workoutDays].
/// Flutter's own date picker can't mark single days.
Future<DateTime?> pickWorkoutDay(
  BuildContext context, {
  required DateTime selected,
  required Set<DateTime> workoutDays,
}) {
  return showGlassDialog<DateTime>(
    context: context,
    builder: (_) => _WorkoutCalendar(selected: DateUtils.dateOnly(selected), workoutDays: workoutDays),
  );
}

class _WorkoutCalendar extends StatefulWidget {
  final DateTime selected;
  final Set<DateTime> workoutDays;

  const _WorkoutCalendar({required this.selected, required this.workoutDays});

  @override
  State<_WorkoutCalendar> createState() => _WorkoutCalendarState();
}

class _WorkoutCalendarState extends State<_WorkoutCalendar> {
  final _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _month = DateTime(widget.selected.year, widget.selected.month);
  bool _choosingMonth = false;

  // three years back or to the oldest workout, and one year ahead
  late final DateTime _firstMonth = [
    DateTime(_today.year - 3, _today.month),
    _month,
    for (final day in widget.workoutDays) DateTime(day.year, day.month),
  ].reduce((a, b) => a.isBefore(b) ? a : b);
  late final DateTime _lastMonth = [
    DateTime(_today.year + 1, _today.month),
    _month,
    for (final day in widget.workoutDays) DateTime(day.year, day.month),
  ].reduce((a, b) => a.isAfter(b) ? a : b);

  /// The month [steps] pages away, where a page is a month or, while choosing one, a year.
  /// Null if there is nothing to show there.
  DateTime? _pageAt(int steps) {
    if (!_choosingMonth) {
      final month = DateTime(_month.year, _month.month + steps);
      return month.isBefore(_firstMonth) || month.isAfter(_lastMonth) ? null : month;
    }
    final year = _month.year + steps;
    if (year < _firstMonth.year || year > _lastMonth.year) return null;
    final month = DateTime(year, _month.month);
    if (month.isBefore(_firstMonth)) return _firstMonth;
    return month.isAfter(_lastMonth) ? _lastMonth : month;
  }

  void _turnPage(int steps) {
    final month = _pageAt(steps);
    if (month != null) setState(() => _month = month);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final size = MediaQuery.sizeOf(context);
    // on short screens a partly visible week shows that there is more to scroll to
    final rowHeight = size.height < 420 ? 40.0 : 44.0;
    return GlassDialog(
      title: Row(
        children: [
          _arrow(Icons.chevron_left, _choosingMonth ? 'Previous year' : 'Previous month', -1),
          Expanded(
            child: TextButton(
              onPressed: () => setState(() => _choosingMonth = !_choosingMonth),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    Text(
                      _choosingMonth ? '${_month.year}' : MaterialLocalizations.of(context).formatMonthYear(_month),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: p.ink),
                    ),
                    Icon(_choosingMonth ? Icons.arrow_drop_up : Icons.arrow_drop_down, color: p.ink),
                  ],
                ),
              ),
            ),
          ),
          _arrow(Icons.chevron_right, _choosingMonth ? 'Next year' : 'Next month', 1),
        ],
      ),
      content: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragEnd: (details) {
          final speed = details.primaryVelocity ?? 0;
          if (speed != 0) _turnPage(speed < 0 ? 1 : -1);
        },
        // highlights are painted on the nearest Material, which has to scroll with them
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              const SizedBox(width: 340),
              if (_choosingMonth) ..._buildMonths(rowHeight) else ..._buildDays(rowHeight),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.of(context).pop(_today), child: const Text('Today')),
      ],
    );
  }

  Widget _arrow(IconData icon, String tooltip, int steps) => IconButton(
        tooltip: tooltip,
        icon: Icon(icon),
        onPressed: _pageAt(steps) == null ? null : () => _turnPage(steps),
      );

  List<Widget> _buildDays(double rowHeight) {
    final localizations = MaterialLocalizations.of(context);
    final offset = DateUtils.firstDayOffset(_month.year, _month.month, localizations);
    final count = DateUtils.getDaysInMonth(_month.year, _month.month);
    return [
      Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: ExcludeSemantics(
                child: Text(
                  localizations.narrowWeekdays[(localizations.firstDayOfWeekIndex + i) % 7],
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.palette.muted, fontSize: 12),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 4),
      // always six weeks, so the dialog keeps its size when the month changes
      for (var week = 0; week < 6; week++)
        SizedBox(
          height: rowHeight,
          child: Row(
            children: [
              for (var weekday = 0; weekday < 7; weekday++)
                Expanded(
                  child: switch (week * 7 + weekday - offset + 1) {
                    final day when day >= 1 && day <= count => _buildDay(DateTime(_month.year, _month.month, day)),
                    _ => const SizedBox.shrink(),
                  },
                ),
            ],
          ),
        ),
    ];
  }

  Widget _buildDay(DateTime day) {
    final hasWorkout = widget.workoutDays.contains(day);
    final date = MaterialLocalizations.of(context).formatFullDate(day);
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: _CalendarCell(
          label: '${day.day}',
          semanticLabel: [date, if (hasWorkout) 'workout', if (day == _today) 'today'].join(', '),
          shape: const CircleBorder(),
          highlighted: hasWorkout,
          selected: day == widget.selected,
          current: day == _today,
          onTap: () => Navigator.of(context).pop(day),
        ),
      ),
    );
  }

  List<Widget> _buildMonths(double rowHeight) {
    return [
      for (var row = 0; row < 4; row++)
        SizedBox(
          height: rowHeight + 8,
          child: Row(
            children: [
              for (var month = row * 3 + 1; month <= row * 3 + 3; month++)
                Expanded(child: _buildMonth(DateTime(_month.year, month))),
            ],
          ),
        ),
    ];
  }

  Widget _buildMonth(DateTime month) {
    final hasWorkouts = widget.workoutDays.any((day) => DateUtils.isSameMonth(day, month));
    final available = !month.isBefore(_firstMonth) && !month.isAfter(_lastMonth);
    return _CalendarCell(
      label: _monthNames[month.month - 1],
      semanticLabel: [
        MaterialLocalizations.of(context).formatMonthYear(month),
        if (hasWorkouts) 'has workouts',
      ].join(', '),
      shape: const StadiumBorder(),
      highlighted: hasWorkouts,
      selected: DateUtils.isSameMonth(month, widget.selected),
      current: DateUtils.isSameMonth(month, _today),
      onTap: available
          ? () => setState(() {
                _month = month;
                _choosingMonth = false;
              })
          : null,
    );
  }
}

/// A day or month: filled if it is [highlighted], with a thin outline if it is the
/// [current] one and a thick outline if it is [selected].
class _CalendarCell extends StatelessWidget {
  final String label;
  final String semanticLabel;
  final OutlinedBorder shape;
  final bool highlighted, selected, current;
  final VoidCallback? onTap;

  const _CalendarCell({
    required this.label,
    required this.semanticLabel,
    required this.shape,
    required this.highlighted,
    required this.selected,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final outline = selected
        ? BorderSide(color: p.ink, width: 2)
        : current
            ? BorderSide(color: p.muted)
            : BorderSide.none;
    return Semantics(
      label: semanticLabel,
      button: true,
      selected: selected,
      enabled: onTap != null,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        containedInkWell: true,
        customBorder: shape,
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(1),
          padding: const EdgeInsets.all(3), // gap between the outline and the fill
          decoration: ShapeDecoration(shape: shape.copyWith(side: outline)),
          child: Ink(
            decoration: ShapeDecoration(shape: shape, gradient: highlighted ? AppGradients.button : null),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: highlighted || selected ? FontWeight.bold : null,
                    color: highlighted
                        ? Colors.white
                        : onTap == null
                            ? p.muted.withValues(alpha: 0.5)
                            : p.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
