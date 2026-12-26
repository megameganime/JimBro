/// Kinds of meals, with how much of the day's food they usually are compared to each other.
enum MealKind {
  breakfast('Breakfast', 25),
  lunch('Lunch', 35),
  dinner('Dinner', 30),
  snack('Snack', 10);

  const MealKind(this.label, this.share);

  final String label;
  final int share;
}

/// A meal eaten every day, [minutes] after midnight.
class MealTime {
  final MealKind kind;
  final int minutes;

  const MealTime(this.kind, this.minutes);

  /// The schedule until the user makes their own.
  static const recommended = [
    MealTime(MealKind.breakfast, 8 * 60 + 30),
    MealTime(MealKind.lunch, 13 * 60),
    MealTime(MealKind.snack, 16 * 60 + 30),
    MealTime(MealKind.dinner, 19 * 60 + 30),
  ];

  /// iOS plans at most 64 notifications ahead, and every meal needs one per weekday.
  static const maxPerDay = 6;

  @override
  bool operator ==(Object other) => other is MealTime && other.kind == kind && other.minutes == minutes;

  @override
  int get hashCode => Object.hash(kind, minutes);
}
