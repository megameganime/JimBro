import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/logic/workout_score.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/shared_template.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/services/sharing.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/logo.dart';

/// Passes a [template] on as text.
Future<void> shareTemplate(BuildContext context, WorkoutTemplate template, ExerciseLibrary library) async {
  final sharing = Sharing.instance;
  await sharing.text(SharedTemplate.of(template, library).write(), origin: _areaOf(context));
  if (sharing.opensApps || !context.mounted) return;
  // a message at the bottom of the page would be behind the dialog this is called from
  await showGlassDialog<void>(
    context: context,
    builder: (ctx) => GlassDialog(
      title: const Text('Copied'),
      content: const Text('Paste it into a message.'),
      actions: [ElevatedButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Done'))],
    ),
  );
}

Rect? _areaOf(BuildContext context) {
  final box = context.findRenderObject();
  return box is RenderBox && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
}

/// Adds a template that someone else shared. Returns null if the user cancels.
Future<WorkoutTemplate?> showAddSharedTemplate(BuildContext context, ExerciseLibrary library) => showGlassDialog<WorkoutTemplate>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AddSharedTemplate(library),
    );

class _AddSharedTemplate extends StatefulWidget {
  final ExerciseLibrary library;

  const _AddSharedTemplate(this.library);

  @override
  State<_AddSharedTemplate> createState() => _AddSharedTemplateState();
}

class _AddSharedTemplateState extends State<_AddSharedTemplate> {
  final _text = TextEditingController();
  SharedTemplate? _template;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final copied = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (copied == null || !mounted) return;
    _text.text = copied;
    _read();
  }

  void _read() {
    SharedTemplate? template;
    String? error;
    try {
      if (_text.text.trim().isNotEmpty) template = SharedTemplate.read(_text.text);
    } on FormatException {
      error = 'There is no whole template in this text. Copy all of the message.';
    }
    setState(() {
      _template = template;
      _error = error;
    });
  }

  Future<void> _add() async {
    final template = await StorageService.addSharedTemplate(_template!);
    if (mounted) Navigator.of(context).pop(template);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette, template = _template;
    return GlassDialog(
      title: const Text('Add a shared template'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 420),
          TextField(
            controller: _text,
            minLines: 2,
            maxLines: 4,
            onChanged: (_) => _read(),
            decoration: InputDecoration(
              labelText: 'The message you got',
              errorText: _error,
              errorMaxLines: 4,
              suffixIcon: IconButton(tooltip: 'Paste', icon: const Icon(Icons.content_paste), onPressed: _paste),
            ),
          ),
          if (template != null) ...[
            const SizedBox(height: 18),
            SectionTitle(template.name),
            for (final exercise in template.exercises) ...[
              const SizedBox(height: 10),
              Text(exercise.name, style: TextStyle(fontWeight: FontWeight.bold, color: p.ink)),
              if (exercise.target case final target?) Text(target, style: TextStyle(fontSize: 13, color: p.ink2)),
              if (widget.library.find(exercise.name) == null)
                Text(
                  'New in your library: ${exercise.details?.muscle ?? 'Other'}',
                  style: TextStyle(fontSize: 13, color: p.green),
                ),
            ],
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: template == null ? null : _add, child: const Text('Add')),
      ],
    );
  }
}

/// Shows what others will see of a [workout] before it's shared.
Future<void> showShareWorkout(
  BuildContext context, {
  required WorkoutInstance workout,
  required String title,
  required ExerciseLibrary library,
  required WeightUnit unit,
}) =>
    showGlassDialog<void>(
      context: context,
      builder: (_) => _ShareWorkout(SharedWorkout(workout, title, library, unit)),
    );

/// What is shared of a workout. Notes and anything about the body stay out.
class SharedWorkout {
  final WorkoutInstance workout;
  final String title;
  final ExerciseLibrary library;
  final WeightUnit unit;

  const SharedWorkout(this.workout, this.title, this.library, this.unit);

  Iterable<Exercise> get exercises => workout.exercises.where((exercise) => _setsOf(exercise).isNotEmpty);

  static Iterable<SetEntry> _setsOf(Exercise exercise) => exercise.sets.where((set) => !set.isWarmUp);

  /// Null when it would tell something about the body, because the weight of the user is part of it.
  int? get score => exercises.any((exercise) => library.kindOf(exercise.name).movesBody)
      ? null
      : ScoreRule(unit, library, exercises).scoreOfWorkout(workout);

