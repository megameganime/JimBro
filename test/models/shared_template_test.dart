import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/shared_template.dart';
import 'package:jim_bro/models/workout_models.dart';

import '../helpers.dart';

const _own = ExerciseInfo(
  id: 'own',
  name: 'Kétkezes húzás 🏋',
  muscle: 'chest',
  kind: ExerciseKind.time,
  equipment: Equipment.other,
  description: 'Hurts my left knee',
  videoUrl: 'https://example.com/video?v=1&t=2',
  isCustom: true,
);

/// The text of someone who changes more than the app would.
String _forge(Object? data) {
  final bytes = utf8.encode(jsonEncode(data));
  return 'JIMBRO1:${base64.encode(bytes).replaceAll('=', '')}:${'${sha256.convert(bytes)}'.substring(0, 8)}';
}

void main() {
  final template = WorkoutTemplate(
    id: 'push',
    name: 'Push',
    exerciseNames: ['Pec Deck', _own.name],
    exerciseTargets: ['3–4 sets of 8–10 reps', null],
    exerciseSupersets: [true, false],
  );
  final library = ExerciseLibrary([_own]);
  final text = SharedTemplate.of(template, library).write();

  test('a template arrives complete, with the exercises of the user', () async {
    useEmptyApp();
    expect(text, contains('1. Pec Deck: 3–4 sets of 8–10 reps (superset with the next one)'));
    // as mail programs and chats change it
    for (final arrived in [text, 'Hi!\n> $text\n\nSee you', text.replaceAll('\n', '\r\n'), text.replaceAllMapped(RegExp('(?<=[A-Za-z0-9]{70})'), (_) => '\n')]) {
      final shared = SharedTemplate.read(arrived);
      expect(shared.name, 'Push');
      expect([for (final exercise in shared.exercises) (exercise.name, exercise.target, exercise.superset)],
          [('Pec Deck', '3–4 sets of 8–10 reps', true), (_own.name, null, false)]);
    }

    final saved = await StorageService.addSharedTemplate(SharedTemplate.read(text));
    expect((await StorageService.getWorkoutTemplates()).single.exerciseSupersets, [true, false]);
    final added = (await StorageService.getCustomExercises()).single;
    expect([added.name, added.muscle, added.kind, added.equipment, added.videoUrl], [_own.name, 'Chest', _own.kind, _own.equipment, _own.videoUrl]);
    expect(added.description, isEmpty, reason: 'what the user wrote about it stays private');
    expect(saved.exerciseIds, [library.find('Pec Deck')!.id, added.id]);

    // a second time it doesn't replace anything
    final again = await StorageService.addSharedTemplate(SharedTemplate.read(text));
    expect(again.name, 'Push (2)');
    expect(await StorageService.getWorkoutTemplates(), hasLength(2));
    expect(await StorageService.getCustomExercises(), hasLength(1));
  });

  test('every built-in template can be shared', () {
    for (final template in builtInTemplates) {
      final shared = SharedTemplate.read(SharedTemplate.of(template, ExerciseLibrary()).write());
      expect(shared.exercises.map((exercise) => exercise.name), template.exerciseNames);
      expect(shared.exercises.map((exercise) => exercise.target), template.exerciseTargets);
      expect(shared.exercises.map((exercise) => exercise.superset), template.exerciseSupersets);
    }
  });

  test('damaged texts are noticed', () {
    final start = text.indexOf('JIMBRO1:') + 8;
    for (final damaged in [
      '',
      'Hello',
      text.substring(0, text.length - 1),
      text.substring(0, start + 40),
      for (var i = start; i < text.length; i += 7) text.replaceRange(i, i + 1, text[i] == 'a' ? 'b' : 'a'),
      'x' * 200000 + text,
      _forge(null),
      _forge('Push'),
      _forge(['Push', []]),
      _forge(['Push', 'Bench']),
      _forge([1, [['Bench']]]),
      _forge(['Push', [[' \n ']]]),
      _forge(['Push', [for (var i = 0; i < 61; i++) ['Exercise $i']]]),
    ]) {
      expect(() => SharedTemplate.read(damaged), throwsFormatException, reason: damaged.length > 300 ? 'too long' : damaged);
    }
  });

  test('strange contents are left out', () {
    final shared = SharedTemplate.read(_forge([
      'P' * 5000,
      [
        ['A\u202e\nB', '9 sets of a lot', true, 'M' * 500, 'magic', 7, 'http://example.com'],
        ['Second', '999 sets of 8 reps', 1, 'Chest', 'time', 'cable', 'javascript:alert(1)'],
        ['Third', '3 sets of 8 reps', null, 'Chest', null, null, 'https://me:secret@example.com'],
      ],
    ]));
    expect(shared.name, hasLength(100));
    expect(shared.exercises.map((exercise) => exercise.name), ['A  B', 'Second', 'Third']);
    expect(shared.exercises.map((exercise) => exercise.target), [null, null, '3 sets of 8 reps']);
    expect(shared.exercises.map((exercise) => exercise.superset), [false, true, false]);
    expect(shared.exercises.first.details!.muscle, hasLength(100));
    expect(shared.exercises.map((exercise) => exercise.details!.kind), [ExerciseKind.weight, ExerciseKind.time, ExerciseKind.weight]);
    expect(shared.exercises.map((exercise) => exercise.details!.videoUrl), [null, null, null]);
  });
}
