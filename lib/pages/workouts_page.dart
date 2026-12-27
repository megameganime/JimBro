import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/workout_score.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/pages/exercise_library_page.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/reorder_dialog.dart';
import 'package:jim_bro/widgets/score_badge.dart';
import 'package:jim_bro/widgets/suggest_field.dart';
import 'package:jim_bro/widgets/workout_calendar.dart';

/// Preferred width of the workout and exercise dialogs; narrower screens use what they have.
const double _editorWidth = 440;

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
  // what the scores are compared to, by workout instance id
  Map<String, ({List<Exercise> exercises, int? workoutScore})> _comparisons = {};
  List<String> _usedNames = [];
  // the user's own templates, followed by the built-in ones
  List<WorkoutTemplate> _templates = builtInTemplates;
  ExerciseLibrary _library = ExerciseLibrary();
  WeightUnit _unit = WeightUnit.kg;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final unit = await StorageService.getUnit();
    final templates = await _loadTemplates();
    final library = ExerciseLibrary(await StorageService.getCustomExercises());
    final instances = await StorageService.getWorkoutInstancesForDate(_selectedDate);
    final usedNames = await StorageService.getUsedExerciseNames();
    final previousExercises = <String, List<Exercise>>{};
    final comparisons = <String, ({List<Exercise> exercises, int? workoutScore})>{};
    for (final inst in instances) {
      final previous =
          await _lastTime(inst.templateId, inst.exercises.map((exercise) => exercise.name), before: inst.date);
      // finished workouts no longer show what was done last time, only how they compare
      if (!inst.isFinished) previousExercises[inst.id] = previous;
      final names = inst.exercises.map((exercise) => exercise.name);
      final previousWorkout = await StorageService.getPreviousWorkout(templateId: inst.templateId, before: inst.date);
      comparisons[inst.id] = (
        // the same template first, then any other workout
        exercises: [...previous, ...await StorageService.getEarlierExercises(names: names, before: inst.date)],
        workoutScore: previousWorkout == null ? null : scoreWorkout(previousWorkout, unit),
      );
    }
    if (!mounted) return;
    setState(() {
      _unit = unit;
      _templates = templates;
      _library = library;
      _instances = instances;
      _previousExercises = previousExercises;
      _comparisons = comparisons;
      _usedNames = usedNames;
    });
  }

  /// What was done last time with a template. Without one, or when it's new, the same exercises
  /// from any other workout.
  Future<List<Exercise>> _lastTime(String? templateId, Iterable<String> names, {required DateTime before}) async {
    final previous = await StorageService.getPreviousExercises(templateId: templateId, before: before);
    return previous.isNotEmpty ? previous : StorageService.getEarlierExercises(names: names, before: before);
  }

  Future<List<WorkoutTemplate>> _loadTemplates() async =>
      [...await StorageService.getWorkoutTemplates(), ...builtInTemplates];

  /// What to suggest for exercise names, the user's most used ones first.
  Iterable<String> get _nameOptions => _usedNames.followedBy(_library.exercises.map((exercise) => exercise.name));

  Future<void> _reloadLibrary() async {
    final library = ExerciseLibrary(await StorageService.getCustomExercises());
    if (mounted) setState(() => _library = library);
  }

  Future<void> _openLibrary() async {
    await Navigator.of(context).pushNamed('/exercises');
    await _reloadLibrary();
  }

  List<DropdownMenuItem<String?>> _templateItems() => [
        const DropdownMenuItem(value: null, child: Text('None / New')),
        for (final template in _templates)
          DropdownMenuItem(
            value: template.id,
            child: Text(
              template.isBuiltIn ? 'Built-in: ${template.name}' : template.name,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ];

  /// Button above the exercises in the workout dialogs.
  Widget _changeOrderButton(
    BuildContext context,
    List<ExerciseEditorState> exercises,
    void Function(List<ExerciseEditorState>) onChanged,
  ) {
    if (exercises.length < 2) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        icon: const Icon(Icons.swap_vert),
        label: const Text('Change order'),
        onPressed: () async {
          final order = await showReorderDialog(
            context,
            title: 'Change order',
            labels: [for (final exercise in exercises) exercise.displayName],
          );
          if (order != null && context.mounted) onChanged([for (final index in order) exercises[index]]);
        },
      ),
    );
  }

  /// Whether to put changes into [template] itself or into a new one. Null if cancelled.
  Future<bool?> _askUpdateTemplate(BuildContext context, WorkoutTemplate template) => showGlassDialog<bool>(
        context: context,
        builder: (ctx) => GlassDialog(
          title: const Text('Save template'),
          content: Text('Update "${template.name}" or keep it and save a new template?'),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            OutlinedButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Save as new')),
            ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Update')),
          ],
        ),
      );

  /// Buttons below the exercises in the workout dialogs.
  Widget _addExerciseButtons(BuildContext context, void Function(ExerciseEditorState) onAdd) {
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        TextButton.icon(
          onPressed: () async {
            final picked = await pickExercise(context);
            await _reloadLibrary(); // it may have just been created
            if (picked != null && context.mounted) onAdd(ExerciseEditorState(id: picked.id, name: picked.name));
          },
          icon: const Icon(Icons.search),
          label: const Text('From library'),
        ),
        TextButton.icon(
          onPressed: () => onAdd(ExerciseEditorState()),
          icon: const Icon(Icons.add),
          label: const Text('Add Exercise'),
        ),
      ],
    );
  }

  Future<void> _saveWorkout(WorkoutInstance workout) async {
    // undoing something from before would undo this change too
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    await StorageService.saveWorkoutInstance(workout);
    await _afterChange();
  }

  Future<void> _afterChange() async {
    unawaited(Reminders.instance.update()); // workouts burn calories
    await _loadAll();
  }

  Future<void> _pickDate() async {
    final workoutDays = await StorageService.getWorkoutDays();
    if (!mounted) return;
    final d = await pickWorkoutDay(context, selected: _selectedDate, workoutDays: workoutDays);
    if (d != null) {
      setState(() => _selectedDate = d);
      await _loadAll();
    }
  }

  Future<void> _toggleUnit() async {
    await StorageService.setUnit(_unit.other);
    await _loadAll();
  }

  Future<void> _showCreateWorkoutDialog() async {
    final nameCtrl = TextEditingController();
    String? selectedTemplateId;
    WorkoutTemplate? loadedTemplate; // the selected template once its exercises are filled in
    List<ExerciseEditorState> exercises = [];
    List<Exercise> previousExercises = [];

    await showGlassDialog(
      context: context,
      barrierDismissible: false, // a stray tap outside must not discard typed sets
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setDialogState) {
          Future<void> loadTemplate(String id) async {
            final t = _templates.firstWhere((tt) => tt.id == id);
            nameCtrl.text = t.name;
            final loadedExercises = ExerciseEditorState.fromTemplate(t);
            final loadedPrevious = await _lastTime(id, t.exerciseNames, before: _selectedDate);
            if (selectedTemplateId != id) return;
            setDialogState(() {
              loadedTemplate = t;
              exercises = loadedExercises;
              previousExercises = loadedPrevious;
            });
          }

          // An unchanged template doesn't need saving again. Sets are not part of a template.
          bool canSaveTemplate() {
            if (selectedTemplateId == null) return true;
            final template = loadedTemplate;
            if (template == null) return false; // still loading
            final names = exercises.map((e) => e.nameController.text.trim()).where((name) => name.isNotEmpty).toList();
            return nameCtrl.text.trim() != template.name.trim() ||
                !listEquals(names, template.exerciseNames.map((name) => name.trim()).toList());
          }

          return ListenableBuilder(
            // typing in a name can change whether the template can be saved
            listenable: Listenable.merge([nameCtrl, for (final e in exercises) e.nameController]),
            builder: (ctx, _) => GlassDialog(
              title: const Text('Create Workout'),
              content: Column(
                children: [
                  const SizedBox(width: _editorWidth),
                  SuggestField(
                    controller: nameCtrl,
                    options: _templates.map((template) => template.name),
                    decoration: const InputDecoration(labelText: 'Workout name'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String?>(
                          isExpanded: true, // long names are cut off instead of overflowing
                          initialValue: selectedTemplateId,
                          items: _templateItems(),
                          onChanged: (v) => setDialogState(() {
                            selectedTemplateId = v;
                            loadedTemplate = null;
                            exercises = [];
                            previousExercises = [];
                            if (v != null) loadTemplate(v);
                          }),
                          decoration: const InputDecoration(labelText: 'Load template'),
                        ),
                      ),
                      if (selectedTemplateId != null && !builtInTemplates.any((t) => t.id == selectedTemplateId))
                        IconButton(
                          tooltip: 'Delete template',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final shouldDelete = await showGlassDialog<bool>(
                                  context: ctx,
                                  builder: (confirmContext) => GlassDialog(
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
                            await StorageService.deleteWorkoutTemplate(selectedTemplateId!);
                            final templates = await _loadTemplates();
                            if (!ctx.mounted) return;
                            setDialogState(() {
                              _templates = templates;
                              selectedTemplateId = null;
                              loadedTemplate = null;
                              exercises = [];
                              previousExercises = [];
                              nameCtrl.clear();
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _changeOrderButton(ctx, exercises, (sorted) => setDialogState(() => exercises = sorted)),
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
                            unit: _unit,
                            library: _library,
                            reloadLibrary: _reloadLibrary,
                            nameOptions: _nameOptions,
                          );
                        })(),
                      _addExerciseButtons(ctx, (added) => setDialogState(() => exercises.add(added))),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () async {
                    final workoutName = nameCtrl.text.trim();
                    if (workoutName.isEmpty) return;
                    final exList = [for (final editor in exercises) editor.toExercise(_unit)];

                    final instance = WorkoutInstance.create(
                      templateId: selectedTemplateId,
                      name: workoutName,
                      date: _selectedDate,
                      exercises: exList,
                    );
                    await _saveWorkout(instance);
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Add Workout'),
                ),
                if (canSaveTemplate())
                  OutlinedButton(
                    onPressed: () async {
                      final workoutName = nameCtrl.text.trim();
                      if (workoutName.isEmpty) return;
                      final current = loadedTemplate;
                      final canUpdate = current != null && !current.isBuiltIn;
                      final update = canUpdate ? await _askUpdateTemplate(ctx, current) : false;
                      if (update == null) return;
                      final templateExercises = exercises.where((exercise) => exercise.nameController.text.trim().isNotEmpty).toList();
                      final names = templateExercises.map((exercise) => exercise.nameController.text.trim()).toList();
                      final ids = templateExercises.map((exercise) => exercise.id).toList();
                      final targets = templateExercises.map((exercise) => exercise.target).toList();
                      final template = update
                          // the same id, so what was done last time still belongs to it
                          ? WorkoutTemplate(
                              id: current.id,
                              name: workoutName,
                              exerciseNames: names,
                              exerciseIds: ids,
                              exerciseTargets: targets,
                              createdAt: current.createdAt,
                            )
                          : WorkoutTemplate.create(workoutName, names, ids, targets);
                      await StorageService.saveWorkoutTemplate(template);
                      await _loadAll();
                      if (!ctx.mounted) return;
                      if (update && exercises.any((exercise) => exercise.setEditors.isNotEmpty)) {
                        // sets were already typed in, so let the user go on and add the workout
                        setDialogState(() => loadedTemplate = template);
                      } else {
                        Navigator.of(ctx).pop();
                      }
                    },
                    child: Text(loadedTemplate == null || loadedTemplate!.isBuiltIn ? 'Save New Template' : 'Save Template'),
                  ),
              ],
            ),
          );
        });
      },
    );
  }

  // ----- new: edit an existing workout instance -----
  Future<void> _showEditWorkoutDialog(WorkoutInstance inst) async {
    // prepare editors prefilled with instance data (weights are in display units already from getWorkoutInstancesForDate)
    String? selectedTemplateId = inst.templateId;
    final nameCtrl = TextEditingController(text: inst.name);
    // preserve original exercise ids by passing them into the editor
    final exercises = inst.exercises.map((e) {
      final ee = ExerciseEditorState(id: e.id, createdAt: e.createdAt, name: e.name, target: e.target, existingSets: e.sets);
      return ee;
    }).toList();
    List<Exercise> previousExercises = _previousExercises[inst.id] ?? [];

    await showGlassDialog(
      context: context,
      barrierDismissible: false, // a stray tap outside must not discard typed sets
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setDialogState) {
          Future<void> loadPrevious(String? id) async {
            if (inst.isFinished) return;
            final names = [for (final exercise in exercises) exercise.nameController.text];
            final loadedPrevious = await _lastTime(id, names, before: inst.date);
            if (!ctx.mounted || selectedTemplateId != id) return;
            setDialogState(() => previousExercises = loadedPrevious);
          }

          return GlassDialog(
            title: const Text('Edit Workout'),
            content: Column(
              children: [
                const SizedBox(width: _editorWidth),
                SuggestField(
                  controller: nameCtrl,
                  options: _templates.map((template) => template.name),
                  decoration: const InputDecoration(labelText: 'Workout name'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  isExpanded: true, // long names are cut off instead of overflowing
                  // the template may have been deleted since
                  initialValue: _templates.any((template) => template.id == selectedTemplateId) ? selectedTemplateId : null,
                  items: _templateItems(),
                  onChanged: (v) => setDialogState(() {
                    selectedTemplateId = v;
                    previousExercises = [];
                    if (v != null) {
                      final t = _templates.firstWhere((tt) => tt.id == v);
                      // replace exercises with template exercise names (no sets)
                      exercises.clear();
                      exercises.addAll(ExerciseEditorState.fromTemplate(t));
                      nameCtrl.text = t.name;
                    }
                    loadPrevious(v);
                  }),
                  decoration: const InputDecoration(labelText: 'Load template'),
                ),
                const SizedBox(height: 12),
                _changeOrderButton(ctx, exercises, (sorted) => setDialogState(() => exercises.setAll(0, sorted))),
                Column(
                  children: [
                    for (var i = 0; i < exercises.length; i++)
                      (() {
                        final idx = i;
                        return exercises[idx].buildEditor(
                          setDialogState,
                          onRemove: () => setDialogState(() => exercises.removeAt(idx)),
                          previousSets: _previousSetsForExercise(exercises[idx].id, exercises[idx].nameController.text, previousExercises),
                          unit: _unit,
                          library: _library,
                          reloadLibrary: _reloadLibrary,
                          nameOptions: _nameOptions,
                        );
                      })(),
                    _addExerciseButtons(ctx, (added) => setDialogState(() => exercises.add(added))),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  // build updated instance keeping same id and date
                  final exList = [for (final editor in exercises) editor.toExercise(_unit)];

                  final updated = WorkoutInstance(
                    id: inst.id,
                    templateId: selectedTemplateId,
                    name: nameCtrl.text.trim().isEmpty ? null : nameCtrl.text.trim(),
                    date: inst.date,
                    exercises: exList,
                    createdAt: inst.createdAt,
                    finished: inst.finished,
                  );

                  await _saveWorkout(updated);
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

  /// Workouts saved before they had names only have one if their template still existed.
  String _titleOf(WorkoutInstance inst) => inst.name ?? (inst.templateId == null ? 'Workout' : 'From template');

  Future<void> _deleteWorkout(WorkoutInstance inst) async {
    final undo = await StorageService.deleteWorkoutInstance(inst.id);
    await _afterChange();
    if (mounted) _offerUndo(_titleOf(inst), undo);
  }

  void _offerUndo(String name, Future<void> Function() undo) => offerUndo(context, name, () async {
        await undo();
        await _afterChange();
      });

  /// Starts the same workout again today.
  Future<void> _repeatWorkout(WorkoutInstance inst) async {
    setState(() => _selectedDate = DateTime.now());
    await _saveWorkout(WorkoutInstance.create(
      templateId: inst.templateId,
      name: inst.name,
      date: _selectedDate,
      exercises: [
        for (final exercise in inst.exercises)
          Exercise(id: exercise.id, name: exercise.name, sets: [], target: exercise.target),
      ],
    ));
  }

  Future<void> _saveAsTemplate(WorkoutInstance inst) async {
    final controller = TextEditingController(text: inst.name);
    final name = await showGlassDialog<String>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: const Text('Save as template'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Template name')),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) Navigator.of(ctx).pop(name);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (name == null) return;
    final template = WorkoutTemplate.create(
      name,
      [for (final exercise in inst.exercises) exercise.name],
      [for (final exercise in inst.exercises) exercise.id],
      [for (final exercise in inst.exercises) exercise.target],
    );
    await StorageService.saveWorkoutTemplate(template);
    // a workout from another template stays part of that one's history
    if (inst.templateId == null) {
      await _saveWorkout(WorkoutInstance(
        id: inst.id,
        templateId: template.id,
        name: inst.name ?? name,
        date: inst.date,
        exercises: inst.exercises,
        createdAt: inst.createdAt,
        finished: inst.finished,
      ));
    } else {
      await _loadAll();
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Saved template $name')));
    }
  }

  Widget _buildInstanceTile(WorkoutInstance inst) {
    final previousByIndex = [
      for (final ex in inst.exercises) _previousSetsForExercise(ex.id, ex.name, _previousExercises[inst.id] ?? []),
    ];
    // sets logged so far compared to last time; extra sets don't count beyond an exercise's share
    final previousTotal = previousByIndex.fold(0, (sum, sets) => sum + sets.length);
    var loggedTotal = 0;
    for (var i = 0; i < inst.exercises.length; i++) {
      loggedTotal += min(inst.exercises[i].sets.length, previousByIndex[i].length);
    }

    final comparison = _comparisons[inst.id];
    final score = scoreWorkout(inst, _unit);

    return GlassCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.fromLTRB(20, 10, 16, 10),
        childrenPadding: const EdgeInsets.only(bottom: 12),
        title: Text(_titleOf(inst), style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${inst.exercises.length} exercise(s)${inst.isFinished ? ' • Finished' : ''}'),
            if (score > 0) ...[
              const SizedBox(height: 6),
              ScoreBadge(score: score, previous: comparison?.workoutScore, inProgress: !inst.isFinished),
            ],
            if (previousTotal > 0) ...[
              const SizedBox(height: 10),
              GradientBar(
                value: loggedTotal / previousTotal,
                // too many dividers would hide the bar
                segments: previousTotal <= 24 ? previousTotal : 1,
                semanticLabel: 'Sets logged compared to last time',
              ),
              const SizedBox(height: 6),
              Text('$loggedTotal of $previousTotal sets from last time', style: const TextStyle(fontSize: 12)),
            ],
          ],
        ),
        children: [
          for (var i = 0; i < inst.exercises.length; i++)
            (() {
              final idx = i;
              final ex = inst.exercises[idx];
              final previousSets = previousByIndex[idx];
              final lastSets = _previousSetsForExercise(ex.id, ex.name, comparison?.exercises ?? []);
              final exerciseScore = scoreSets(ex.sets, _unit);
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                title: Row(
                  children: [
                    Flexible(child: Text(ex.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                    if (_library.find(ex.name) case final info?)
                      IconButton(
                        tooltip: 'About ${ex.name}',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.info_outline, size: 20),
                        onPressed: () async {
                          await showExerciseInfo(context, info, _library);
                          await _reloadLibrary();
                        },
                      ),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showEditExerciseDialog(inst, ex),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (ex.target != null) _TargetText(ex.target!),
                    if (exerciseScore > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: ScoreBadge(
                          score: exerciseScore,
                          previous: lastSets.isEmpty ? null : scoreSets(lastSets, _unit),
                          inProgress: !inst.isFinished && ex.sets.length < lastSets.length,
                        ),
                      ),
                    if (previousSets.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      GradientBar(value: ex.sets.length / previousSets.length, height: 5, semanticLabel: '${ex.name} sets'),
                      const SizedBox(height: 6),
                      _PreviousSets(previousSets, _unit),
                      const SizedBox(height: 6),
                    ],
                    for (final s in ex.sets)
                      Text(
                        '- ${_describeSet(s, _unit)}',
                        style: TextStyle(color: context.palette.ink, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
              );
            })(),
          OverflowBar(
            children: [
              PopupMenuButton<void Function()>(
                tooltip: 'More',
                onSelected: (action) => action(),
                itemBuilder: (context) => [
                  if (!DateUtils.isSameDay(inst.date, DateTime.now()))
                    PopupMenuItem(value: () => _repeatWorkout(inst), child: const Text('Repeat today')),
                  if (inst.exercises.isNotEmpty)
                    PopupMenuItem(value: () => _saveAsTemplate(inst), child: const Text('Save as template')),
                  PopupMenuItem(
                    value: () => _deleteWorkout(inst),
                    child: Text('Delete', style: TextStyle(color: context.palette.red)),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => _showEditWorkoutDialog(inst),
                child: const Text('Edit'),
              ),
              // past days are finished automatically, so there is nothing to toggle
              if (!inst.isPastDay)
                inst.finished
                    ? TextButton(
                        onPressed: () => _saveWorkout(inst.copyWith(finished: false)),
                        child: const Text('Resume workout'),
                      )
                    : FilledButton(
                        onPressed: () => _saveWorkout(inst.copyWith(finished: true)),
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
    final editor = ExerciseEditorState(id: ex.id, createdAt: ex.createdAt, name: ex.name, target: ex.target, existingSets: ex.sets);

    await showGlassDialog(
      context: context,
      barrierDismissible: false, // a stray tap outside must not discard typed sets
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setDialogState) {
          Future<void> deleteExercise() async {
            final undo = await StorageService.deleteWorkoutExercise(inst.id, inst.exercises.indexOf(ex));
            await _afterChange();
            if (ctx.mounted) Navigator.of(ctx).pop();
            if (mounted) _offerUndo(ex.name, undo);
          }

          return GlassDialog(
            title: const Text('Edit Exercise'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: _editorWidth),
                // ExerciseEditorState exposes buildEditor for full UI
                editor.buildEditor(
                  setDialogState,
                  onRemove: () { deleteExercise(); },
                  previousSets: _previousSetsForExercise(editor.id, editor.nameController.text, _previousExercises[inst.id] ?? []),
                  unit: _unit,
                  library: _library,
                  reloadLibrary: _reloadLibrary,
                  nameOptions: _nameOptions,
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
              TextButton(
                onPressed: () async {
                  // delete button in actions (red)
                  await deleteExercise();
                },
                child: Text('Delete', style: TextStyle(color: context.palette.red)),
              ),
              ElevatedButton(
                onPressed: () async {
                  final updatedExercise = editor.toExercise(_unit, unnamed: ex.name);
                  final updatedExercises = [for (final e in inst.exercises) identical(e, ex) ? updatedExercise : e];

                  await _saveWorkout(inst.copyWith(exercises: updatedExercises));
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
    final dateLabel = Formats.date(_selectedDate);
    return GlassScaffold(
      appBar: glassAppBar(
        context,
        title: const Text('Workouts'),
        actions: [
          IconButton(tooltip: 'Pick date', icon: const Icon(Icons.calendar_today), onPressed: _pickDate),
          IconButton(tooltip: 'Create workout', icon: const Icon(Icons.fitness_center), onPressed: _showCreateWorkoutDialog),
          IconButton(
            icon: Icon(_unit == WeightUnit.lb ? Icons.swap_horiz : Icons.swap_vert),
            tooltip: 'Units: ${_unit.label} (tap to switch to ${_unit.other.label})',
            onPressed: _toggleUnit,
          ),
        ],
      ),
      body: Builder(
        builder: (context) => ListView(
          padding: glassPagePadding(context, maxWidth: 820),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Eyebrow('Selected date'),
                    GradientText(dateLabel, fontSize: 30, gradient: AppGradients.brand),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('Units: ${_unit.label}', style: TextStyle(color: context.palette.ink2)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.menu_book, size: 20),
                label: const Text('Exercise library'),
                onPressed: _openLibrary,
              ),
            ),
            const SizedBox(height: 16),
            if (_instances.isEmpty)
              GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
                child: Column(
                  children: [
                    const GradientMask(child: Icon(Icons.fitness_center, color: Colors.white, size: 44)),
                    const SizedBox(height: 14),
                    Text('No workouts for $dateLabel', style: const TextStyle(fontSize: 18), textAlign: TextAlign.center),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.list, size: 20),
                      label: const Text('Templates'),
                      onPressed: _showCreateWorkoutDialog,
                    ),
                  ],
                ),
              )
            else
              for (final inst in _instances)
                Padding(
                  key: ValueKey(inst.id),
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _buildInstanceTile(inst),
                ),
          ],
        ),
      ),
    );
  }
}

/// One line describing [set], whose weight is already in [unit].
String _describeSet(SetEntry set, WeightUnit unit) =>
    '${set.reps} reps • ${unit.format(set.weightKg)}${set.durationSeconds != null ? ' • ${set.durationSeconds}s' : ''}';

/// What the template says to aim for.
class _TargetText extends StatelessWidget {
  final String target;

  const _TargetText(this.target);

  @override
  Widget build(BuildContext context) =>
      Text('Target: $target', style: TextStyle(color: context.palette.ink2, fontSize: 13));
}

/// Read-only box with the sets logged last time for an exercise.
class _PreviousSets extends StatelessWidget {
  final List<SetEntry> sets;
  final WeightUnit unit;

  const _PreviousSets(this.sets, this.unit);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: Text('Previous instance', style: TextStyle(color: p.muted, fontSize: 12)),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: p.soft,
            border: Border.all(color: p.track),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final set in sets)
                Text(
                  _describeSet(set, unit),
                  style: TextStyle(color: p.ink2),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// helper small editors used inside dialog; kept local for simplicity
class ExerciseEditorState {
  String id;
  final DateTime createdAt;
  final String? target;
  final TextEditingController nameController;
  final List<SetEditorState> setEditors = [];

  ExerciseEditorState({String? id, DateTime? createdAt, String? name, this.target, List<SetEntry>? existingSets})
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

  static List<ExerciseEditorState> fromTemplate(WorkoutTemplate template) => [
        for (var i = 0; i < template.exerciseNames.length; i++)
          ExerciseEditorState(
            id: i < template.exerciseIds.length ? template.exerciseIds[i] : null,
            name: template.exerciseNames[i],
            target: i < template.exerciseTargets.length ? template.exerciseTargets[i] : null,
          ),
      ];

  String get displayName {
    final name = nameController.text.trim();
    return name.isEmpty ? 'Exercise' : name;
  }

  /// The typed values. Weights stay in the user's [unit]; saveWorkoutInstance converts them.
  Exercise toExercise(WeightUnit unit, {String unnamed = 'Exercise'}) {
    final name = nameController.text.trim();
    return Exercise(
      id: id,
      name: name.isEmpty ? unnamed : name,
      createdAt: createdAt,
      target: target,
      sets: [
        for (final set in setEditors)
          SetEntry(
            weightKg: unit.tryParse(set.weightController.text) ?? 0.0,
            reps: int.tryParse(set.repsController.text) ?? 0,
            durationSeconds: int.tryParse(set.durationController.text),
          ),
      ],
    );
  }

  /// Swap and guidance for exercises in the library; others can be added to it.
  Widget _buildLibraryActions(
    void Function(void Function()) setState,
    ExerciseLibrary library,
    Future<void> Function() reloadLibrary,
  ) {
    return ListenableBuilder(
      listenable: nameController,
      builder: (context, _) {
        final name = nameController.text.trim();
        if (name.isEmpty) return const SizedBox.shrink();
        final info = library.find(name);
        Widget button(IconData icon, String label, Future<void> Function() onPressed) => TextButton.icon(
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 8)),
              icon: Icon(icon, size: 18),
              label: Text(label),
              onPressed: () async {
                await onPressed();
                await reloadLibrary();
                if (context.mounted) setState(() {});
              },
            );
        return Wrap(
          children: info == null
              ? [button(Icons.bookmark_add_outlined, 'Add to library', () => showExerciseForm(context, library, name: name))]
              : [
                  button(Icons.swap_horiz, 'Swap', () async {
                    final replacement = await pickReplacement(context, info, library);
                    if (replacement == null) return;
                    id = replacement.id; // shows what was done last time for the new exercise
                    nameController.text = replacement.name;
                  }),
                  button(Icons.info_outline, 'How to', () => showExerciseInfo(context, info, library)),
                ],
        );
      },
    );
  }

  Widget buildEditor(
    void Function(void Function()) setState, {
    required VoidCallback onRemove,
    required ExerciseLibrary library,
    required Future<void> Function() reloadLibrary,
    required Iterable<String> nameOptions,
    List<SetEntry> previousSets = const [],
    bool showAddSet = true,
    required WeightUnit unit,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: SuggestField(
                    controller: nameController,
                    options: nameOptions,
                    maxLines: 3,
                    onChanged: (_) => setState(() {}), // shows what was done last time for the new name
                    decoration: const InputDecoration(labelText: 'Exercise name'),
                  ),
                ),
                IconButton(icon: const Icon(Icons.delete), onPressed: onRemove),
              ],
            ),
            _buildLibraryActions(setState, library, reloadLibrary),
            if (target != null)
              Padding(padding: const EdgeInsets.fromLTRB(8, 2, 8, 4), child: _TargetText(target!)),
            if (previousSets.isNotEmpty) ...[
              const SizedBox(height: 6),
              _PreviousSets(previousSets, unit),
              const SizedBox(height: 4),
            ],
            Column(
              children: [
                for (var i = 0; i < setEditors.length; i++)
                  (() {
                    final idx = i;
                    return setEditors[idx].buildEditor(setState, onRemove: () => setState(() => setEditors.removeAt(idx)), unit: unit, suggestions: [
                      // the other sets of this workout, then the ones from last time
                      for (final (j, set) in setEditors.indexed)
                        if (j != idx) (reps: set.repsController.text, weight: set.weightController.text, seconds: set.durationController.text),
                      for (final set in previousSets)
                        (reps: '${set.reps}', weight: Formats.decimal(set.weightKg), seconds: '${set.durationSeconds ?? ''}'),
                    ]);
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
    weightController.text = Formats.decimal(s.weightKg);
    if (s.durationSeconds != null) durationController.text = s.durationSeconds.toString();
  }

  Widget buildEditor(
    void Function(void Function()) setState, {
    required VoidCallback onRemove,
    required WeightUnit unit,
    required List<({String reps, String weight, String seconds})> suggestions,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Builder(
        builder: (context) {
          // leave room for numbers like 170.5 on the narrowest screens
          final padding = EdgeInsets.symmetric(horizontal: MediaQuery.sizeOf(context).width < 300 ? 2 : 8, vertical: 8);
          Widget field(TextEditingController controller, String label, Iterable<String> options, {required int flex, bool decimal = false}) => Expanded(
                flex: flex,
                child: SuggestField(
                  controller: controller,
                  options: options,
                  decoration: InputDecoration(labelText: label, contentPadding: padding),
                  keyboardType: TextInputType.numberWithOptions(decimal: decimal),
                ),
              );
          return Row(
            children: [
              field(repsController, 'Reps', suggestions.map((set) => set.reps), flex: 5),
              const SizedBox(width: 6),
              field(weightController, unit.label, suggestions.map((set) => set.weight), flex: 6, decimal: true),
              const SizedBox(width: 6),
              field(durationController, 'Sec', suggestions.map((set) => set.seconds), flex: 5),
              IconButton(icon: const Icon(Icons.delete), visualDensity: VisualDensity.compact, onPressed: onRemove),
            ],
          );
        },
      ),
    );
  }
}