  /// Such as '8 × 100.0 kg, 6 × 105.0 kg', or '8, 6 reps' without the weights.
  String describe(Exercise exercise, {required bool withWeights}) {
    final kind = library.kindOf(exercise.name), sets = _setsOf(exercise);
    bool isTimed(SetEntry set) => set.durationSeconds != null && (set.reps <= 0 || kind == ExerciseKind.time);
    if (sets.every(isTimed)) return '${sets.map((set) => set.durationSeconds).join(', ')} s';
    if (withWeights && sets.any((set) => set.weightKg > 0)) {
      final sign = switch (kind) {
        ExerciseKind.bodyWeight => '+',
        ExerciseKind.assisted => '−',
        _ => '',
      };
      return [
        for (final set in sets) set.weightKg > 0 ? '${set.reps} × $sign${unit.format(set.weightKg)}' : '${set.reps} reps',
      ].join(', ');
    }
    return '${sets.map((set) => set.reps).join(', ')} reps';
  }

  String write({required bool withWeights}) => [
        '$title, ${Formats.date(workout.date)}',
        '',
        for (final exercise in exercises) '${exercise.name}: ${describe(exercise, withWeights: withWeights)}',
        if (score case final score? when withWeights) ...['', 'Score $score'],
      ].join('\n');
}

class _ShareWorkout extends StatefulWidget {
  final SharedWorkout shared;

  const _ShareWorkout(this.shared);

  @override
  State<_ShareWorkout> createState() => _ShareWorkoutState();
}

class _ShareWorkoutState extends State<_ShareWorkout> {
  final _picture = GlobalKey();
  bool _withWeights = false;

  Future<void> _shareText(BuildContext button) async {
    final navigator = Navigator.of(context), messenger = ScaffoldMessenger.of(context), sharing = Sharing.instance;
    await sharing.text(widget.shared.write(withWeights: _withWeights), origin: _areaOf(button));
    if (navigator.mounted) navigator.pop();
    if (sharing.opensApps) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Copied. Paste it into a message.')));
  }

  Future<void> _sharePicture(BuildContext button) async {
    final navigator = Navigator.of(context), origin = _areaOf(button);
    final boundary = _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final name = 'jimbro-${StorageService.dayKey(widget.shared.workout.date)}.png';
    final isDone = await Sharing.instance.picture(name, bytes!.buffer.asUint8List(), origin: origin);
    if (isDone && navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final opensApps = Sharing.instance.opensApps;
    return GlassDialog(
      title: const Text('Share workout'),
      content: Column(
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Weights and score'),
            value: _withWeights,
            onChanged: (withWeights) => setState(() => _withWeights = withWeights),
          ),
          const SizedBox(height: 8),
          // the picture has the same size on every screen
          FittedBox(
            fit: BoxFit.scaleDown,
            child: RepaintBoundary(key: _picture, child: WorkoutPicture(widget.shared, withWeights: _withWeights)),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        Builder(
          builder: (button) => OutlinedButton(
            onPressed: () => _shareText(button),
            child: Text(opensApps ? 'As text' : 'Copy text'),
          ),
        ),
        Builder(
          builder: (button) => ElevatedButton(
            onPressed: () => _sharePicture(button),
            child: Text(opensApps ? 'Picture' : 'Save picture'),
          ),
        ),
      ],
    );
  }
}

/// A finished workout for others, in the colors of the app.
class WorkoutPicture extends StatelessWidget {
  final SharedWorkout shared;
  final bool withWeights;

  const WorkoutPicture(this.shared, {super.key, required this.withWeights});

  @override
  Widget build(BuildContext context) {
    final p = context.palette, score = withWeights ? shared.score : null;
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: 360,
        padding: const EdgeInsets.all(24),
        color: p.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Logo(size: 32),
                const SizedBox(width: 8),
                Text('Jim', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: p.ink)),
                GradientText('Bro', fontSize: 20, gradient: AppGradients.brandText(context)),
                const Spacer(),
                Text(Formats.date(shared.workout.date), style: TextStyle(color: p.ink2)),
              ],
            ),
            const SizedBox(height: 20),
            GradientText(shared.title, fontSize: 28),
            const SizedBox(height: 4),
            for (final exercise in shared.exercises) ...[
              const SizedBox(height: 12),
              Text(exercise.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: p.ink)),
              const SizedBox(height: 2),
              Text(shared.describe(exercise, withWeights: withWeights), style: TextStyle(color: p.ink2)),
            ],
            if (score != null) ...[
              const SizedBox(height: 20),
              const Eyebrow('Score'),
              GradientText('$score', fontSize: 40),
            ],
          ],
        ),
      ),
    );
  }
}
