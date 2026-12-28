import 'package:jim_bro/data/built_in_exercises.dart';
import 'package:jim_bro/data/preset_templates.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/workout_models.dart';

/// The built-in exercises together with the ones the user created.
class ExerciseLibrary {
  final List<ExerciseInfo> exercises;

  /// IDs of the exercises the user marked with a star.
  final Set<String> favorites;

  /// What the user can train with, or empty when they didn't say it.
  final Set<Equipment> owned;

  ExerciseLibrary([List<ExerciseInfo> custom = const [], this.favorites = const {}, this.owned = const {}])
      : exercises = [...custom, ...builtInExercises];

  bool isFavorite(ExerciseInfo exercise) => favorites.contains(exercise.id);

  /// Whether the user has what [exercise] needs, as far as the app knows.
  bool isPossible(ExerciseInfo exercise) =>
      owned.isEmpty || const {null, Equipment.bodyWeight}.contains(exercise.equipment) || owned.contains(exercise.equipment);

  /// Muscle groups in display order: the built-in ones, then the user's own.
  late final List<String> muscles = {
    for (final exercise in builtInExercises) exercise.muscle,
    for (final exercise in exercises) exercise.muscle,
  }.toList();

  late final Map<String, ExerciseInfo> _byName = {
    for (final exercise in exercises.reversed) _key(exercise.name): exercise,
  };

  static String _key(String name) => name.trim().toLowerCase();

  ExerciseInfo? find(String name) => _byName[_key(name)];

  /// What is logged for the exercise called [name], which doesn't have to be in the library.
  ExerciseKind kindOf(String name) => find(name)?.kind ?? ExerciseKind.weight;

  /// Exercises that can take the place of [exercise] in a workout, first those the user has the
  /// equipment for.
  List<ExerciseInfo> alternativesFor(ExerciseInfo exercise) {
    final all = (_alternatives[exercise.name] ?? const <String>{}).map(find).nonNulls;
    return [...all.where(isPossible), ...all.where((other) => !isPossible(other))];
  }

  // every exercise in a template slot can replace the others in that slot
  static final Map<String, Set<String>> _alternatives = () {
    final result = <String, Set<String>>{};
    for (final slot in presetTemplates.expand((template) => template.exercises)) {
      final names = [slot.name, ...slot.alternatives];
      for (final name in names) {
        result.putIfAbsent(name, () => {}).addAll(names.where((other) => other != name));
      }
    }
    return result;
  }();

  /// Exercises whose name, muscles or equipment contain every word of [query], optionally only those
  /// of one [muscle] group, with one kind of [equipment], with what the user has or their favorites.
  List<ExerciseInfo> search(
    String query, {
    String? muscle,
    Equipment? equipment,
    bool onlyPossible = false,
    bool onlyFavorites = false,
  }) {
    final words = _searchable(query).split(' ').where((word) => word.isNotEmpty);
    return exercises.where((exercise) {
      if (muscle != null && exercise.muscle != muscle) return false;
      if (equipment != null && exercise.equipment != equipment) return false;
      if (onlyPossible && !isPossible(exercise) || onlyFavorites && !isFavorite(exercise)) return false;
      final text = _searchText(exercise);
      return words.every(text.contains);
    }).toList();
  }

  static String _searchable(String text) => text.toLowerCase().replaceAll(RegExp('[^\\p{L}\\p{N}]+', unicode: true), ' ');

  static String _searchText(ExerciseInfo exercise) {
    final text = _searchable('${exercise.name} ${exercise.muscle} ${exercise.area ?? ''} ${exercise.equipment?.label ?? ''}');
    return [
      text,
      // other words people search for
      if (text.contains('db ')) 'dumbbell',
      if (text.contains('rdl')) 'romanian deadlift',
      if (const {'Quads', 'Hamstrings', 'Glutes', 'Calves', 'Inner thighs'}.contains(exercise.muscle)) 'legs',
      if (exercise.muscle == 'Biceps' || exercise.muscle == 'Triceps') 'arms',
      if (exercise.muscle == 'Abs') 'core',
      text.replaceAll(' ', ''), // 'pullup' finds 'pull-up'
    ].join(' ');
  }
}

/// The ids of the built-in templates for easier weeks.
final easyTemplateIds = {for (final preset in presetTemplates) preset.easyId};

/// The workout templates that come with the app, those for easier weeks last.
final List<WorkoutTemplate> builtInTemplates = () {
  final library = ExerciseLibrary();
  return [
    for (final isEasy in [false, true])
      for (final preset in presetTemplates)
        WorkoutTemplate(
          id: isEasy ? preset.easyId : preset.id,
          name: isEasy ? preset.easyName : preset.name,
          exerciseNames: [for (final slot in preset.exercises) slot.name],
          exerciseIds: [for (final slot in preset.exercises) library.find(slot.name)!.id],
          exerciseTargets: [for (final slot in preset.exercises) isEasy ? slot.easyTarget : slot.target],
          isBuiltIn: true,
        ),
  ];
}();
