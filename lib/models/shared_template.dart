import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/rep_target.dart';
import 'package:jim_bro/models/workout_models.dart';

/// A template that is passed on as text. Whoever gets it can read it, and the app can add it.
///
/// The text may come from anyone, so everything in it is checked.
class SharedTemplate {
  final String name;
  final List<SharedExercise> exercises;

  const SharedTemplate(this.name, this.exercises);

  static const _maxText = 100000, _maxExercises = 60, _maxName = 100;
  static final _code = RegExp(r'JIMBRO1:([A-Za-z0-9+/\s]+):\s*([0-9a-f]{8})(?![0-9a-f])');

  /// What the user's [library] says about the exercises goes along, for those who don't have them.
  factory SharedTemplate.of(WorkoutTemplate template, ExerciseLibrary library) => SharedTemplate(
        _clean(template.name) ?? 'Workout',
        [
          for (final (i, name) in template.exerciseNames.indexed.take(_maxExercises))
            if (_clean(name) case final cleaned?)
              SharedExercise(
                cleaned,
                target: _checkTarget(template.exerciseTargets[i]),
                superset: template.exerciseSupersets[i],
                details: switch (library.find(name)) {
                  final info? when info.isCustom => info,
                  _ => null,
                },
              ),
        ],
      );

  /// Finds a template in [text]. Throws a [FormatException] if there is none, or not all of it.
  factory SharedTemplate.read(String text) {
    final match = text.length > _maxText ? null : _code.firstMatch(text);
    if (match == null) throw const FormatException('No template');
    final data = match[1]!.replaceAll(RegExp(r'\s'), ''); // mail programs break long lines
    final List<int> bytes;
    try {
      bytes = base64.decode(base64.normalize(data));
    } on FormatException {
      throw const FormatException('Not all of it');
    }
    if (_checksum(bytes) != match[2]) throw const FormatException('Not all of it');
    if (jsonDecode(utf8.decode(bytes)) case [final String name, final List<dynamic> exercises]
        when exercises.isNotEmpty && exercises.length <= _maxExercises) {
      return SharedTemplate(_clean(name) ?? 'Workout', [for (final exercise in exercises) SharedExercise._read(exercise)]);
    }
    throw const FormatException('Not a template');
  }

  String write() {
    final bytes = utf8.encode(jsonEncode([name, [for (final exercise in exercises) exercise._write()]]));
    return [
      '$name, a workout for JimBro',
      '',
      for (final (i, exercise) in exercises.indexed)
        '${i + 1}. ${exercise.name}${exercise.target == null ? '' : ': ${exercise.target}'}${exercise.superset ? ' (superset with the next one)' : ''}',
      '',
      'To add it, copy this whole message and choose "Add a shared template" when you create a workout.',
      '',
      'JIMBRO1:${base64.encode(bytes).replaceAll('=', '')}:${_checksum(bytes)}',
    ].join('\n');
  }

  static String _checksum(List<int> bytes) => '${sha256.convert(bytes)}'.substring(0, 8);

  /// [text] on one line and not too long, or null if nothing is left.
  static String? _clean(Object? text) {
    if (text is! String) return null;
    // also without characters that turn the reading direction around
    final line = text.replaceAll(RegExp('[\\x00-\\x1f\\x7f-\\x9f\\u200e\\u200f\\u202a-\\u202e\\u2066-\\u2069]'), ' ').trim();
    final short = String.fromCharCodes(line.runes.take(_maxName)).trim();
    return short.isEmpty ? null : short;
  }

  static String? _checkTarget(Object? text) {
    if (text is! String || text.length > _maxName) return null;
    final target = RepTarget.tryParse(text);
    return target == null || target.maxSets > 50 || target.maxReps > 1000 || target.maxWarmUps > target.maxSets ? null : text;
  }

  static String? _checkVideo(Object? text) {
    if (text is! String || text.length > 500) return null;
    final uri = Uri.tryParse(text);
    return uri != null && uri.scheme == 'https' && uri.host.contains('.') && uri.userInfo.isEmpty ? '$uri' : null;
  }
}

class SharedExercise {
  final String name;
  final String? target;
  final bool superset;

  /// Only for exercises that don't come with the app.
  final ExerciseInfo? details;

  const SharedExercise(this.name, {this.target, this.superset = false, this.details});

  List<Object?> _write() {
    final fields = [
      name,
      target,
      superset ? 1 : null,
      if (details case final details?) ...[
        SharedTemplate._clean(details.muscle),
        details.kind.name,
        details.equipment?.name,
        SharedTemplate._checkVideo(details.videoUrl),
      ],
    ];
    while (fields.last == null) {
      fields.removeLast();
    }
    return fields;
  }

  factory SharedExercise._read(Object? data) {
    if (data is! List) throw const FormatException('Not an exercise');
    Object? at(int index) => index < data.length ? data[index] : null;
    final name = SharedTemplate._clean(at(0)), muscle = SharedTemplate._clean(at(3));
    if (name == null) throw const FormatException('No name');
    return SharedExercise(
      name,
      target: SharedTemplate._checkTarget(at(1)),
      superset: at(2) == 1,
      details: muscle == null
          ? null
          : ExerciseInfo(
              id: '',
              name: name,
              muscle: muscle,
              kind: ExerciseKind.values.asNameMap()[at(4)] ?? ExerciseKind.weight,
              equipment: Equipment.values.asNameMap()[at(5)],
              videoUrl: SharedTemplate._checkVideo(at(6)),
              isCustom: true,
            ),
    );
  }
}
