import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/reorder_dialog.dart';
import 'package:jim_bro/widgets/template_items.dart';

const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

/// Lets the user plan a workout for each weekday, or some that take turns.
class PlanPage extends StatefulWidget {
  const PlanPage({super.key});

  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  List<WorkoutTemplate> _templates = [];
  TrainingPlan? _plan;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final templates = await StorageService.getAllTemplates();
    final plan = await StorageService.getTrainingPlan();
    if (!mounted) return;
    setState(() {
      _templates = templates;
      _plan = plan;
    });
  }

  Future<void> _change(TrainingPlan plan) async {
    setState(() => _plan = plan);
    await StorageService.saveTrainingPlan(plan);
    await Reminders.instance.update();
  }

  WorkoutTemplate? _find(String? id) => _templates.where((template) => template.id == id).firstOrNull;

  Future<void> _changeOrder(TrainingPlan plan) async {
    final order = await showReorderDialog(
      context,
      title: 'Change order',
      labels: [for (final template in plan.rotation) template.name],
    );
    if (order != null) await _change(plan.copyWith(rotation: [for (final index in order) plan.rotation[index]]));
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    return GlassScaffold(
      appBar: glassAppBar(context, title: const Text('Training plan')),
      body: Builder(
        builder: (context) => ListView(
          padding: glassPagePadding(context, maxWidth: 560),
          children: [
            if (plan != null)
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: false, label: Text('By day')),
                        ButtonSegment(value: true, label: Text('In turns')),
                      ],
                      selected: {plan.rotates},
                      onSelectionChanged: (selected) => _change(plan.copyWith(rotates: selected.single)),
                    ),
                    const SizedBox(height: 16),
                    ...plan.rotates ? _buildRotation(plan) : _buildWeek(plan),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildWeek(TrainingPlan plan) => [
        for (final (i, template) in plan.week.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DropdownButtonFormField<String?>(
              key: ValueKey(weekdays[i]),
              isExpanded: true,
              initialValue: template?.id,
              items: templateItems(_templates, none: 'Rest day'),
              onChanged: (id) => _change(plan.copyWith(week: [...plan.week]..[i] = _find(id))),
              decoration: InputDecoration(labelText: weekdays[i]),
            ),
          ),
      ];

  List<Widget> _buildRotation(TrainingPlan plan) => [
        for (final (i, template) in plan.rotation.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    // the field keeps its own value, so it has to start again when another moves here
                    key: ValueKey((i, plan.rotation.length, template.id)),
                    isExpanded: true,
                    initialValue: template.id,
                    items: templateItems(_templates),
                    onChanged: (id) => _change(plan.copyWith(rotation: [...plan.rotation]..[i] = _find(id)!)),
                    decoration: InputDecoration(labelText: 'Workout ${i + 1}'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Remove workout ${i + 1}',
                  onPressed: () => _change(plan.copyWith(rotation: [...plan.rotation]..removeAt(i))),
                ),
              ],
            ),
          ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            PopupMenuButton<String>(
              tooltip: '',
              onSelected: (id) => _change(plan.copyWith(rotation: [...plan.rotation, _find(id)!])),
              itemBuilder: (context) => [
                for (final template in _templates) PopupMenuItem(value: template.id, child: Text(template.name)),
              ],
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 18, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 8),
                    Text('Add workout', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).colorScheme.primary)),
                  ],
                ),
              ),
            ),
            if (plan.rotation.length > 1)
              TextButton.icon(
                icon: const Icon(Icons.swap_vert),
                label: const Text('Change order'),
                onPressed: () => _changeOrder(plan),
              ),
          ],
        ),
      ];
}
