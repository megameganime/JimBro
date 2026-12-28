import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/burn_rate.dart';
import 'package:jim_bro/logic/exercise_history.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/suggestion.dart';
import 'package:jim_bro/logic/training.dart';
import 'package:jim_bro/logic/typing_mistakes.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/rep_target.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/pages/exercise_library_page.dart';
import 'package:jim_bro/pages/exercise_page.dart';
import 'package:jim_bro/services/notifications.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/exercise_editor.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/notes.dart';
import 'package:jim_bro/widgets/plates_dialog.dart';
import 'package:jim_bro/widgets/rest_bar.dart';
import 'package:jim_bro/widgets/set_kind.dart';
import 'package:jim_bro/widgets/typing_question.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Logs the sets of a workout one after the other while training. Everything is saved right away.
class TrainingPage extends StatefulWidget {
  /// With weights in the user's unit, as it comes from the storage.
  final WorkoutInstance workout;

  const TrainingPage(this.workout, {super.key});

  @override
  State<TrainingPage> createState() => _TrainingPageState();
}

class _TrainingPageState extends State<TrainingPage> {
  List<ExerciseTraining>? _exercises;
  final _openKey = GlobalKey();
  WeightUnit _unit = WeightUnit.kg;

  /// Every time each exercise was done before this workout, newest first, by its name.
  final _history = <String, List<ExerciseSession>>{};

  Map<String, String> _pinnedNotes = {};
  ExerciseLibrary _library = ExerciseLibrary();

  /// How much weight to add at a time, by the name of the exercise.
  final _steps = <String, double?>{};

  /// The set whose numbers can be changed.
  SetPosition? _open;
  bool _missesReps = false;
  int _fills = 0;

  /// The rest after the last set of [ExerciseTraining], until it's over.
  ({ExerciseTraining after, DateTime start, Duration length})? _rest;
  late WorkoutInstance _workout = widget.workout;
  Future<bool> _saved = Future.value(true);

  /// Whether the last change couldn't be saved.
  bool _isUnsaved = false;

  @override
  void initState() {
    super.initState();
    _load();
    _keepScreenOn(true);
  }

  @override
  void dispose() {
    _keepScreenOn(false);
    super.dispose();
  }

  static Future<void> _keepScreenOn(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (error) {
      debugPrint('Screen not kept on: $error'); // some Linux desktops can't
    }
  }

  Future<void> _load() async {
    final workout = widget.workout;
    final unit = await StorageService.getUnit();
    final names = [for (final exercise in workout.exercises) exercise.name];
    final lastTime = await StorageService.getLastTime(workout.templateId, names, before: workout.date);
    await _loadHistory(names);
    final pinnedNotes = await StorageService.getPinnedNotes();
    final library = await StorageService.getExerciseLibrary();
    if (!mounted) return;
    final exercises = [
      for (final exercise in workout.exercises)
        ExerciseTraining(
          exercise,
          lastTime: findExercise(exercise.id, exercise.name, lastTime),
          kind: library.kindOf(exercise.name),
        ),
    ];
    setState(() {
      _unit = unit;
      _pinnedNotes = pinnedNotes;
      _library = library;
      _exercises = exercises;
      _open = findNextSet(exercises);
    });
    // go on where the user left off
    WidgetsBinding.instance.addPostFrameCallback((_) => _showOpen());
  }

  Future<void> _loadHistory(Iterable<String> names) async {
    for (final name in names) {
      _history[name] = [
        for (final session in await StorageService.getExerciseHistory(name))
          if (session.workoutId != _workout.id && !session.day.isAfter(_workout.date)) session,
      ];
      _steps[name] = await StorageService.getWeightStep(name);
    }
  }

