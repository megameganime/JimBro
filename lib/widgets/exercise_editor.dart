import 'package:flutter/material.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/training.dart';
import 'package:jim_bro/logic/typing_mistakes.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/rep_target.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/pages/exercise_library_page.dart';
import 'package:jim_bro/pages/exercise_page.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/notes.dart';
import 'package:jim_bro/widgets/set_kind.dart';
import 'package:jim_bro/widgets/suggest_field.dart';
import 'package:jim_bro/widgets/target_dialog.dart';
import 'package:jim_bro/widgets/typing_question.dart';

/// An exercise in [exercises], which are ordered newest first. Falls back to the name because
/// workouts saved by older versions may have different exercise ids than their template.
Exercise? findExercise(String exerciseId, String exerciseName, List<Exercise> exercises) {
  for (final exercise in exercises) {
    if (exercise.id == exerciseId) return exercise;
  }
  final name = exerciseName.trim().toLowerCase();
  if (name.isEmpty) return null;
  for (final exercise in exercises) {
    if (exercise.name.trim().toLowerCase() == name) return exercise;
  }
  return null;
}

/// The sets of what [findExercise] finds.
List<SetEntry> findSets(String exerciseId, String exerciseName, List<Exercise> exercises) =>
    findExercise(exerciseId, exerciseName, exercises)?.sets ?? [];

/// How the field for the weight is called.
String weightLabel(ExerciseKind kind, WeightUnit unit) => switch (kind) {
      ExerciseKind.bodyWeight => '+ ${unit.label}',
      ExerciseKind.assisted => '− ${unit.label}',
      _ => unit.label,
    };

/// One line describing [set] of an exercise of this [kind], whose weight is already in [unit].
String describeSet(SetEntry set, WeightUnit unit, ExerciseKind kind) => [
      if (kind != ExerciseKind.time || set.reps > 0) '${set.reps} reps',
      if (kind == ExerciseKind.weight)
        unit.format(set.weightKg)
      else if (set.weightKg > 0)
        '${kind == ExerciseKind.assisted ? '− ' : '+ '}${unit.format(set.weightKg)}',
      if (set.durationSeconds case final seconds?) '${seconds}s',
      if (set.kind case final kind? when kind != SetKind.working) kind.label,
      if (set.repsLeft case final left?) '${formatRepsLeft(left)} left',
    ].join(' • ');

/// What the template says to aim for.
class TargetText extends StatelessWidget {
  final String target;

  const TargetText(this.target, {super.key});

  @override
  Widget build(BuildContext context) =>
      Text('Target: $target', style: TextStyle(color: context.palette.ink2, fontSize: 13));
}

/// Read-only box with the sets and the note logged last time for an exercise.
class PreviousSets extends StatelessWidget {
  final List<SetEntry> sets;
  final String? note;
  final WeightUnit unit;
  final ExerciseKind kind;

  const PreviousSets(this.sets, this.unit, {super.key, this.note, required this.kind});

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
                  describeSet(set, unit, kind),
                  style: TextStyle(color: p.ink2),
                ),
              if (note case final note?) NoteText(note),
            ],
          ),
        ),
      ],
    );
  }
}

/// Whether the sets in [exercises] can be saved. Marks numbers that can't be right, and asks about
/// those that are far from anything done before. [workoutId] is the workout they already belong to.
Future<bool> checkTypedSets(
  BuildContext context,
  List<ExerciseEditorState> exercises,
  WeightUnit unit,
  ExerciseLibrary library,
  void Function(void Function()) setState, {
  String? workoutId,
}) async {
  final sets = [for (final exercise in exercises) ...exercise.setEditors];
  setState(() {
    for (final set in sets) {
      set.showsErrors = true;
    }
  });
  if (!sets.every((set) => !set.isChanged || canBeRight(set.toSet(unit), unit))) return false;
  final questions = <String>[];
  for (final exercise in exercises) {
    if (!exercise.setEditors.any((set) => set.isChanged)) continue;
    final name = exercise.displayName;
    final earlier = [
      for (final session in await StorageService.getExerciseHistory(name))
        if (session.workoutId != workoutId) ...session.sets,
      for (final set in exercise.setEditors)
        if (!set.isChanged) set.toSet(unit),
    ];
    final question = [
      for (final set in exercise.setEditors)
        if (set.isChanged) ?askAboutSet(set.toSet(unit), earlier, unit: unit, kind: library.kindOf(name)),
    ].firstOrNull;
    if (question != null) questions.add(exercises.length == 1 ? question : '$name: $question');
  }
  return context.mounted && await confirmTyped(context, questions);
}

