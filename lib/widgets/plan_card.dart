import 'package:flutter/material.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/pages/plan_page.dart';
import 'package:jim_bro/pages/training_page.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/reminder_tiles.dart';
import 'package:jim_bro/widgets/trend_chart.dart';

/// Card with today's workout from the training plan.
class PlanCard extends StatelessWidget {
  final PlanOfTheDay plan;

  /// The workout from yesterday that the user is still doing, shown until it's finished.
  final WorkoutInstance? late;
  final ExerciseLibrary library;
  final ReminderSettings reminders;

  /// Reads everything again.
  final Future<void> Function() onChanged;

  const PlanCard({
    super.key,
    required this.plan,
    this.late,
    required this.library,
    required this.reminders,
    required this.onChanged,
  });

  Future<void> _start(BuildContext context, WorkoutTemplate template) async {
    final workout = WorkoutInstance.fromTemplate(template);
    await StorageService.saveWorkoutInstance(workout);
    if (context.mounted) await _train(context, workout);
  }

  Future<void> _train(BuildContext context, WorkoutInstance workout) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TrainingPage(workout)));
    await Reminders.instance.update();
  }

  @override
  Widget build(BuildContext context) {
    final template = plan.template, next = plan.next, late = this.late;
    // the home page reads everything again when the user comes back
    void openPlan() => Navigator.of(context).pushNamed('/plan');

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Eyebrow(late == null ? 'Plan of the day' : "Yesterday's workout")),
              if (!plan.plan.isEmpty) ...[
                CardAction(icon: Icons.edit_calendar, tooltip: 'Change the plan', onTap: openPlan),
                reminderAction(context, ReminderKind.training, reminders: reminders, onChanged: onChanged),
              ],
            ],
          ),
          if (late != null) ...[
            GradientText(late.name ?? 'Workout', fontSize: 24),
            ..._buildExercises(context, [for (final exercise in late.exercises) exercise.name]),
            _buildButton('Continue', () => _train(context, late)),
          ] else if (plan.plan.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Your workout of the day shows up here.',
              style: TextStyle(fontSize: 16, color: context.palette.ink2, height: 1.4),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.edit_calendar, size: 18),
              label: const Text('Plan your training'),
              onPressed: openPlan,
            ),
          ] else ...[
            InkWell(
              onTap: openPlan,
              borderRadius: BorderRadius.circular(12),
              child: GradientText(template?.name ?? 'Rest day', fontSize: 24),
            ),
            if (template != null) ..._buildTemplate(context, template),
            if ((template == null || plan.isDone) && next != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Next: ${next.template.name}${_describe(next.days)}',
                  style: TextStyle(fontSize: 15, color: context.palette.ink2),
                ),
              ),
          ],
        ],
      ),
    );
  }

  String _describe(int? days) => switch (days) {
        null => '',
        1 => ' tomorrow',
        final days => ' on ${weekdays[(plan.today.weekday - 1 + days) % 7]}',
      };

  List<Widget> _buildExercises(BuildContext context, List<String> names) {
    final p = context.palette;
    final muscles = {for (final name in names) ?library.find(name)?.muscle};
    return [
      if (muscles.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(muscles.join(' • '), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: p.ink)),
      ],
      const SizedBox(height: 6),
      Text(names.join(', '), style: TextStyle(fontSize: 14, height: 1.4, color: p.muted)),
      const SizedBox(height: 12),
    ];
  }

  Widget _buildButton(String label, VoidCallback onPressed) => ElevatedButton.icon(
        icon: const Icon(Icons.play_arrow, size: 18),
        label: Text(label),
        onPressed: onPressed,
      );

  List<Widget> _buildTemplate(BuildContext context, WorkoutTemplate template) {
    final p = context.palette, workout = plan.workout;
    return [
      ..._buildExercises(context, template.exerciseNames),
      if (plan.isDone)
        Row(
          children: [
            Icon(Icons.check_circle, size: 20, color: p.green),
            const SizedBox(width: 8),
            Expanded(child: Text('Done', style: TextStyle(fontWeight: FontWeight.bold, color: p.green))),
          ],
        )
      else if (workout == null)
        _buildButton('Start', () => _start(context, template))
      else
        _buildButton('Continue', () => _train(context, workout)),
    ];
  }
}