  void _showOpen() {
    final context = _openKey.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: 0.4, // not behind the timer
    );
  }

  /// Saves the whole workout. Returns whether that worked, and the page says so if it didn't.
  Future<bool> _save({bool finished = false}) {
    final workout = _workout.copyWith(
      exercises: [for (final exercise in _exercises!) exercise.toExercise()],
      finished: finished,
    );
    // one after the other, so an older state never replaces a newer one
    final previous = _saved;
    return _saved = () async {
      await previous; // if that didn't work, this saves everything again
      var isSaved = true;
      try {
        await StorageService.saveWorkoutInstance(workout);
      } catch (error) {
        debugPrint('Workout not saved: $error');
        isSaved = false;
      }
      if (mounted && _isUnsaved == isSaved) setState(() => _isUnsaved = !isSaved);
      return isSaved;
    }();
  }

  /// Tries again to save before the user leaves, and asks if that still doesn't work.
  Future<void> _leave() async {
    final canLeave = await _save() ||
        mounted &&
            (await showGlassDialog<bool>(
                  context: context,
                  builder: (ctx) => GlassDialog(
                    title: const Text('Leave without saving?'),
                    content: const Text('Your last changes would be lost.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Stay')),
                      ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Leave')),
                    ],
                  ),
                ) ??
                false);
    if (canLeave && mounted) Navigator.of(context).pop();
  }

  /// The unusual sets that are right.
  final _confirmed = <SetEntry>{};

  /// What to ask about a set that is far better than everything before.
  String? _question(ExerciseTraining training, int set) {
    final entry = training.sets[set];
    if (_confirmed.contains(entry)) return null;
    final earlier = [
      for (final session in _history[training.exercise.name] ?? const <ExerciseSession>[]) ...session.sets,
      for (final (i, other) in training.logged.indexed)
        if (i != set) other,
    ];
    return askAboutSet(entry, earlier, unit: _unit, kind: training.kind);
  }

  Future<void> _log(int exercise, int set) async {
    final exercises = _exercises!, training = exercises[exercise];
    if (!training.isComplete(set)) {
      return setState(() {
        _open = (exercise: exercise, set: set);
        _missesReps = true;
      });
    }
    // the fields say what is wrong
    if (!canBeRight(training.sets[set], _unit)) return setState(() => _open = (exercise: exercise, set: set));
    if (_question(training, set) case final question?) {
      if (!await confirmTyped(context, [question])) return;
      if (!mounted) return;
      _confirmed.add(training.sets[set]);
    }
    setState(() {
      training.log(set);
      _missesReps = false;
      _open = findNextSet(exercises, after: exercise);
      final now = RestBar.clock();
      _workout = _workout.copyWith(
        trainedSeconds:
            addSetTime(trainedSeconds: _workout.trainedSeconds, lastSetAt: _workout.lastSetAt, now: now),
        lastSetAt: now,
      );
    });
    _save();
    if (_open case final open? when isSameRound(exercises, exercise, open.exercise)) {
      setState(() => _rest = null);
    } else {
      _startRest(training);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _showOpen());
  }

  Future<void> _startRest(ExerciseTraining after) async {
    final start = RestBar.clock();
    if (_open == null) return setState(() => _rest = null);
    // only asks once, and without it the timer just can't be heard in the background
    unawaited(_allowNotifications());
    final length = await StorageService.getRest(after.exercise.name);
    if (mounted) setState(() => _rest = (after: after, start: start, length: length));
  }

  static bool _asked = false;

  static Future<void> _allowNotifications() async {
    final notifications = Reminders.instance.notifications;
    if (_asked || notifications.scheduling == Scheduling.none) return;
    _asked = true;
    await notifications.requestPermission();
  }

  void _takeBack(int exercise, int set) {
    setState(() {
      _exercises![exercise].takeBack(set);
      _open = (exercise: exercise, set: _exercises![exercise].logged.length);
      _rest = null;
    });
    _save();
  }

  void _change(int exercise, int set, SetEntry entry) {
    final training = _exercises![exercise];
    // what is saved already stays until the number can be right
    if (training.isLogged(set) && !canBeRight(entry, _unit)) return;
    setState(() {
      training.change(set, entry);
      if (training.isComplete(set)) _missesReps = false;
    });
    if (training.isLogged(set)) _save();
  }

  void _remove(int exercise, int set) {
    final training = _exercises![exercise], wasLogged = training.isLogged(set);
    setState(() {
      training.remove(set);
      _open = findNextSet(_exercises!, after: exercise);
    });
    if (wasLogged) _save();
  }

  void _addSet(int exercise) => setState(() {
        final training = _exercises![exercise]..addSet();
        _open = (exercise: exercise, set: training.sets.length - 1);
      });

  Future<void> _addExercise() async {
    final picked = await pickExercise(context);
    if (picked == null) return;
    final lastTime = await StorageService.getEarlierExercises(names: [picked.name], before: widget.workout.date);
    await _loadHistory([picked.name]);
    if (!mounted) return;
    setState(() {
      _exercises!.add(ExerciseTraining(
        Exercise(id: picked.id, name: picked.name, sets: []),
        lastTime: findExercise(picked.id, picked.name, lastTime),
        kind: picked.kind,
      ));
      _open = findNextSet(_exercises!, after: _exercises!.length - 1);
    });
    await _save();
    _showOpen();
  }

  /// The user can change the weight step there.
  Future<void> _openExercise(String name) async {
    await openExercise(context, name);
    await _loadHistory([name]);
    await _loadPinnedNotes();
  }

  Future<void> _loadPinnedNotes() async {
    final notes = await StorageService.getPinnedNotes();
    if (mounted) setState(() => _pinnedNotes = notes);
  }

  Future<void> _editNotes(ExerciseTraining training) async {
    final note = await editExerciseNotes(context, training.exercise.name, note: training.note);
    if (note == null) return;
    training.note = textOrNull(note);
    await _save();
    await _loadPinnedNotes();
  }

  Future<void> _editWorkoutNote() async {
    final note = await editWorkoutNote(context, note: _workout.note);
    if (note == null || !mounted) return;
    setState(() => _workout = _workout.copyWith(note: note));
    await _save();
  }

  /// Whether it's a workout of a starting or deload week.
  bool get _isEasy => easyTemplateIds.contains(_workout.templateId);

  /// Whether [exercise] may be done with a barbell. The app doesn't know it for every exercise.
  bool _hasPlates(String exercise) =>
      const {null, Equipment.barbell}.contains(_library.find(exercise)?.equipment) &&
      _library.kindOf(exercise) == ExerciseKind.weight;

  Future<void> _showPlates(int exercise, int set) async {
    final training = _exercises![exercise], entry = training.sets[set];
    final choice = await showPlates(
      context,
      weight: entry.weightKg,
      unit: _unit,
      offerWarmUps: training.needsWarmUp && !entry.isWarmUp,
    );
    if (choice == null || !mounted) return;
    if (choice.weight case final weight?) _change(exercise, set, entry.copyWith(weightKg: weight));
    setState(() {
      if (choice.warmUps case final warmUps?) {
        training.addWarmUps(warmUps);
        _open = (exercise: exercise, set: 0);
      }
      _fills++;
    });
  }

  void _fill(int exercise, SetEntry suggestion) => setState(() {
        _exercises![exercise].fill(suggestion);
        _fills++;
      });

  Future<void> _finish() async {
    if (!await _save(finished: true)) return;
    unawaited(Reminders.instance.update()); // workouts burn calories
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final exercises = _exercises, rest = _buildRest();
    return PopScope(
      canPop: !_isUnsaved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: GlassScaffold(
        appBar: glassAppBar(
          context,
          title: Text(widget.workout.name ?? 'Workout'),
          actions: [
            IconButton(
              tooltip: 'Workout note',
              icon: const Icon(Icons.edit_note),
              onPressed: exercises == null ? null : _editWorkoutNote,
            ),
          ],
        ),
        bottomNavigationBar: _isUnsaved
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [_UnsavedBar(isLast: rest == null, onRetry: _save), ?rest],
              )
            : rest,
        body: Builder(
          builder: (context) => SingleChildScrollView(
            padding: glassPagePadding(context, maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (exercises != null) ...[
                  if (_isEasy)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        'Easier week: stop when 1–3 more reps are possible.',
                        style: TextStyle(color: context.palette.ink2),
                      ),
                    ),
                  if (_workout.note case final note?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: NoteText(note, onTap: _editWorkoutNote),
                    ),
                  for (final (index, exercise) in exercises.indexed)
                    Column(
                      key: ObjectKey(exercise),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildExercise(index, exercise),
                        if (exercise.exercise.superset && index < exercises.length - 1)
                          const SupersetLink()
                        else
                          const SizedBox(height: 14),
                      ],
                    ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text('Add Exercise'),
                    onPressed: _addExercise,
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.flag, size: 20),
                    label: const Text('Finish workout'),
                    onPressed: _finish,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _buildRest() {
    final rest = _rest, open = _open;
    if (rest == null || open == null) return null;
    return RestBar(
      next: _exercises![open.exercise].exercise.name,
      end: rest.start.add(rest.length),
      rest: rest.length,
      onChanged: (length) {
        setState(() => _rest = (after: rest.after, start: rest.start, length: length));
        StorageService.saveRest(rest.after.exercise.name, length);
      },
      onDone: () => setState(() => _rest = null),
    );
  }

  Widget _buildExercise(int index, ExerciseTraining training) {
    final exercise = training.exercise, sets = training.sets;
    final suggestion = _isEasy
        ? null
        : suggestSet(
            RepTarget.tryParse(exercise.target),
            setsToImprove(_history[exercise.name] ?? const []),
            unit: _unit,
            step: _steps[exercise.name],
            kind: training.kind,
          );
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  excludeFromSemantics: true, // the same as the button next to it
                  onTap: () => _openExercise(exercise.name),
                  child: Text(
                    exercise.name,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.palette.ink),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'About ${exercise.name}',
                icon: const Icon(Icons.info_outline, size: 20),
                onPressed: () => _openExercise(exercise.name),
              ),
              IconButton(
                tooltip: 'Notes on ${exercise.name}',
                icon: const Icon(Icons.edit_note, size: 20),
                onPressed: () => _editNotes(training),
              ),
            ],
          ),
          if (exercise.target case final target?) TargetText(target),
          ExerciseNotes(
            pinned: _pinnedNotes[StorageService.exerciseKey(exercise.name)],
            lastTime: training.lastNote,
            today: training.note,
            onTap: () => _editNotes(training),
          ),
          if (suggestion != null && training.canFill(suggestion))
            TextButton.icon(
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
              icon: const Icon(Icons.trending_up, size: 20),
              label: Text('Try ${describeSet(suggestion, _unit, training.kind)}'),
              onPressed: () => _fill(index, suggestion),
            ),
          const SizedBox(height: 8),
          if (sets.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GradientBar(
                value: training.logged.length / sets.length,
                height: 5,
                semanticLabel: '${exercise.name} sets',
              ),
            ),
          for (final (i, set) in sets.indexed) _buildSet(index, training, i, set),
          TextButton.icon(
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Add Set'),
            onPressed: () => _addSet(index),
          ),
        ],
      ),
    );
  }

  Widget _buildSet(int index, ExerciseTraining training, int i, SetEntry set) {
    final p = context.palette;
    final isLogged = training.isLogged(i), isOpen = _open == (exercise: index, set: i);
    final name = 'set ${i + 1} of ${training.exercise.name}';
    final record = isLogged && !set.isWarmUp
        ? findNewRecord(set, history: [for (final session in _history[training.exercise.name] ?? const <ExerciseSession>[]) ...session.sets], before: training.logged.sublist(0, i), kind: training.kind)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isOpen) SizedBox(key: _openKey),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _open = isOpen ? null : (exercise: index, set: i)),
          child: Row(
            children: [
              SetKindButton(
                number: i + 1,
                kind: set.kind,
                repsLeft: set.repsLeft,
                name: name,
                onChanged: (kind, left) => _change(index, i, set.copyWith(kind: kind, repsLeft: () => left)),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      training.isComplete(i)
                          ? describeSet(set, _unit, training.kind)
                          : set.isWarmUp
                              ? 'New warm-up set'
                              : 'New set',
                      style: TextStyle(
                        color: isLogged ? p.ink : p.ink2,
                        fontWeight: isLogged ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    if (record != null)
                      Text(
                        'New record: ${record.label.toLowerCase()}',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: p.green),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isLogged ? 'Take back $name' : 'Log $name',
                iconSize: 32,
                isSelected: isLogged,
                color: isOpen ? p.ink : p.muted,
                icon: const Icon(Icons.check_circle_outline),
                selectedIcon: Icon(Icons.check_circle, color: p.green),
                onPressed: () => isLogged ? _takeBack(index, i) : _log(index, i),
              ),
            ],
          ),
        ),
        if (isOpen) ...[
          _SetFields(
            // new fields for another set, but not when only its numbers change
            key: ValueKey((index, i, isLogged, training.sets.length, _fills)),
            set: set,
            unit: _unit,
            kind: training.kind,
            step: _steps[training.exercise.name],
            error: !_missesReps
                ? null
                : training.kind == ExerciseKind.time
                    ? 'Enter the time'
                    : 'Enter the reps',
            onChanged: (changed) => _change(index, i, changed),
            onRemove: () => _remove(index, i),
            onPlates: set.weightKg > 0 && _hasPlates(training.exercise.name) ? () => _showPlates(index, i) : null,
          ),
          // it's saved while typing, so this can't wait for a button
          if (isLogged)
            if (_question(training, i) case final question?)
              Padding(
                padding: const EdgeInsets.only(right: 8, bottom: 10),
                child: Text('$question Is that right?', style: TextStyle(color: p.red)),
              ),
        ],
      ],
    );
  }
}

