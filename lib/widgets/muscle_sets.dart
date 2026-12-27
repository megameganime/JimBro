import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/muscle_sets.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/pages/exercise_library_page.dart';
import 'package:jim_bro/pages/exercise_page.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

/// How many sets every muscle group got in a week.
class MuscleSetsCard extends StatefulWidget {
  const MuscleSetsCard({super.key});

  @override
  State<MuscleSetsCard> createState() => _MuscleSetsCardState();
}

class _MuscleSetsCardState extends State<MuscleSetsCard> {
  int _weeksAgo = 0;
  ({MuscleSets sets, ExerciseLibrary library, SetRange range, DateTime monday, int weeksAgo})? _week;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final weeksAgo = _weeksAgo, now = DateTime.now();
    final monday = mondayOf(now, weeksAgo: weeksAgo);
    final workouts = await StorageService.getWorkoutsBetween(monday, mondayOf(now, weeksAgo: weeksAgo - 1));
    final library = await StorageService.getExerciseLibrary();
    final range = await StorageService.getSetRange();
    if (!mounted || weeksAgo != _weeksAgo) return;
    setState(() => _week = (
          sets: MuscleSets.done(workouts.expand((workout) => workout.exercises), library),
          library: library,
          range: range,
          monday: monday,
          weeksAgo: weeksAgo,
        ));
  }

  void _go(int weeksAgo) {
    _weeksAgo = weeksAgo;
    _load();
  }

  Future<void> _editRange(SetRange range) async {
    final changed = await _askRange(context, range);
    if (changed == null) return;
    await StorageService.saveSetRange(changed);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final week = _week;
    if (week == null) return const SizedBox.shrink();
    final monday = week.monday, sunday = DateTime(monday.year, monday.month, monday.day + 6);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrendHeader(
            title: 'Sets per muscle',
            goal: '${week.range.min}–${week.range.max} sets',
            goalTooltip: 'Change how many sets to aim for',
            onGoal: () => _editRange(week.range),
          ),
          Row(
            children: [
              IconButton(tooltip: 'Week before', icon: const Icon(Icons.chevron_left), onPressed: () => _go(week.weeksAgo + 1)),
              Expanded(
                child: Text(
                  week.weeksAgo == 0 ? 'This week' : '${Formats.shortDate(monday)} – ${Formats.shortDate(sunday)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold, color: context.palette.ink),
                ),
              ),
              IconButton(
                tooltip: 'Week after',
                icon: const Icon(Icons.chevron_right),
                onPressed: week.weeksAgo == 0 ? null : () => _go(week.weeksAgo - 1),
              ),
            ],
          ),
          MuscleBars(week.sets, week.library, range: week.range, onChanged: _load),
        ],
      ),
    );
  }
}

/// A bar for each muscle group. Tapping one shows its exercises.
class MuscleBars extends StatelessWidget {
  final MuscleSets sets;
  final ExerciseLibrary library;

  /// Marked on each bar, or null when there is nothing to compare with.
  final SetRange? range;

  /// Called when something may have changed in the library.
  final Future<void> Function() onChanged;

  const MuscleBars(this.sets, this.library, {super.key, required this.range, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.palette, range = this.range;
    final longest = sets.byMuscle.keys.map(sets.of).fold(range == null ? 1 : range.max * 1.25, (a, b) => max<num>(a, b));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final muscle in sets.byMuscle.keys)
          Semantics(
            button: true,
            label: _describe(muscle),
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _showExercises(context, muscle),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(muscle, style: TextStyle(color: p.ink2))),
                        Text('${sets.of(muscle)}', style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
                      ],
                    ),
                    const SizedBox(height: 3),
                    CustomPaint(
                      size: const Size(double.infinity, 14),
                      painter: _RangeBarPainter(
                        value: sets.of(muscle) / longest,
                        marks: range == null ? null : (range.min / longest, range.max / longest),
                        track: p.track,
                        mark: p.ink2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (sets.unknown.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Eyebrow('Not in the library'),
          for (final MapEntry(key: name, value: count) in sets.unknown.entries)
            Row(
              children: [
                Expanded(child: Text(name, style: TextStyle(color: p.ink2))),
                Text('$count', style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
                IconButton(
                  tooltip: 'Add $name to library',
                  icon: const Icon(Icons.bookmark_add_outlined),
                  onPressed: () async {
                    if (await showExerciseForm(context, library, name: name) != null) await onChanged();
                  },
                ),
              ],
            ),
        ],
      ],
    );
  }

