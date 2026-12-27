import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/muscle_sets.dart' show mondayOf;
import 'package:jim_bro/logic/training_weeks.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/week_switcher.dart';

/// Compares what was done in a week with what was planned, and with what the WHO advises.
class TrainingWeekCard extends StatefulWidget {
  final CaloriePlan plan;

  /// Opens the form for one of the planned trainings.
  final void Function(TrainingEntry entry) onEdit;

  /// Called after the weekly training was changed.
  final Future<void> Function() onChanged;

  const TrainingWeekCard({super.key, required this.plan, required this.onEdit, required this.onChanged});

  @override
  State<TrainingWeekCard> createState() => _TrainingWeekCardState();
}

class _TrainingWeekCardState extends State<TrainingWeekCard> {
  TrainingWeeks? _weeks;
  int _weeksAgo = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(TrainingWeekCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.plan != widget.plan) _load();
  }

  Future<void> _load() async {
    final weeks = await StorageService.getTrainingWeeks(widget.plan);
    if (mounted) setState(() => _weeks = weeks);
  }

  Future<void> _use(TrainingEntry planned, TrainingEntry? done) async {
    if (done == null) {
      await StorageService.deleteTraining(planned.id!);
    } else {
      await StorageService.saveTraining(done);
    }
    await widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final weeks = _weeks;
    if (weeks == null) return const SizedBox.shrink();
    final p = context.palette, monday = mondayOf(weeks.now, weeksAgo: _weeksAgo);
    final progress = weeks.progressIn(monday), advice = _advice(weeks, monday);
    if (progress.isEmpty && advice.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  const SectionTitle('Training done'),
                  if (weeks.streak > 0)
                    Text(
                      '${weeks.streak} ${weeks.streak == 1 ? 'week' : 'weeks in a row'}',
                      semanticsLabel: 'Goal reached for ${weeks.streak} ${weeks.streak == 1 ? 'week' : 'weeks in a row'}',
                      style: TextStyle(fontWeight: FontWeight.bold, color: p.green),
                    ),
                ],
              ),
            ),
            WeekSwitcher(weeksAgo: _weeksAgo, onChanged: (weeksAgo) => setState(() => _weeksAgo = weeksAgo)),
            for (final activity in progress)
              _bar(activity.activity.name, activity.text, activity.share, onTap: _editorFor(weeks, activity)),
            if (progress.isNotEmpty)
              FilterChip(
                label: const Text('Week off'),
                tooltip: "Doesn't end the weeks in a row",
                selected: weeks.isOff(monday),
                onSelected: (isOff) async {
                  await StorageService.setWeekOff(monday, isOff);
                  await _load();
                },
              ),
            if (_weeksAgo == 0)
              for (final (:planned, :done) in weeks.differences) ...[
                const SizedBox(height: 12),
                Text(
                  '${planned.activity.name} in the last 4 weeks: '
                  '${done == null ? 'none' : '${done.timesPerWeek} × ${done.minutes} min a week'}',
                  style: TextStyle(color: p.ink2),
                ),
                const SizedBox(height: 6),
                OutlinedButton(
                  onPressed: () => _use(planned, done),
                  child: Text(done == null ? 'Remove from my week' : 'Use as my week'),
                ),
              ],
            if (advice.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Eyebrow('Advice of the WHO'),
              for (final (label, value, share) in advice) _bar(label, value, share),
            ],
          ],
        ),
      ),
    );
  }

  /// Only the current week can be changed, and only where it is clear which entry is meant.
  VoidCallback? _editorFor(TrainingWeeks weeks, TrainingProgress progress) {
    final entries = weeks.training.where((entry) => entry.activity.id == progress.activity.id);
    return _weeksAgo > 0 || entries.length != 1 ? null : () => widget.onEdit(entries.single);
  }

  /// See https://www.who.int/news-room/fact-sheets/detail/physical-activity.
  List<(String, String, double)> _advice(TrainingWeeks weeks, DateTime monday) {
    final analysis = widget.plan.analysis;
    if (analysis.isMinor) {
      if ((analysis.age ?? 0) < 5) return const [];
      final minutes = weeks.minutesIn(monday);
      return [('Any activity, 60 min a day', '$minutes of ${60 * 7} min', minutes / (60 * 7))];
    }
    // more exercise isn't what underweight people need
    if (!analysis.canEatLess) return const [];
    final minutes = weeks.moderateMinutesIn(monday), days = weeks.strengthDaysIn(monday);
    return [
      ('Cardio, vigorous counts double', '$minutes of 150 min', minutes / 150),
      ('Strength training', '$days of 2 days', days / 2),
    ];
  }

  Widget _bar(String label, String value, double share, {VoidCallback? onTap}) {
    final p = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 16,
                children: [
                  Text(label, style: TextStyle(color: p.ink2)),
                  Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
                ],
              ),
            ),
            const SizedBox(height: 5),
            GradientBar(value: share, height: 8, semanticLabel: label),
          ],
        ),
      ),
    );
  }
}