/// Changes the numbers of a set with buttons or by typing.
class _SetFields extends StatefulWidget {
  final SetEntry set;
  final WeightUnit unit;
  final ExerciseKind kind;

  /// How much weight to add at a time, or null for the usual step.
  final double? step;
  final String? error;
  final ValueChanged<SetEntry> onChanged;
  final VoidCallback onRemove;

  /// Shows the plates for the weight. Null when there are none.
  final VoidCallback? onPlates;

  const _SetFields({
    super.key,
    required this.set,
    required this.unit,
    required this.kind,
    required this.step,
    required this.error,
    required this.onChanged,
    required this.onRemove,
    required this.onPlates,
  });

  @override
  State<_SetFields> createState() => _SetFieldsState();
}

class _SetFieldsState extends State<_SetFields> {
  late final _reps = TextEditingController(text: widget.set.reps == 0 ? '' : '${widget.set.reps}');
  late final _weight = TextEditingController(text: Formats.decimal(widget.set.weightKg));
  late final _seconds = TextEditingController(text: '${widget.set.durationSeconds ?? ''}');

  @override
  void dispose() {
    for (final controller in [_reps, _weight, _seconds]) {
      controller.dispose();
    }
    super.dispose();
  }

  int get _repsNow => int.tryParse(_reps.text) ?? 0;
  double get _weightNow => widget.unit.tryParse(_weight.text) ?? 0;

