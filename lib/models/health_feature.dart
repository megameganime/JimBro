/// What JimBro can read from other apps or share with them. The user turns on each of them alone.
enum HealthFeature {
  activities,

  /// Of the body, with its fat.
  weight,
  shareWorkouts,
  shareWeights;

  bool get isShared => this == shareWorkouts || this == shareWeights;
}

/// What a scale measures.
enum ScaleValue { weight, bodyFat }

/// Something a scale measured, in kilograms or percent.
typedef ScaleReading = ({DateTime time, double value, String app});

/// Something the user logged that other apps may see.
class SharedRecord {
  /// The id of the workout, or the day of the weight.
  final String item;
  final DateTime start, end;

  /// Of the workout.
  final String? title;

  /// What the workout burned, with and without what the body uses anyway.
  final ({int active, int total})? kcal;

  /// The weight of the user, when this is a weight.
  final double? weightKg;

  const SharedRecord({required this.item, required this.start, required this.end, this.title, this.kcal, this.weightKg});

  /// Changes when any of it does.
  String get content => weightKg == null
      ? '${start.millisecondsSinceEpoch} ${end.millisecondsSinceEpoch} ${kcal?.active} $title'
      : '$weightKg';
}