/// What is typed in for one exercise of a workout or template.
class ExerciseEditorState {
  String id;
  final DateTime createdAt;
  String? target;
  String? note;
  bool superset;
  final TextEditingController nameController;
  final List<SetEditorState> setEditors = [];

  ExerciseEditorState({String? id, DateTime? createdAt, String? name, this.target, this.note, this.superset = false, List<SetEntry>? existingSets})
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

  ExerciseEditorState.fromExercise(Exercise exercise)
      : this(
          id: exercise.id,
          createdAt: exercise.createdAt,
          name: exercise.name,
          target: exercise.target,
          note: exercise.note,
          superset: exercise.superset,
          existingSets: exercise.sets,
        );

  static List<ExerciseEditorState> fromTemplate(WorkoutTemplate template) => [
        for (var i = 0; i < template.exerciseNames.length; i++)
          ExerciseEditorState(
            id: i < template.exerciseIds.length ? template.exerciseIds[i] : null,
            name: template.exerciseNames[i],
            target: i < template.exerciseTargets.length ? template.exerciseTargets[i] : null,
            superset: template.exerciseSupersets[i],
          ),
      ];

  /// Removes the one at [index] from [exercises].
  static void remove(List<ExerciseEditorState> exercises, int index) {
    final removed = exercises.removeAt(index);
    // the one before it has nothing to take turns with anymore
    if (index > 0 && !removed.superset) exercises[index - 1].superset = false;
  }

  /// Puts [exercises] into another [order]. Supersets that were pulled apart are none anymore.
  static List<ExerciseEditorState> sort(List<ExerciseEditorState> exercises, List<int> order) {
    for (final (place, index) in order.indexed) {
      final isTogether = place + 1 < order.length && order[place + 1] == index + 1;
      if (!isTogether) exercises[index].superset = false;
    }
    return [for (final index in order) exercises[index]];
  }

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
      note: note,
      superset: superset,
      sets: [for (final set in setEditors) set.toSet(unit)],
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
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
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
                  button(Icons.info_outline, 'How to', () => openExercise(context, info.name)),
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
    Exercise? previous,
    required Map<String, String> pinnedNotes,
    bool showAddSet = true,
    // whether it can be done in turns with the one below it
    bool hasNext = false,
    required WeightUnit unit,
  }) {
    final previousSets = previous?.sets ?? const <SetEntry>[];
    final kind = library.kindOf(nameController.text);
    final card = Card(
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
            Builder(builder: (context) {
              final name = nameController.text.trim();
              Future<void> editNotes() async {
                final changed = await editExerciseNotes(context, name, note: note);
                if (changed == null) return;
                await reloadLibrary(); // the pinned notes too
                setState(() => note = textOrNull(changed));
              }

              final style = TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    children: [
                      TextButton.icon(
                        style: style,
                        icon: const Icon(Icons.track_changes, size: 18),
                        label: target == null ? const Text('Set target') : TargetText(target!),
                        onPressed: () async {
                          final changed = await showTargetDialog(context, target: target);
                          if (changed != null) setState(() => target = changed.isEmpty ? null : changed);
                        },
                      ),
                      if (name.isNotEmpty)
                        TextButton.icon(
                          style: style,
                          icon: const Icon(Icons.edit_note, size: 18),
                          label: const Text('Notes'),
                          onPressed: editNotes,
                        ),
                      if (hasNext)
                        TextButton.icon(
                          style: style,
                          icon: Icon(superset ? Icons.link_off : Icons.link, size: 18),
                          label: Text(superset ? 'No superset' : 'Superset'),
                          onPressed: () => setState(() => superset = !superset),
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: ExerciseNotes(pinned: pinnedNotes[StorageService.exerciseKey(name)], today: note, onTap: editNotes),
                  ),
                ],
              );
            }),
            if (previousSets.isNotEmpty) ...[
              const SizedBox(height: 6),
              PreviousSets(previousSets, unit, note: previous?.note, kind: kind),
              const SizedBox(height: 4),
            ],
            Column(
              children: [
                for (var i = 0; i < setEditors.length; i++)
                  (() {
                    final idx = i;
                    return setEditors[idx].buildEditor(setState, number: idx + 1, exerciseKind: kind, onRemove: () => setState(() => setEditors.removeAt(idx)), unit: unit, suggestions: [
                      // the other sets of this workout, then the ones from last time
                      for (final (j, set) in setEditors.indexed)
                        if (j != idx) (reps: set.repsController.text, weight: set.weightController.text, seconds: set.durationController.text),
                      for (final set in previousSets)
                        (reps: '${set.reps}', weight: Formats.decimal(set.weightKg), seconds: '${set.durationSeconds ?? ''}'),
                    ]);
                  })(),
                if (showAddSet)
                  TextButton.icon(
                    onPressed: () => setState(() => setEditors.add(
                        SetEditorState(nextKind([for (final set in setEditors) set.kind], RepTarget.tryParse(target))))),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Set'),
                  ),
              ],
            )
          ],
        ),
      ),
    );
    return hasNext && superset ? Column(children: [card, const SupersetLink()]) : card;
  }
}

