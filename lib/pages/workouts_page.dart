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
import 'package:jim_bro/pages/exercise_page.dart';
import 'package:jim_bro/pages/training_page.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/exercise_editor.dart';
import 'package:jim_bro/widgets/day_change.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/muscle_sets.dart';
import 'package:jim_bro/widgets/notes.dart';
import 'package:jim_bro/widgets/reorder_dialog.dart';
import 'package:jim_bro/widgets/menu.dart';
import 'package:jim_bro/widgets/score_badge.dart';
import 'package:jim_bro/widgets/share.dart';
import 'package:jim_bro/widgets/set_kind.dart';
import 'package:jim_bro/widgets/suggest_field.dart';
import 'package:jim_bro/widgets/template_items.dart';
import 'package:jim_bro/widgets/workout_calendar.dart';

/// Preferred width of the workout and exercise dialogs; narrower screens use what they have.
const double _editorWidth = 440;

class WorkoutsPage extends StatefulWidget {
  /// Whether to start with a new workout.
  final bool create;

  const WorkoutsPage({super.key, this.create = false});

  @override
  WorkoutsPageState createState() => WorkoutsPageState();
}

class WorkoutsPageState extends State<WorkoutsPage> with DayChange {
  DateTime _selectedDate = DateTime.now();
  List<WorkoutInstance> _instances = [];
  WorkoutInstance? _late; // the one of [_instances] that went on after midnight
  // what was done last time, by workout instance id
  Map<String, List<Exercise>> _previousExercises = {};
  // what the scores are compared to, by workout instance id
  Map<String, ({List<Exercise> exercises, WorkoutInstance? workout})> _comparisons = {};
  List<String> _usedNames = [];
  // the user's own templates, followed by the built-in ones
  List<WorkoutTemplate> _templates = builtInTemplates;
  ExerciseLibrary _library = ExerciseLibrary();
  Map<String, String> _pinnedNotes = {};
  WeightUnit _unit = WeightUnit.kg;

  @override
  void initState() {
    super.initState();
    _loadFirst();
  }

  Future<void> _loadFirst() async {
    if (!widget.create) _selectedDate = (await StorageService.getLateWorkout())?.date ?? _selectedDate;
    await _loadAll();
    if (widget.create && mounted) await _showCreateWorkoutDialog();
  }

  @override
  WorkoutInstance? get lateWorkout => _late;

  @override
  Future<void> onNewDay(DateTime lastDay) async {
    final late = await StorageService.getLateWorkout();
    if (!mounted) return;
    // a dialog or a workout on top of this page belongs to the day it was opened on
    final isInFront = ModalRoute.of(context)?.isCurrent ?? false;
    final wasToday = DateUtils.isSameDay(_selectedDate, lastDay) || DateUtils.isSameDay(_selectedDate, _late?.date);
    if (isInFront && late == null && wasToday) _selectedDate = DateTime.now();
    await _loadAll();
  }

  Future<void> _loadAll() async {
    final unit = await StorageService.getUnit();
    final templates = await StorageService.getAllTemplates();
    final library = await StorageService.getExerciseLibrary();
    final pinnedNotes = await StorageService.getPinnedNotes();
    final instances = await StorageService.getWorkoutInstancesForDate(_selectedDate);
    final usedNames = await StorageService.getUsedExerciseNames();
    final previousExercises = <String, List<Exercise>>{};
    final comparisons = <String, ({List<Exercise> exercises, WorkoutInstance? workout})>{};
    for (final inst in instances) {
      final previous =
          await StorageService.getLastTime(inst.templateId, inst.exercises.map((exercise) => exercise.name), before: inst.date);
      // finished workouts no longer show what was done last time, only how they compare
      if (!inst.isFinished) previousExercises[inst.id] = previous;
      final names = inst.exercises.map((exercise) => exercise.name);
      final previousWorkout = await StorageService.getPreviousWorkout(templateId: inst.templateId, before: inst.date);
      comparisons[inst.id] = (
        // the same template first, then any other workout
        exercises: [...previous, ...await StorageService.getEarlierExercises(names: names, before: inst.date)],
        workout: previousWorkout,
      );
    }
    if (!mounted) return;
    setState(() {
      _unit = unit;
      _templates = templates;
      _library = library;
      _pinnedNotes = pinnedNotes;
      _instances = instances;
      _late = DateUtils.isSameDay(_selectedDate, DateTime.now()) ? null : instances.where((inst) => !inst.isFinished).lastOrNull;
      _previousExercises = previousExercises;
      _comparisons = comparisons;
      _usedNames = usedNames;
    });
  }

