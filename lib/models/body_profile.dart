enum Gender {
  male('Male'),
  female('Female'),
  other('Other');

  const Gender(this.label);

  final String label;
}

/// What someone does all day, not counting training. [factor] is how much more they burn than at
/// rest: the middle of what was measured for people who live like that.
/// https://archive.unu.edu/unupress/food2/UID01E/UID01E08.HTM
enum DailyLife {
  sitting('Mostly sitting', 1.45),
  someWalking('Sitting and some walking', 1.65),
  standing('Mostly standing or walking', 1.85),
  physicalWork('Hard physical work', 2.2);

  const DailyLife(this.label, this.factor);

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
  final DailyLife? dailyLife;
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
    this.dailyLife,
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
        dailyLife,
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
