/// An exercise in the library, either built in or created by the user.
class ExerciseInfo {
  final String id;
  final String name;

  /// Muscle group the library is sorted by. Users can enter their own.
  final String muscle;

  /// More precise part of the muscle group, such as 'Upper chest'.
  final String? area;
  final String description;
  final String? videoUrl;
  final bool isCustom;

  const ExerciseInfo({
    required this.id,
    required this.name,
    required this.muscle,
    this.area,
    this.description = '',
    this.videoUrl,
    this.isCustom = false,
  });
}
