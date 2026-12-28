import 'dart:math';

/// What is logged for a set of an exercise.
enum ExerciseKind {
  weight('Weight and reps'),

  /// The weight is what was added to the body.
  bodyWeight('Body weight'),

  /// The weight is what a machine or band took off.
  assisted('Body weight with help'),
  time('Time');

  const ExerciseKind(this.label);

  final String label;

  bool get movesBody => this == bodyWeight || this == assisted;
}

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
  final ExerciseKind kind;

  /// Which part of the body weight is moved, roughly. All of it in a pull-up, only the legs in a
  /// leg raise.
  final double bodyWeightShare;
  final String description;
  final String? videoUrl;
  final bool isCustom;

  const ExerciseInfo({
    required this.id,
    required this.name,
    required this.muscle,
    this.area,
    this.equipment,
    this.kind = ExerciseKind.weight,
    this.bodyWeightShare = 1,
    this.description = '',
    this.videoUrl,
    this.isCustom = false,
  });

  /// Whether it's cardio, which is rated apart from weight lifting.
  bool get isCardio => id == 'lib-light-cardio' || muscle.trim().toLowerCase() == 'cardio';

  /// What was really moved in a set with [weight] by someone of [bodyWeight], both in the same unit.
  /// Without a body weight, only what was added counts.
  double loadOf(double weight, double? bodyWeight) => switch (kind) {
        ExerciseKind.weight || ExerciseKind.time => weight,
        ExerciseKind.bodyWeight => (bodyWeight ?? 0) * bodyWeightShare + weight,
        ExerciseKind.assisted => bodyWeight == null ? 0 : max(0, bodyWeight * bodyWeightShare - weight),
      };
}