  String _describe(String muscle) {
    final count = sets.of(muscle), range = this.range;
    final place = range == null
        ? ''
        : count < range.min
            ? ', below ${range.min} to ${range.max}'
            : count > range.max
                ? ', above ${range.min} to ${range.max}'
                : ', within ${range.min} to ${range.max}';
    return '$muscle: $count ${count == 1 ? 'set' : 'sets'}$place';
  }

  Future<void> _showExercises(BuildContext context, String muscle) async {
    final exercises = sets.byMuscle[muscle]!;
    final next = await showGlassDialog<Future<void> Function()>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: Text(muscle),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(width: 380),
            Text(
              exercises.isEmpty ? 'No sets' : 'Sets count for the main muscle of an exercise.',
              style: TextStyle(color: ctx.palette.muted, fontSize: 13),
            ),
            for (final MapEntry(key: name, value: count) in exercises.entries)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                title: Text(name),
                trailing: Text('$count', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                onTap: () => Navigator.of(ctx).pop(() => openExercise(context, name)),
              ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(() => openLibrary(context, muscle: muscle)),
            child: Text('More for ${muscle.toLowerCase()}'),
          ),
        ],
      ),
    );
    if (next == null || !context.mounted) return;
    await next();
    await onChanged();
  }
}

/// Shows the sets per muscle group that [template] asks for.
Future<void> showTemplateMuscles(BuildContext context, WorkoutTemplate template, ExerciseLibrary library) =>
    showGlassDialog<void>(
      context: context,
      builder: (ctx) {
        final sets = MuscleSets.planned([template], library);
        return GlassDialog(
          title: const Text('Sets per muscle'),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(width: 380),
              MuscleBars(sets, library, range: null, onChanged: () async {}),
              if (template.exerciseTargets.contains(null)) const NoTargetNote(),
            ],
          ),
          actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close'))],
        );
      },
    );

/// Says why some exercises are missing in planned sets.
class NoTargetNote extends StatelessWidget {
  const NoTargetNote({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          "Exercises without a target aren't counted.",
          style: TextStyle(color: context.palette.muted, fontSize: 13),
        ),
      );
}

class _RangeBarPainter extends CustomPainter {
  final double value;
  final (double, double)? marks;
  final Color track, mark;

  const _RangeBarPainter({required this.value, required this.marks, required this.track, required this.mark});

  @override
  void paint(Canvas canvas, Size size) {
    final bar = Rect.fromLTWH(0, 3, size.width, size.height - 6), radius = Radius.circular(bar.height / 2);
    canvas.drawRRect(RRect.fromRectAndRadius(bar, radius), Paint()..color = track);
    if (value > 0) {
      final fill = Rect.fromLTWH(0, bar.top, max(size.width * value, bar.height), bar.height);
      canvas.drawRRect(RRect.fromRectAndRadius(fill, radius), Paint()..shader = AppGradients.accent.createShader(bar));
    }
    if (marks case (final from, final to)) {
      for (final x in [from, to]) {
        canvas.drawRect(Rect.fromLTWH(size.width * x - 1, 0, 2, size.height), Paint()..color = mark);
      }
    }
  }

  @override
  bool shouldRepaint(_RangeBarPainter old) => old.value != value || old.marks != marks || old.track != track;
}

Future<SetRange?> _askRange(BuildContext context, SetRange range) {
  final from = TextEditingController(text: '${range.min}'), to = TextEditingController(text: '${range.max}');
  String? error;
  return showGlassDialog<SetRange>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => GlassDialog(
        title: const Text('Sets per muscle and week'),
        content: SizedBox(
          width: 380,
          child: FieldPair(
            TextField(
              controller: from,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'From', errorText: error, errorMaxLines: 3),
            ),
            TextField(
              controller: to,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'To'),
            ),
          ),
        ),
        actions: [
          if (range != usualSetRange)
            TextButton(onPressed: () => Navigator.of(ctx).pop(usualSetRange), child: const Text('Reset')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final min = int.tryParse(from.text), max = int.tryParse(to.text);
              if (min == null || max == null || min < 1 || max <= min || max > 100) {
                return setDialogState(() => error = 'Enter a smaller and a bigger number');
              }
              Navigator.of(ctx).pop((min: min, max: max));
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