class SetEditorState {
  final TextEditingController repsController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController durationController = TextEditingController();
  SetKind? kind;
  int? repsLeft;

  /// Whether to say which numbers can't be right.
  bool showsErrors = false;
  (String, String, String)? _saved;

  SetEditorState(this.kind);

  (String, String, String) get _typed => (repsController.text, weightController.text, durationController.text);

  /// Whether it has other numbers than the ones that were saved.
  bool get isChanged => _typed != _saved;

  /// The typed values, with the weight in [unit].
  SetEntry toSet(WeightUnit unit) => SetEntry(
        weightKg: unit.tryParse(weightController.text) ?? 0,
        reps: int.tryParse(repsController.text) ?? 0,
        durationSeconds: int.tryParse(durationController.text),
        kind: kind,
        repsLeft: repsLeft,
      );

  SetEditorState.fromSetEntry(SetEntry s) : kind = s.kind, repsLeft = s.repsLeft {
    repsController.text = s.reps.toString();
    // SetEntry.weightKg is holding display units if service converted on load
    weightController.text = Formats.decimal(s.weightKg);
    if (s.durationSeconds != null) durationController.text = s.durationSeconds.toString();
    _saved = _typed;
  }

  Widget buildEditor(
    void Function(void Function()) setState, {
    required int number,
    required ExerciseKind exerciseKind,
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
          Widget field(TextEditingController controller, String label, Iterable<String> options, {required int flex, String? error, bool decimal = false}) => Expanded(
                flex: flex,
                child: SuggestField(
                  controller: controller,
                  options: options,
                  decoration: InputDecoration(labelText: label, contentPadding: padding, errorText: error, errorMaxLines: 3),
                  keyboardType: TextInputType.numberWithOptions(decimal: decimal),
                ),
              );
          final typed = showsErrors && isChanged ? toSet(unit) : null;
          final remove = IconButton(icon: const Icon(Icons.delete), onPressed: onRemove);
          final type = SetKindButton(
            number: number,
            kind: kind,
            repsLeft: repsLeft,
            name: 'set $number',
            onChanged: (changed, left) => setState(() {
              kind = changed;
              repsLeft = left;
            }),
          );
          final fields = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (exerciseKind != ExerciseKind.time) ...[
                field(repsController, 'Reps', suggestions.map((set) => set.reps),
                    flex: 5, error: typed == null ? null : findRepsError(typed.reps)),
                const SizedBox(width: 6),
                field(weightController, weightLabel(exerciseKind, unit), suggestions.map((set) => set.weight),
                    flex: 6, error: typed == null ? null : findSetWeightError(typed.weightKg, unit), decimal: true),
                const SizedBox(width: 6),
              ],
              field(durationController, 'Sec', suggestions.map((set) => set.seconds),
                  flex: 5, error: typed == null ? null : findSecondsError(typed.durationSeconds)),
            ],
          );
          // the numbers need all of a narrow screen
          return MediaQuery.sizeOf(context).width < MediaQuery.textScalerOf(context).scale(400)
              ? Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [type, remove]), fields])
              : Row(children: [type, Expanded(child: fields), remove]);
        },
      ),
    );
  }
}