  /// What to suggest for exercise names, the user's most used ones first.
  Iterable<String> get _nameOptions => _usedNames.followedBy(_library.exercises.map((exercise) => exercise.name));

  Future<void> _reloadLibrary() async {
    final library = await StorageService.getExerciseLibrary();
    final pinnedNotes = await StorageService.getPinnedNotes();
    if (!mounted) return;
    setState(() {
      _library = library;
      _pinnedNotes = pinnedNotes;
    });
  }

  Future<void> _openExercise(Exercise exercise) async {
    await openExercise(context, exercise.name);
    await _reloadLibrary();
  }

  Future<void> _openLibrary() async {
    await Navigator.of(context).pushNamed('/exercises');
    await _reloadLibrary();
  }

  /// Button above the exercises in the workout dialogs.
  Widget _changeOrderButton(
    BuildContext context,
    List<ExerciseEditorState> exercises,
    void Function(List<ExerciseEditorState>) onChanged,
  ) {
    if (exercises.length < 2) return const SizedBox.shrink();
    return TextButton.icon(
      icon: const Icon(Icons.swap_vert),
      label: const Text('Change order'),
      onPressed: () async {
        final order = await showReorderDialog(
          context,
          title: 'Change order',
          labels: [for (final exercise in exercises) exercise.displayName],
        );
        if (order != null && context.mounted) onChanged(ExerciseEditorState.sort(exercises, order));
      },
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
            final loadedPrevious = await StorageService.getLastTime(id, t.exerciseNames, before: _selectedDate);
            if (selectedTemplateId != id) return;
            setDialogState(() {
              loadedTemplate = t;
              exercises = loadedExercises;
              previousExercises = loadedPrevious;
            });
          }

          Future<void> deleteTemplate() async {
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
            final templates = await StorageService.getAllTemplates();
            if (!ctx.mounted) return;
            setDialogState(() {
              _templates = templates;
              selectedTemplateId = null;
              loadedTemplate = null;
              exercises = [];
              previousExercises = [];
              nameCtrl.clear();
            });
          }

          Future<void> addShared() async {
            final template = await showAddSharedTemplate(ctx, _library);
            if (template == null) return;
            await _reloadLibrary();
            final templates = await StorageService.getAllTemplates();
            if (!ctx.mounted) return;
            setDialogState(() {
              _templates = templates;
              selectedTemplateId = template.id;
              loadedTemplate = null;
            });
            await loadTemplate(template.id);
          }

          // An unchanged template doesn't need saving again. Sets are not part of a template.
          bool canSaveTemplate() {
            if (selectedTemplateId == null) return true;
            final template = loadedTemplate;
            if (template == null) return false; // still loading
            final named = exercises.where((exercise) => exercise.nameController.text.trim().isNotEmpty);
            final names = named.map((exercise) => exercise.nameController.text.trim()).toList();
            return nameCtrl.text.trim() != template.name.trim() ||
                !listEquals(names, template.exerciseNames.map((name) => name.trim()).toList()) ||
                !listEquals(named.map((exercise) => exercise.target).toList(), template.exerciseTargets) ||
                !listEquals(named.map((exercise) => exercise.superset).toList(), template.exerciseSupersets);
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
                          isExpanded: true,
                          itemHeight: null,
                          selectedItemBuilder: selectedTemplate(_templates, none: 'None / New'),
                          initialValue: selectedTemplateId,
                          items: templateItems(_templates, none: 'None / New'),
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
                      Builder(
                        builder: (button) => IconButton(
                          tooltip: 'Template options',
                          icon: const Icon(Icons.more_vert),
                          onPressed: () async {
                            final template = loadedTemplate;
                            final chosen = await openMenu<void Function()>(button, [
                              PopupMenuItem(value: addShared, child: const Text('Add a shared template')),
                              if (template != null)
                                PopupMenuItem(
                                  value: () => shareTemplate(button, template, _library),
                                  child: const Text('Share'),
                                ),
                              if (template != null && !template.isBuiltIn)
                                PopupMenuItem(
                                  value: deleteTemplate,
                                  child: Text('Delete', style: TextStyle(color: button.palette.red)),
                                ),
                            ]);
                            chosen?.call();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (exercises.isNotEmpty)
                    Wrap(
                      alignment: WrapAlignment.end,
                      children: [
                        TextButton.icon(
                          icon: const Icon(Icons.bar_chart),
                          label: const Text('Sets per muscle'),
                          onPressed: () => showTemplateMuscles(
                            ctx,
                            WorkoutTemplate(
                              id: '',
                              name: nameCtrl.text,
                              exerciseNames: [for (final exercise in exercises) exercise.nameController.text],
                              exerciseTargets: [for (final exercise in exercises) exercise.target],
                            ),
                            _library,
                          ),
                        ),
                        _changeOrderButton(ctx, exercises, (sorted) => setDialogState(() => exercises = sorted)),
                      ],
                    ),
                  Column(
                    children: [
                      for (var i = 0; i < exercises.length; i++)
                        (() {
                          final idx = i;
                          return exercises[idx].buildEditor(
                            setDialogState,
                            onRemove: () => setDialogState(() => ExerciseEditorState.remove(exercises, idx)),
                            hasNext: idx < exercises.length - 1,
                            previous: findExercise(exercises[idx].id, exercises[idx].nameController.text, previousExercises),
                            pinnedNotes: _pinnedNotes,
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
                    if (!await checkTypedSets(ctx, exercises, _unit, _library, setDialogState)) return;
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
                      final supersets = templateExercises.map((exercise) => exercise.superset).toList();
                      final template = update
                          // the same id, so what was done last time still belongs to it
                          ? WorkoutTemplate(
                              id: current.id,
                              name: workoutName,
                              exerciseNames: names,
                              exerciseIds: ids,
                              exerciseTargets: targets,
                              exerciseSupersets: supersets,
                              createdAt: current.createdAt,
                            )
                          : WorkoutTemplate.create(workoutName, names, ids, targets, supersets);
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
    final exercises = inst.exercises.map(ExerciseEditorState.fromExercise).toList();
    List<Exercise> previousExercises = _previousExercises[inst.id] ?? [];

    await showGlassDialog(
      context: context,
      barrierDismissible: false, // a stray tap outside must not discard typed sets
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setDialogState) {
          Future<void> loadPrevious(String? id) async {
            if (inst.isFinished) return;
            final names = [for (final exercise in exercises) exercise.nameController.text];
            final loadedPrevious = await StorageService.getLastTime(id, names, before: inst.date);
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
                  isExpanded: true,
                  itemHeight: null,
                  selectedItemBuilder: selectedTemplate(_templates, none: 'None / New'),
                  // the template may have been deleted since
                  initialValue: _templates.any((template) => template.id == selectedTemplateId) ? selectedTemplateId : null,
                  items: templateItems(_templates, none: 'None / New'),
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
                Align(
                  alignment: Alignment.centerRight,
                  child: _changeOrderButton(ctx, exercises, (sorted) => setDialogState(() => exercises.setAll(0, sorted))),
                ),
                Column(
                  children: [
                    for (var i = 0; i < exercises.length; i++)
                      (() {
                        final idx = i;
                        return exercises[idx].buildEditor(
                          setDialogState,
                          onRemove: () => setDialogState(() => ExerciseEditorState.remove(exercises, idx)),
                            hasNext: idx < exercises.length - 1,
                          previous: findExercise(exercises[idx].id, exercises[idx].nameController.text, previousExercises),
                            pinnedNotes: _pinnedNotes,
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
                  if (!await checkTypedSets(ctx, exercises, _unit, _library, setDialogState, workoutId: inst.id)) return;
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
                    trainedSeconds: inst.trainedSeconds,
                    lastSetAt: inst.lastSetAt,
                    note: inst.note,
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

  Future<void> _train(WorkoutInstance inst) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar(); // undoing would undo the new sets too
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TrainingPage(inst)));
    if (mounted) await _afterChange();
  }

  /// Starts the same workout again today.
  Future<void> _repeatWorkout(WorkoutInstance inst) async {
    setState(() => _selectedDate = DateTime.now());
    await _saveWorkout(WorkoutInstance.create(
      templateId: inst.templateId,
      name: inst.name,
      date: _selectedDate,
      exercises: [
        for (final exercise in inst.exercises)
          Exercise(id: exercise.id, name: exercise.name, sets: [], target: exercise.target, superset: exercise.superset),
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
      [for (final exercise in inst.exercises) exercise.superset],
    );
    await StorageService.saveWorkoutTemplate(template);
    // a workout from another template stays part of that one's history
    if (inst.templateId == null) {
      await _saveWorkout(inst.copyWith(templateId: template.id, name: inst.name ?? name));
    } else {
      await _loadAll();
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Saved template $name')));
    }
  }

  Future<void> _editWorkoutNote(WorkoutInstance inst) async {
    final note = await editWorkoutNote(context, note: inst.note);
    if (note != null) await _saveWorkout(inst.copyWith(note: note));
  }

  Future<void> _editNotes(WorkoutInstance inst, Exercise exercise) async {
    final note = await editExerciseNotes(context, exercise.name, note: exercise.note);
    if (note == null) return;
    await _saveWorkout(inst.copyWith(
      exercises: [for (final other in inst.exercises) identical(other, exercise) ? exercise.copyWith(note: note) : other],
    ));
  }

  Widget _buildInstanceTile(WorkoutInstance inst) {
    final previousExercises = [
      for (final ex in inst.exercises) findExercise(ex.id, ex.name, _previousExercises[inst.id] ?? []),
    ];
    final previousByIndex = [for (final exercise in previousExercises) exercise?.sets ?? const <SetEntry>[]];
    // sets logged so far compared to last time; extra sets don't count beyond an exercise's share
    final previousTotal = previousByIndex.fold(0, (sum, sets) => sum + sets.length);
    var loggedTotal = 0;
    for (var i = 0; i < inst.exercises.length; i++) {
      loggedTotal += min(inst.exercises[i].sets.length, previousByIndex[i].length);
    }

    final comparison = _comparisons[inst.id];
    final lastByIndex = [
      for (final ex in inst.exercises) findExercise(ex.id, ex.name, comparison?.exercises ?? []),
    ];
    final previousWorkout = comparison?.workout;
    final rule = ScoreRule(_unit, _library, [...inst.exercises, ...?previousWorkout?.exercises, ...lastByIndex.nonNulls]);
    final score = rule.scoreOfWorkout(inst);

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
            if (inst.note case final note?) NoteText(note, onTap: () => _editWorkoutNote(inst)),
            if (score > 0) ...[
              const SizedBox(height: 6),
              ScoreBadge(score: score, previous: previousWorkout == null ? null : rule.scoreOfWorkout(previousWorkout), inProgress: !inst.isFinished),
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
            if (!inst.isFinished) ...[
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow, size: 20),
                label: Text(inst.exercises.any((exercise) => exercise.sets.isNotEmpty) ? 'Continue' : 'Start'),
                onPressed: () => _train(inst),
              ),
            ],
          ],
        ),
        children: [
          for (var i = 0; i < inst.exercises.length; i++)
            (() {
              final idx = i;
              final ex = inst.exercises[idx];
              final previousSets = previousByIndex[idx];
              final last = lastByIndex[idx], kind = _library.kindOf(ex.name);
              final exerciseScore = rule.scoreOf(ex);
              final tile = ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                title: Row(
                  children: [
                    Flexible(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        excludeFromSemantics: true, // the same as the button next to it
                        onTap: () => _openExercise(ex),
                        child: Text(ex.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    IconButton(
                      tooltip: 'About ${ex.name}',
                      icon: const Icon(Icons.info_outline, size: 20),
                      onPressed: () => _openExercise(ex),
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
                    if (ex.target != null) TargetText(ex.target!),
                    ExerciseNotes(
                      pinned: _pinnedNotes[StorageService.exerciseKey(ex.name)],
                      today: ex.note,
                      onTap: () => _editNotes(inst, ex),
                    ),
                    if (exerciseScore > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: ScoreBadge(
                          score: exerciseScore,
                          previous: last == null ? null : rule.scoreOf(last),
                          isCardio: rule.isCardio(ex),
                          inProgress: !inst.isFinished && ex.sets.length < (last?.sets.length ?? 0),
                        ),
                      ),
                    if (previousSets.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      GradientBar(value: ex.sets.length / previousSets.length, height: 5, semanticLabel: '${ex.name} sets'),
                      const SizedBox(height: 6),
                      PreviousSets(previousSets, _unit, note: previousExercises[idx]?.note, kind: kind),
                      const SizedBox(height: 6),
                    ],
                    for (final s in ex.sets)
                      Text(
                        '- ${describeSet(s, _unit, kind)}',
                        style: TextStyle(color: context.palette.ink, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
              );
              return ex.superset && idx < inst.exercises.length - 1 ? Column(children: [tile, const SupersetLink()]) : tile;
            })(),
          OverflowBar(
            children: [
              PopupMenuButton<void Function()>(
                tooltip: 'More',
                onSelected: (action) => action(),
                itemBuilder: (context) => [
                  if (inst.isFinished && !DateUtils.isSameDay(inst.date, DateTime.now()))
                    PopupMenuItem(value: () => _repeatWorkout(inst), child: const Text('Repeat today')),
                  if (inst.isFinished && inst.exercises.any((exercise) => exercise.sets.isNotEmpty))
                    PopupMenuItem(
                      value: () => showShareWorkout(context, workout: inst, title: _titleOf(inst), library: _library, unit: _unit),
                      child: const Text('Share'),
                    ),
                  if (inst.exercises.isNotEmpty)
                    PopupMenuItem(value: () => _saveAsTemplate(inst), child: const Text('Save as template')),
                  PopupMenuItem(
                    value: () => _editWorkoutNote(inst),
                    child: Text(inst.note == null ? 'Add note' : 'Edit note'),
                  ),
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
              if (!inst.isOver)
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
    final editor = ExerciseEditorState.fromExercise(ex);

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
                  previous: findExercise(editor.id, editor.nameController.text, _previousExercises[inst.id] ?? []),
                  pinnedNotes: _pinnedNotes,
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
                  if (!await checkTypedSets(ctx, [editor], _unit, _library, setDialogState, workoutId: inst.id)) return;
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
                    const Eyebrow('Selected date', onBackdrop: true),
                    GradientText(dateLabel, fontSize: 30, gradient: AppGradients.brandText(context)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: ShapeDecoration(color: context.palette.nav, shape: const StadiumBorder()),
                  child: Text('Units: ${_unit.label}', style: TextStyle(color: context.palette.ink)),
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