  void _changed() {
    widget.onChanged(widget.set.copyWith(
      reps: _repsNow,
      weightKg: _weightNow,
      durationSeconds: () => int.tryParse(_seconds.text),
    ));
    setState(() {}); // a number that can't be right isn't passed on
  }

  void _setReps(int reps) {
    _reps.text = '${reps < 0 ? 0 : reps}';
    _changed();
  }

  void _setSeconds(int seconds) {
    _seconds.text = '${max(0, seconds)}';
    _changed();
  }

  void _setWeight(double weight) {
    _weight.text = Formats.decimal(weight);
    _changed();
  }

  Widget _field(TextEditingController controller, String label, {String? error, bool decimal = false}) => TextField(
        controller: controller,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        decoration: InputDecoration(
          labelText: label,
          errorText: error,
          errorMaxLines: 3,
          contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        ),
        // so typing replaces the number
        onTap: () => controller.selection = TextSelection(baseOffset: 0, extentOffset: controller.text.length),
        onChanged: (_) => _changed(),
      );

  Widget _stepper(Widget field, {required String name, required VoidCallback less, required VoidCallback more}) => Row(
        children: [
          IconButton(
            tooltip: 'Less $name',
            icon: const Icon(Icons.remove),
            onPressed: less,
          ),
          Expanded(child: field),
          IconButton(
            tooltip: 'More $name',
            icon: const Icon(Icons.add),
            onPressed: more,
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final unit = widget.unit, isTimed = widget.kind == ExerciseKind.time;
    final seconds = int.tryParse(_seconds.text) ?? 0, secondsError = findSecondsError(seconds);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 6, 8, 10),
      child: Column(
        children: [
          if (!isTimed)
            FieldPair(
              minWidth: 380,
            _stepper(
              _field(_reps, 'Reps', error: findRepsError(_repsNow) ?? widget.error),
              name: 'reps',
              less: () => _setReps(_repsNow - 1),
              more: () => _setReps(_repsNow + 1),
            ),
            _stepper(
              _field(_weight, weightLabel(widget.kind, unit), error: findSetWeightError(_weightNow, unit), decimal: true),
              name: 'weight',
              less: () => _setWeight(unit.previousStep(_weightNow, widget.step)),
              more: () => _setWeight(unit.nextStep(_weightNow, widget.step)),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (!isTimed) SizedBox(width: context.buttonSize),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: isTimed
                      ? ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: MediaQuery.textScalerOf(context).scale(180)),
                          child: _stepper(
                            _field(_seconds, 'Sec', error: secondsError ?? widget.error),
                            name: 'time',
                            less: () => _setSeconds(seconds - 5),
                            more: () => _setSeconds(seconds + 5),
                          ),
                        )
                      : SizedBox(width: MediaQuery.textScalerOf(context).scale(80), child: _field(_seconds, 'Sec', error: secondsError)),
                ),
              ),
              if (widget.onPlates case final onPlates?)
                IconButton(tooltip: 'Plates', icon: const Icon(Icons.album_outlined), onPressed: onPlates),
              IconButton(tooltip: 'Remove set', icon: const Icon(Icons.delete_outline), onPressed: widget.onRemove),
            ],
          ),
        ],
      ),
    );
  }
}

/// Says that the last change isn't saved, until it is.
class _UnsavedBar extends StatelessWidget {
  /// Whether nothing is below it.
  final bool isLast;
  final VoidCallback onRetry;

  const _UnsavedBar({required this.isLast, required this.onRetry});

  @override
  Widget build(BuildContext context) => GlassBar(
        edge: AxisDirection.up,
        child: SafeArea(
          top: false,
          bottom: isLast,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      "Your last changes aren't saved. Is your device full?",
                      style: TextStyle(fontWeight: FontWeight.bold, color: context.palette.red),
                    ),
                  ),
                ),
                TextButton(onPressed: onRetry, child: const Text('Try again')),
              ],
            ),
          ),
        ),
      );
}
