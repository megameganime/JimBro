import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/built_in_exercises.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/data/preset_templates.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/rep_target.dart';

void main() {
  final library = ExerciseLibrary();
  List<String> search(String query, {String? muscle}) => library.search(query, muscle: muscle).map((exercise) => exercise.name).toList();

  test('built-in exercises are complete and unique', () {
    expect(builtInExercises.map((exercise) => exercise.id).toSet(), hasLength(builtInExercises.length));
    expect(builtInExercises.map((exercise) => exercise.name.toLowerCase()).toSet(), hasLength(builtInExercises.length));
    for (final exercise in builtInExercises) {
      expect(exercise.muscle, isNotEmpty, reason: exercise.name);
      expect(exercise.equipment, isNotNull, reason: exercise.name);
      expect(exercise.description.length, greaterThan(40), reason: exercise.name);
      final video = exercise.videoUrl;
      if (video != null) expect(Uri.parse(video).isScheme('https'), isTrue, reason: exercise.name);
    }
  });

  test('templates only use exercises from the library and have a target for each', () {
    final target = RegExp(r'^\d+(–\d+)? sets of \d+–\d+ reps(, including \d+(–\d+)? warm-up sets?)?$');
    expect(builtInTemplates.map((template) => template.id).toSet(), hasLength(2 * presetTemplates.length));
    for (final template in builtInTemplates) {
      expect(template.isBuiltIn, isTrue);
      expect(template.exerciseNames, isNotEmpty);
      for (final name in template.exerciseNames) {
        expect(library.find(name), isNotNull, reason: '$name in ${template.name}');
      }
      for (final text in template.exerciseTargets) {
        expect(text, matches(target), reason: template.name);
      }
    }
    for (final slot in presetTemplates.expand((template) => template.exercises)) {
      for (final alternative in slot.alternatives) {
        expect(library.find(alternative), isNotNull, reason: alternative);
      }
    }
  });

  test('easier weeks have the same exercises and reps with no more sets', () {
    for (final preset in presetTemplates) {
      final [usual, easy] = [
        for (final id in [preset.id, preset.easyId]) builtInTemplates.singleWhere((template) => template.id == id),
      ];
      expect(easy.exerciseNames, usual.exerciseNames);
      expect(easyTemplateIds, allOf(contains(easy.id), isNot(contains(usual.id))));
      var fewer = 0;
      for (final (i, text) in easy.exerciseTargets.indexed) {
        final target = RepTarget.tryParse(text)!, usualTarget = RepTarget.tryParse(usual.exerciseTargets[i])!;
        expect((target.minReps, target.maxReps), (usualTarget.minReps, usualTarget.maxReps));
        expect((target.minWarmUps, target.maxWarmUps), (usualTarget.minWarmUps, usualTarget.maxWarmUps));
        expect(target.maxSets, lessThanOrEqualTo(usualTarget.maxSets));
        if (target.maxSets < usualTarget.maxSets) fewer++;
      }
      expect(fewer, greaterThan(0), reason: easy.name);
    }
    expect([for (final template in builtInTemplates.skip(10)) template.name.split(':').first],
        [...List.filled(5, 'Starting week'), ...List.filled(5, 'Deload')]);
  });

  test('exercises without a weight of their own say what counts', () {
    final body = builtInExercises.where((exercise) => exercise.kind.movesBody);
    for (final exercise in body) {
      expect(exercise.bodyWeightShare, inInclusiveRange(0.1, 1), reason: exercise.name);
    }
    expect(library.kindOf('pull-up'), ExerciseKind.bodyWeight);
    expect([for (final exercise in builtInExercises) if (exercise.kind == ExerciseKind.time) exercise.name], ['Long-Lever Plank', 'Light Cardio']);
    final others = builtInExercises.where((exercise) => exercise.equipment == Equipment.bodyWeight && exercise.kind == ExerciseKind.weight);
    expect(others, isEmpty);
  });

  test('text, muscle, equipment and favorites can be combined', () {
    final library = ExerciseLibrary(
      const [ExerciseInfo(id: 'own', name: 'Plate press', muscle: 'Chest', isCustom: true)],
      {'lib-db-bench-press', 'lib-pull-up', 'own'},
      {Equipment.dumbbells},
    );
    List<String> search(String query, {String? muscle, Equipment? equipment, bool possible = false, bool favorites = false}) => [
          for (final exercise in library.search(query,
              muscle: muscle, equipment: equipment, onlyPossible: possible, onlyFavorites: favorites))
            exercise.name,
        ];
    expect(search('', favorites: true), ['Plate press', 'DB Bench Press', 'Pull-Up']);
    expect(search('press', favorites: true, muscle: 'Chest', equipment: Equipment.dumbbells), ['DB Bench Press']);
    expect(search('press', muscle: 'Chest', possible: true),
        ['Plate press', '45° Incline DB Press', 'DB Bench Press'], reason: 'nobody said what the first one needs');
    expect(search('', equipment: Equipment.cable, possible: true), isEmpty);
    expect(search('', possible: true), contains('Pull-Up'), reason: 'body weight is always there');
  });

  test('swaps the user has the equipment for come first', () {
    final exercise = library.find('Cable Crossover Ladder')!;
    final all = library.alternativesFor(exercise).map((other) => other.name).toList();
    expect(all, ['Pec Deck', 'Bottom-Half DB Flye']);
    expect(ExerciseLibrary(const [], const {}, {Equipment.dumbbells}).alternativesFor(exercise).map((other) => other.name),
        all.reversed);
  });

  test('search finds exercises by name, muscle and common words', () {
    expect(search('pullup'), contains('Pull-Up'));
    expect(search('lats'), contains('Pull-Up'));
    expect(search('dumbbell curl'), contains('DB Curl'));
    expect(search('45 incline'), contains('45° Incline DB Press'));
    expect(search('legs').length, greaterThan(20));
    expect(search('curl', muscle: 'Biceps'), isNot(contains('Lying Leg Curl')));
    expect(search(''), hasLength(builtInExercises.length));
    expect(search('zzz'), isEmpty);
  });

  test('exercises can be swapped both ways', () {
    for (final exercise in builtInExercises) {
      for (final alternative in library.alternativesFor(exercise)) {
        expect(alternative.id, isNot(exercise.id));
        expect(library.alternativesFor(alternative).map((other) => other.id), contains(exercise.id));
      }
    }
  });

  test('own exercises come first and can add a muscle group', () {
    final own = ExerciseLibrary([const ExerciseInfo(id: 'x', name: 'Plate Pinch', muscle: 'Forearms', isCustom: true)]);
    expect(own.muscles.last, 'Forearms');
    expect(own.find(' plate pinch ')?.id, 'x');
    expect(own.exercises.first.id, 'x');
  });
}
