import 'package:flutter/material.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/exercise_history.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/pages/exercise_library_page.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/exercise_editor.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/notes.dart';
import 'package:jim_bro/widgets/trend_chart.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the page of the exercise called [name], which doesn't have to be in the library.
Future<void> openExercise(BuildContext context, String name) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ExercisePage(name)));

/// Shows how to do an exercise, the progress in it, its records and every time it was done.
class ExercisePage extends StatefulWidget {
  final String name;

  const ExercisePage(this.name, {super.key});

  @override
  State<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<ExercisePage> {
  late String _name = widget.name;
  ExerciseLibrary? _library;
  List<ExerciseSession> _sessions = [];
  WeightUnit _unit = WeightUnit.kg;
  Measure? _measure;
  double? _step;
  String? _note;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final library = await StorageService.getExerciseLibrary();
    final sessions = await StorageService.getExerciseHistory(_name);
    final unit = await StorageService.getUnit();
    final step = await StorageService.getWeightStep(_name);
    final note = (await StorageService.getPinnedNotes())[StorageService.exerciseKey(_name)];
    if (!mounted) return;
    setState(() {
      _library = library;
      _sessions = sessions;
      _unit = unit;
      _step = step;
      _note = note;
    });
  }

  Future<void> _editNote() async {
    if (await editPinnedNote(context, _name, note: _note)) await _load();
  }

  Future<void> _edit(ExerciseInfo exercise, ExerciseLibrary library) async {
    final saved = await showExerciseForm(context, library, existing: exercise);
    if (saved == null) return;
    _name = saved.name;
    await _load();
  }

