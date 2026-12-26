enum Gender {
  male('Male'),
  female('Female'),
  other('Other');

  const Gender(this.label);

  final String label;
}

/// How active someone is, with the usual factor on top of the calories burned at rest.
enum ActivityLevel {
  low('Mostly sitting', 1.2),
  light('Training 1-3 days a week', 1.375),
  moderate('Training 3-5 days a week', 1.55),
  high('Training 6-7 days a week', 1.725),
  veryHigh('Hard training and a physical job', 1.9);

  const ActivityLevel(this.label, this.factor);

  final String label;
  final double factor;
}

/// Lifting experience, with the share of body weight that can be gained as muscle per month.
enum TrainingLevel {
  beginner('Less than 1 year', 0.01, 0.015),
  intermediate('1-3 years', 0.005, 0.01),
  advanced('More than 3 years', 0.0025, 0.005);

  const TrainingLevel(this.label, this.minMonthlyGain, this.maxMonthlyGain);

  final String label;
  final double minMonthlyGain;
  final double maxMonthlyGain;
}

/// What the user chose to tell about their body. Everything is optional, and lengths are
/// in centimetres.
class BodyProfile {
  final DateTime? birthDate;
  final Gender? gender;
  final double? heightCm;
  final double? neckCm;
  final double? chestCm;
  final double? waistCm;
  final double? hipsCm;
  final double? armCm;
  final double? thighCm;
  final double? bodyFatPercent;
  final ActivityLevel? activity;
  final TrainingLevel? training;

  const BodyProfile({
    this.birthDate,
    this.gender,
    this.heightCm,
    this.neckCm,
    this.chestCm,
    this.waistCm,
    this.hipsCm,
    this.armCm,
    this.thighCm,
    this.bodyFatPercent,
    this.activity,
    this.training,
  });

  bool get isEmpty => [
        birthDate,
        gender,
        heightCm,
        neckCm,
        chestCm,
        waistCm,
        hipsCm,
        armCm,
        thighCm,
        bodyFatPercent,
        activity,
        training,
      ].every((value) => value == null);

  /// Age in full years on the day of [now].
  int? ageOn(DateTime now) {
    final birth = birthDate;
    if (birth == null) return null;
    final hadBirthday = now.month > birth.month || (now.month == birth.month && now.day >= birth.day);
    return now.year - birth.year - (hadBirthday ? 0 : 1);
  }
}
