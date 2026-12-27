/// What is needed to do an exercise.
enum Equipment {
  barbell('Barbell'),
  dumbbells('Dumbbells'),
  cable('Cable'),
  machine('Machine'),
  bodyWeight('Body weight'),
  other('Other');

  const Equipment(this.label);

  final String label;
}

/// An exercise in the library, either built in or created by the user.
class ExerciseInfo {
  final String id;
  final String name;

  /// Muscle group the library is sorted by. Users can enter their own.
  final String muscle;

  /// More precise part of the muscle group, such as 'Upper chest'.
  final String? area;

  /// Null when the user didn't say it for their own exercise.
  final Equipment? equipment;
  final String description;
  final String? videoUrl;
  final bool isCustom;

  const ExerciseInfo({
    required this.id,
    required this.name,
    required this.muscle,
    this.area,
    this.equipment,
    this.description = '',
    this.videoUrl,
    this.isCustom = false,
  });
}
