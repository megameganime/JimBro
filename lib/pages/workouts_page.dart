import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/shared_prefs.dart';
import 'package:jim_bro/models/workout_models.dart';

class WorkoutsPage extends StatefulWidget {
  const WorkoutsPage({super.key});

  @override
  WorkoutsPageState createState() => WorkoutsPageState();
}

class WorkoutsPageState extends State<WorkoutsPage> {
  DateTime _selectedDate = DateTime.now();
  List<WorkoutInstance> _instances = [];
  // what was done last time, by workout instance id
  Map<String, List<Exercise>> _previousExercises = {};
  List<WorkoutTemplate> _templates = [];
  bool _useLbs = false;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final useLbs = await SharedPrefsService.getUseLbs();
    final templates = await SharedPrefsService.getWorkoutTemplates();
    final instances = await SharedPrefsService.getWorkoutInstancesForDate(_selectedDate);
    // finished workouts no longer show what was done last time
    final previousExercises = {
      for (final inst in instances.where((inst) => !inst.isFinished))
        inst.id: await SharedPrefsService.getPreviousExercises(templateId: inst.templateId, before: inst.date),
    };
    if (!mounted) return;
    setState(() {
      _useLbs = useLbs;
      _templates = templates;
      _instances = instances;
      _previousExercises = previousExercises;
    });
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 3)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) {
      setState(() => _selectedDate = d);
      await _loadAll();
    }
  }

  Future<void> _toggleUnit() async {
    await SharedPrefsService.setUseLbs(!_useLbs);
    await _loadAll();
  }

  Future<void> _showCreateWorkoutDialog() async {
    final nameCtrl = TextEditingController();
    String? selectedTemplateId;
    List<ExerciseEditorState> exercises = [];
    List<Exercise> previousExercises = [];

    await showDialog(
      context: context,
      barrierDismissible: false, // a stray tap outside must not discard typed sets
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setDialogState) {
          Future<void> loadTemplate(String id) async {
            final t = _templates.firstWhere((tt) => tt.id == id);
            nameCtrl.text = t.name;
            final loadedExercises = [
              for (var i = 0; i < t.exerciseNames.length; i++)
                ExerciseEditorState(
                  id: i < t.exerciseIds.length ? t.exerciseIds[i] : null,
                  name: t.exerciseNames[i],
                ),
            ];
            final loadedPrevious = await SharedPrefsService.getPreviousExercises(templateId: id, before: _selectedDate);
            if (selectedTemplateId != id) return;
            setDialogState(() {
              exercises = loadedExercises;
              previousExercises = loadedPrevious;
            });
          }

          return AlertDialog(
            title: const Text('Create Workout'),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Workout name')),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String?>(
                          initialValue: selectedTemplateId,
                          items: [
                            const DropdownMenuItem(value: null, child: Text('None / New')),
                            ..._templates.map((t) => DropdownMenuItem(value: t.id, child: Text('Template: ${t.name}'))),
                          ],
                          onChanged: (v) => setDialogState(() {
                            selectedTemplateId = v;
                            exercises = [];
                            previousExercises = [];
                            if (v != null) loadTemplate(v);
                          }),
                          decoration: const InputDecoration(labelText: 'Load template'),
                        ),
                      ),
                      if (selectedTemplateId != null)
                        IconButton(
                          tooltip: 'Delete template',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final shouldDelete = await showDialog<bool>(
                                  context: ctx,
                                  builder: (confirmContext) => AlertDialog(
                                    title: const Text('Delete template?'),
                                    content: const Text('This will remove the template from your template list.'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.of(confirmContext).pop(false), child: const Text('Cancel')),
                                      FilledButton(
                                        onPressed: () => Navigator.of(confirmContext).pop(true),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                ) ??
                                false;
                            if (!shouldDelete || selectedTemplateId == null) return;
                            await SharedPrefsService.deleteWorkoutTemplate(selectedTemplateId!);
                            final templates = await SharedPrefsService.getWorkoutTemplates();
                            if (!ctx.mounted) return;
                            setDialogState(() {
                              _templates = templates;
                              selectedTemplateId = null;
                              exercises = [];
                              previousExercises = [];
                              nameCtrl.clear();
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Column(
                    children: [
                      for (var i = 0; i < exercises.length; i++)
                        (() {
                          final idx = i;
                          return exercises[idx].buildEditor(
                            setDialogState,
                            onRemove: () => setDialogState(() => exercises.removeAt(idx)),
                            previousSets: _previousSetsForExercise(exercises[idx].id, exercises[idx].nameController.text, previousExercises),
                            showAddSet: selectedTemplateId != null,
                            unitLabel: _useLbs ? 'lb' : 'kg',
                          );
                        })(),
                      TextButton.icon(
                        onPressed: () => setDialogState(() => exercises.add(ExerciseEditorState())),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Exercise'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  final workoutName = nameCtrl.text.trim();
                  if (workoutName.isEmpty) return;
                  // build instance
                  final exList = exercises.map((ee) {
                    final exName = ee.nameController.text.trim().isEmpty ? 'Exercise' : ee.nameController.text.trim();
                    final sets = ee.setEditors.map((se) {
                      final reps = int.tryParse(se.repsController.text) ?? 0;
                      final weight = double.tryParse(se.weightController.text) ?? 0.0;
                      final durationSec = int.tryParse(se.durationController.text);
                      // weight currently is in user's display units; saveWorkoutInstance will
                      // convert lbs->kg if user's preference is lbs.
                      return SetEntry(weightKg: weight, reps: reps, durationSeconds: durationSec);
                    }).toList();
                    return Exercise(id: ee.id, name: exName, sets: sets, createdAt: ee.createdAt);
                  }).toList();

                  final instance = WorkoutInstance.create(templateId: selectedTemplateId, date: _selectedDate, exercises: exList);
                  await SharedPrefsService.saveWorkoutInstance(instance);
                  await _loadAll();
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Add Workout'),
              ),
              OutlinedButton(
                onPressed: () async {
                  final workoutName = nameCtrl.text.trim();
                  if (workoutName.isEmpty) return;
                  final templateExercises = exercises.where((exercise) => exercise.nameController.text.trim().isNotEmpty).toList();
                  final template = WorkoutTemplate.create(
                    workoutName,
                    templateExercises.map((exercise) => exercise.nameController.text.trim()).toList(),
                    templateExercises.map((exercise) => exercise.id).toList(),
                  );
                  await SharedPrefsService.saveWorkoutTemplate(template);
                  await _loadAll();
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Save New Template'),
              ),
            ],
          );
        });
      },
    );
  }

  // ----- new: edit an existing workout instance -----
  Future<void> _showEditWorkoutDialog(WorkoutInstance inst) async {
    // prepare editors prefilled with instance data (weights are in display units already from getWorkoutInstancesForDate)
    String? selectedTemplateId = inst.templateId;
    final nameCtrl = TextEditingController(text: _templateNameForId(inst.templateId));
    // preserve original exercise ids by passing them into the editor
    final exercises = inst.exercises.map((e) {
      final ee = ExerciseEditorState(id: e.id, createdAt: e.createdAt, name: e.name, existingSets: e.sets);
      return ee;
    }).toList();
    List<Exercise> previousExercises = _previousExercises[inst.id] ?? [];

    await showDialog(
      context: context,
      barrierDismissible: false, // a stray tap outside must not discard typed sets
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setDialogState) {
          Future<void> loadPrevious(String? id) async {
            if (inst.isFinished) return;
            final loadedPrevious = await SharedPrefsService.getPreviousExercises(templateId: id, before: inst.date);
            if (!ctx.mounted || selectedTemplateId != id) return;
            setDialogState(() => previousExercises = loadedPrevious);
          }

          return AlertDialog(
            title: const Text('Edit Workout'),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Workout name')),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String?>(
                    initialValue: selectedTemplateId,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('None / New')),
                      ..._templates.map((t) => DropdownMenuItem(value: t.id, child: Text('Template: ${t.name}'))),
                    ],
                    onChanged: (v) => setDialogState(() {
                      selectedTemplateId = v;
                      previousExercises = [];
                      loadPrevious(v);
                      if (v != null) {
                        final t = _templates.firstWhere((tt) => tt.id == v);
                        // replace exercises with template exercise names (no sets)
                        final replaced = [
                          for (var i = 0; i < t.exerciseNames.length; i++)
                            ExerciseEditorState(
                              id: i < t.exerciseIds.length ? t.exerciseIds[i] : null,
                              name: t.exerciseNames[i],
                            ),
                        ];
                        exercises.clear();
                        exercises.addAll(replaced);
                        nameCtrl.text = t.name;
                      }
                    }),
                    decoration: const InputDecoration(labelText: 'Load template'),
                  ),
                  const SizedBox(height: 12),
                  Column(
                    children: [
                      for (var i = 0; i < exercises.length; i++)
                        (() {
                          final idx = i;
                          return exercises[idx].buildEditor(
                            setDialogState,
                            onRemove: () => setDialogState(() => exercises.removeAt(idx)),
                            previousSets: _previousSetsForExercise(exercises[idx].id, exercises[idx].nameController.text, previousExercises),
                            unitLabel: _useLbs ? 'lb' : 'kg',
                          );
                        })(),
                      TextButton.icon(
                        onPressed: () => setDialogState(() => exercises.add(ExerciseEditorState())),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Exercise'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  // build updated instance keeping same id and date
                  final exList = exercises.map((ee) {
                    final exName = ee.nameController.text.trim().isEmpty ? 'Exercise' : ee.nameController.text.trim();
                    final sets = ee.setEditors.map((se) {
                      final reps = int.tryParse(se.repsController.text) ?? 0;
                      final weight = double.tryParse(se.weightController.text) ?? 0.0;
                      final durationSec = int.tryParse(se.durationController.text);
                      return SetEntry(weightKg: weight, reps: reps, durationSeconds: durationSec);
                    }).toList();
                    return Exercise(
                      id: ee.id,
                      name: exName,
                      sets: sets,
                      createdAt: ee.createdAt,
                    );
                  }).toList();

                  final updated = WorkoutInstance(
                    id: inst.id,
                    templateId: selectedTemplateId,
                    date: inst.date,
                    exercises: exList,
                    createdAt: inst.createdAt,
                    finished: inst.finished,
                  );

                  await SharedPrefsService.saveWorkoutInstance(updated);
                  await _loadAll();
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Save Changes'),
              ),
            ],
          );
        });
      },
    );
  }

  String _templateNameForId(String? id) {
    if (id == null) return '';
    final t = _templates.where((tt) => tt.id == id);
    if (t.isEmpty) return '';
    return t.first.name;
  }

  /// [previous] is ordered newest first. Falls back to the name because workouts
  /// saved by older versions may have different exercise ids than their template.
  List<SetEntry> _previousSetsForExercise(String exerciseId, String exerciseName, List<Exercise> previous) {
    for (final exercise in previous) {
      if (exercise.id == exerciseId) return exercise.sets;
    }
    final name = exerciseName.trim().toLowerCase();
    if (name.isEmpty) return [];
    for (final exercise in previous) {
      if (exercise.name.trim().toLowerCase() == name) return exercise.sets;
    }
    return [];
  }

  Future<void> _setFinished(WorkoutInstance inst, bool finished) async {
    final updated = WorkoutInstance(
      id: inst.id,
      templateId: inst.templateId,
      date: inst.date,
      exercises: inst.exercises,
      createdAt: inst.createdAt,
      finished: finished,
    );
    await SharedPrefsService.saveWorkoutInstance(updated);
    await _loadAll();
  }

  Widget _buildInstanceTile(WorkoutInstance inst) {
    return Card(
      child: ExpansionTile(
        title: Text(inst.templateId != null ? 'From template • ${inst.date.toLocal().toIso8601String().substring(0, 10)}' : inst.date.toLocal().toIso8601String().substring(0, 10)),
        subtitle: Text('${inst.exercises.length} exercise(s)${inst.isFinished ? ' • Finished' : ''}'),
        children: [
          for (var i = 0; i < inst.exercises.length; i++)
            (() {
              final idx = i;
              final ex = inst.exercises[idx];
              final previousSets = _previousSetsForExercise(ex.id, ex.name, _previousExercises[inst.id] ?? []);
              return ListTile(
                title: Text(ex.name),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showEditExerciseDialog(inst, ex),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (previousSets.isNotEmpty) ...[
                      _buildPreviousSets(previousSets, _useLbs ? 'lb' : 'kg'),
                      const SizedBox(height: 6),
                    ],
                    for (final s in ex.sets)
                      Text('- ${s.reps} reps • ${s.weightKg.toStringAsFixed(1)} ${_useLbs ? 'lb' : 'kg'}${s.durationSeconds != null ? ' • ${s.durationSeconds}s' : ''}'),
                  ],
                ),
              );
            })(),
          OverflowBar(
            children: [
              TextButton(
                onPressed: () async {
                  await SharedPrefsService.deleteWorkoutInstance(inst.id, inst.date);
                  await _loadAll();
                },
                child: const Text('Delete'),
              ),
              TextButton(
                onPressed: () => _showEditWorkoutDialog(inst),
                child: const Text('Edit'),
              ),
              // past days are finished automatically, so there is nothing to toggle
              if (!inst.isPastDay)
                inst.finished
                    ? TextButton(
                        onPressed: () => _setFinished(inst, false),
                        child: const Text('Resume workout'),
                      )
                    : FilledButton(
                        onPressed: () => _setFinished(inst, true),
                        child: const Text('Finish workout'),
                      ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showEditExerciseDialog(WorkoutInstance inst, Exercise ex) async {
    // Create editor prefilled with this exercise data
    final editor = ExerciseEditorState(id: ex.id, createdAt: ex.createdAt, name: ex.name, existingSets: ex.sets);

    await showDialog(
      context: context,
      barrierDismissible: false, // a stray tap outside must not discard typed sets
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setDialogState) {
          Future<void> deleteExercise() async {
            final updatedExercises = inst.exercises.where((e) => e.id != ex.id).toList();
            final updatedInstance = WorkoutInstance(id: inst.id, templateId: inst.templateId, date: inst.date, exercises: updatedExercises, createdAt: inst.createdAt, finished: inst.finished);
            await SharedPrefsService.saveWorkoutInstance(updatedInstance);
            await _loadAll();
            if (ctx.mounted) Navigator.of(ctx).pop();
          }

          return AlertDialog(
            title: const Text('Edit Exercise'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ExerciseEditorState exposes buildEditor for full UI
                  editor.buildEditor(
                    setDialogState,
                    onRemove: () { deleteExercise(); },
                    previousSets: _previousSetsForExercise(ex.id, ex.name, _previousExercises[inst.id] ?? []),
                    unitLabel: _useLbs ? 'lb' : 'kg',
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
              TextButton(
                onPressed: () async {
                  // delete button in actions (red)
                  await deleteExercise();
                },
                child: Text('Delete', style: TextStyle(color: Colors.red[700])),
              ),
              ElevatedButton(
                onPressed: () async {
                  // Build updated Exercise keeping same id
                  final updatedSets = editor.setEditors.map((se) {
                    final reps = int.tryParse(se.repsController.text) ?? 0;
                    final weight = double.tryParse(se.weightController.text) ?? 0.0;
                    final durationSec = int.tryParse(se.durationController.text);
                    return SetEntry(weightKg: weight, reps: reps, durationSeconds: durationSec);
                  }).toList();

                  final updatedExercise = Exercise(id: ex.id, name: editor.nameController.text.trim().isEmpty ? ex.name : editor.nameController.text.trim(), sets: updatedSets, createdAt: ex.createdAt);

                  // Replace exercise in instance by index (safer than id-match in case of duplicates)
                  final idx = inst.exercises.indexWhere((e) => e.id == ex.id);
                  final updatedExercises = List<Exercise>.from(inst.exercises);
                  if (idx != -1) {
                    updatedExercises[idx] = updatedExercise;
                  } else {
                    // fallback - replace first occurrence with same name, otherwise append
                    final byName = updatedExercises.indexWhere((e) => e.name == ex.name);
                    if (byName != -1) {
                      updatedExercises[byName] = updatedExercise;
                    } else {
                      updatedExercises.add(updatedExercise);
                    }
                  }

                  final updatedInstance = WorkoutInstance(id: inst.id, templateId: inst.templateId, date: inst.date, exercises: updatedExercises, createdAt: inst.createdAt, finished: inst.finished);

                  await SharedPrefsService.saveWorkoutInstance(updatedInstance);
                  await _loadAll();
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Save'),
              ),
            ],
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = _selectedDate.toLocal().toIso8601String().substring(0, 10);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workouts'),
        actions: [
          IconButton(icon: const Icon(Icons.calendar_today), onPressed: _pickDate),
          IconButton(icon: const Icon(Icons.fitness_center), onPressed: _showCreateWorkoutDialog),
          IconButton(
            icon: Icon(_useLbs ? Icons.swap_horiz : Icons.swap_vert),
            tooltip: _useLbs ? 'Units: lbs (tap to switch to kg)' : 'Units: kg (tap to switch to lbs)',
            onPressed: _toggleUnit,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Text('Selected date: $dateLabel', style: const TextStyle(fontSize: 16)),
                const Spacer(),
                Text(_useLbs ? 'Units: lbs' : 'Units: kg'),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _instances.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('No workouts for $dateLabel', style: const TextStyle(fontSize: 18)),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 16,
                            runSpacing: 12,
                            alignment: WrapAlignment.center,
                            children: [
                              SizedBox(
                                width: 260,
                                height: 56,
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.list, size: 20),
                                  label: const Text('Templates'),
                                  onPressed: () => _showCreateWorkoutDialog(),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _instances.length,
                      itemBuilder: (ctx, i) => _buildInstanceTile(_instances[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Read-only box with the sets logged last time for an exercise.
Widget _buildPreviousSets(List<SetEntry> sets, String unitLabel) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.only(top: 4, bottom: 4),
        child: Text('Previous instance', style: TextStyle(color: Colors.grey, fontSize: 12)),
      ),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final set in sets)
              Text(
                '${set.reps} reps • ${set.weightKg.toStringAsFixed(1)} $unitLabel${set.durationSeconds != null ? ' • ${set.durationSeconds}s' : ''}',
                style: TextStyle(color: Colors.grey.shade700),
              ),
          ],
        ),
      ),
    ],
  );
}

/// helper small editors used inside dialog; kept local for simplicity
class ExerciseEditorState {
  final String id;
  final DateTime createdAt;
  final TextEditingController nameController;
  final List<SetEditorState> setEditors = [];

  ExerciseEditorState({String? id, DateTime? createdAt, String? name, List<SetEntry>? existingSets})
      : id = id ?? Exercise.create(name ?? '').id,
        createdAt = createdAt ?? DateTime.now(),
        nameController = TextEditingController(text: name ?? '') {
    if (existingSets != null) {
      for (final s in existingSets) {
        // create independent editor state copies so we don't mutate original objects
        setEditors.add(SetEditorState.fromSetEntry(s));
      }
    }
  }

  Widget buildEditor(
    void Function(void Function()) setState, {
    required VoidCallback onRemove,
    List<SetEntry> previousSets = const [],
    bool showAddSet = true,
    String unitLabel = 'kg',
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Exercise name'),
                  ),
                ),
                IconButton(icon: const Icon(Icons.delete), onPressed: onRemove),
              ],
            ),
            if (previousSets.isNotEmpty) _buildPreviousSets(previousSets, unitLabel),
            Column(
              children: [
                for (var i = 0; i < setEditors.length; i++)
                  (() {
                    final idx = i;
                    return setEditors[idx].buildEditor(setState, onRemove: () => setState(() => setEditors.removeAt(idx)), unitLabel: unitLabel);
                  })(),
                if (showAddSet)
                  TextButton.icon(
                    onPressed: () => setState(() => setEditors.add(SetEditorState())),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Set'),
                  ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class SetEditorState {
  final TextEditingController repsController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController durationController = TextEditingController();

  SetEditorState();

  SetEditorState.fromSetEntry(SetEntry s) {
    repsController.text = s.reps.toString();
    // SetEntry.weightKg is holding display units if service converted on load
    weightController.text = s.weightKg.toStringAsFixed(1);
    if (s.durationSeconds != null) durationController.text = s.durationSeconds.toString();
  }

  Widget buildEditor(void Function(void Function()) setState, {required VoidCallback onRemove, String unitLabel = 'kg'}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: TextField(controller: repsController, decoration: const InputDecoration(labelText: 'Reps'), keyboardType: TextInputType.number)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: weightController,
              decoration: InputDecoration(labelText: 'Weight ($unitLabel)'),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: TextField(controller: durationController, decoration: const InputDecoration(labelText: 'Seconds'), keyboardType: TextInputType.number)),
          IconButton(icon: const Icon(Icons.delete), onPressed: onRemove),
        ],
      ),
    );
  }
}