  Future<void> _delete(ExerciseInfo exercise) async {
    if (!await _confirmDelete(context, exercise)) return;
    await StorageService.deleteCustomExercise(exercise.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final library = _library;
    return GlassScaffold(
      appBar: glassAppBar(
        context,
        title: Text(_name),
        actions: [
          if (library?.find(_name) case final info?) FavoriteButton(info, library!, onChanged: _load),
          IconButton(tooltip: 'Note', icon: const Icon(Icons.edit_note), onPressed: library == null ? null : _editNote),
        ],
      ),
      body: library == null ? const SizedBox.shrink() : Builder(builder: (context) => _buildList(context, library)),
    );
  }

  Widget _buildList(BuildContext context, ExerciseLibrary library) {
    final info = library.find(_name);
    final cards = [
      if (_note case final note?)
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: NoteText(note, kind: NoteKind.pinned, onTap: _editNote),
        ),
      if (info != null) _buildInfo(info, library),
      _buildProgress(),
    ];
    return ListView.builder(
      padding: glassPagePadding(context, maxWidth: 620),
      itemCount: cards.length + _sessions.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: index < cards.length ? cards[index] : _buildSession(_sessions[index - cards.length]),
      ),
    );
  }

  Widget _buildInfo(ExerciseInfo exercise, ExerciseLibrary library) {
    final p = context.palette, area = exercise.area;
    final alternatives = library.alternativesFor(exercise);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Eyebrow([
              exercise.muscle,
              if (area != null && area != exercise.muscle) area,
              if (exercise.equipment case final equipment?) equipment.label,
              if (exercise.isCustom) 'Your exercise',
            ].join(' • ')),
          ),
          if (exercise.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(exercise.description, style: TextStyle(color: p.ink2, height: 1.4)),
          ],
          if (exercise.videoUrl case final url?) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Watch video'),
              onPressed: () => _openVideo(context, url),
            ),
          ],
          if (alternatives.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Eyebrow('Can be swapped with'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final alternative in alternatives)
                  ActionChip(label: Text(alternative.name), onPressed: () => openExercise(context, alternative.name)),
              ],
            ),
          ],
          if (exercise.isCustom) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(onPressed: () => _edit(exercise, library), child: const Text('Edit')),
                TextButton(
                  onPressed: () => _delete(exercise),
                  child: Text('Delete', style: TextStyle(color: p.red)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  ExerciseKind get _kind => _library?.kindOf(_name) ?? ExerciseKind.weight;

  Widget _buildProgress() {
    final info = _library?.find(_name), movesBody = _kind.movesBody;
    // what was really moved, with the body
    final sessions = info == null ? _sessions : [for (final session in _sessions) session.withLoads(info)];
    final measures = Measure.forSets(sessions.expand((session) => session.sets), kind: _kind);
    // the chosen one may be gone when the user comes back
    final measure = measures.contains(_measure) ? _measure : measures.firstOrNull;
    if (measure == null) return const GlassCard(child: EmptyChart());
    final points = [
      for (final session in sessions.reversed)
        if (measure.of(session.sets) case final value when value > 0) (date: session.day, value: value),
    ];
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (measures.length > 1) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final option in measures)
                  ChoiceChip(
                    label: Text(option.label),
                    showCheckmark: false,
                    selected: option == measure,
                    onSelected: (_) => setState(() => _measure = option),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          TrendChart(
            name: '$_name, ${measure.label}',
            points: points,
            goal: null,
            margin: findRecord(measure, sessions)!.value * 0.05,
            axisDecimals: 0,
            format: (value) => measure.format(value, _unit),
          ),
          const SizedBox(height: 14),
          const Eyebrow('Records'),
          const SizedBox(height: 4),
          for (final measure in measures)
            if (findRecord(measure, sessions) case final record?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 16,
                    children: [
                      Text(measure.label, style: TextStyle(color: context.palette.ink2)),
                      Text.rich(TextSpan(
                        text: measure.format(record.value, _unit),
                        style: TextStyle(fontWeight: FontWeight.bold, color: context.palette.ink),
                        children: [
                          TextSpan(
                            text: '  ${Formats.date(record.session.day)}',
                            style: TextStyle(fontWeight: FontWeight.normal, color: context.palette.muted),
                          ),
                        ],
                      )),
                    ],
                  ),
                ),
              ),
          if (movesBody && measures.contains(Measure.oneRepMax))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('Includes the weight of the body.', style: TextStyle(color: context.palette.muted, fontSize: 13)),
            ),
          if (measures.contains(Measure.heaviest) || _sessions.any((session) => session.sets.any((set) => set.weightKg > 0)))
            TextButton.icon(
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
              icon: const Icon(Icons.tune, size: 18),
              label: Text('Weight step: ${_unit.format(_step ?? _unit.step)}'),
              onPressed: _editStep,
            ),
        ],
      ),
    );
  }

  Future<void> _editStep() async {
    final controller = TextEditingController(text: Formats.decimal(_step ?? _unit.step));
    String? error;
    await showGlassDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          Future<void> save(double? step) async {
            await StorageService.saveWeightStep(_name, step);
            if (ctx.mounted) Navigator.of(ctx).pop();
          }

          return GlassDialog(
            title: const Text('Weight step'),
            content: SizedBox(
              width: 380,
              child: TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Add at a time (${_unit.label})', errorText: error),
              ),
            ),
            actions: [
              if (_step != null) TextButton(onPressed: () => save(null), child: const Text('Reset')),
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  final step = _unit.tryParse(controller.text);
                  if (step == null || step < 0.1) return setDialogState(() => error = 'Enter a weight');
                  save(step);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
    await _load();
  }

  Widget _buildSession(ExerciseSession session) {
    final p = context.palette;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 16,
              children: [
                Text(Formats.date(session.day), style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
                if (session.workoutName case final name?) Text(name, style: TextStyle(color: p.muted)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          for (final SetEntry set in session.sets) Text(describeSet(set, _unit, _kind), style: TextStyle(color: p.ink2, height: 1.5)),
          if (session.note case final note?) NoteText(note),
        ],
      ),
    );
  }
}

Future<bool> _confirmDelete(BuildContext context, ExerciseInfo exercise) async =>
    await showGlassDialog<bool>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: const Text('Delete exercise?'),
        content: Text('${exercise.name} will be removed from your library. Workouts and templates that use it stay as they are.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
        ],
      ),
    ) ??
    false;

Future<void> _openVideo(BuildContext context, String url) async {
  var opened = false;
  try {
    opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    // no browser or video app available
  }
  if (opened || !context.mounted) return;
  await showGlassDialog(
    context: context,
    builder: (ctx) => GlassDialog(
      title: const Text("Couldn't open the video"),
      content: SelectableText('You can copy this link instead:\n$url'),
      actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close'))],
    ),
  );
}
