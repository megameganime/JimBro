import 'dart:convert';
import 'dart:math';

String _newId() {
  final random = Random.secure();
  return List<int>.generate(16, (_) => random.nextInt(256)).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
}

/// What was typed in without the space around it, or null for nothing.
String? textOrNull(String? text) => (text?.trim() ?? '').isEmpty ? null : text!.trim();

DateTime _createdAtFromJson(dynamic value, String? legacyId) {
  if (value != null) return DateTime.parse(value as String);
  final legacyMicroseconds = legacyId == null ? null : int.tryParse(legacyId);
  return legacyMicroseconds == null ? DateTime.now() : DateTime.fromMicrosecondsSinceEpoch(legacyMicroseconds);
}

class WorkoutTemplate {
  final String id;
  final String name;
  final List<String> exerciseNames;
  final List<String> exerciseIds;

  /// What to aim for per exercise, such as '2–3 sets of 8–10 reps', or null.
  final List<String?> exerciseTargets;

  /// Whether an exercise is done together with the next one, see [Exercise.superset].
  final List<bool> exerciseSupersets;
  final DateTime createdAt;

  /// Comes with the app, so it can't be deleted.
  final bool isBuiltIn;

  WorkoutTemplate({
    required this.id,
    required this.name,
    required this.exerciseNames,
    List<String>? exerciseIds,
    List<String?>? exerciseTargets,
    List<bool>? exerciseSupersets,
    DateTime? createdAt,
    this.isBuiltIn = false,
  })  : exerciseSupersets = exerciseSupersets ?? List<bool>.filled(exerciseNames.length, false),
        exerciseTargets = exerciseTargets ?? List<String?>.filled(exerciseNames.length, null),
        exerciseIds = exerciseIds ?? List<String>.generate(exerciseNames.length, (_) => _newId()),
        createdAt = createdAt ?? DateTime.now();

  factory WorkoutTemplate.create(String name,
      [List<String>? exerciseNames, List<String>? exerciseIds, List<String?>? exerciseTargets, List<bool>? exerciseSupersets]) {
    return WorkoutTemplate(
      id: _newId(),
      name: name,
      exerciseNames: exerciseNames ?? [],
      exerciseIds: exerciseIds,
      exerciseTargets: exerciseTargets,
      exerciseSupersets: exerciseSupersets,
      createdAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'exerciseNames': exerciseNames,
        'exerciseIds': exerciseIds,
        'createdAt': createdAt.toIso8601String(),
      };

  factory WorkoutTemplate.fromJson(Map<String, dynamic> json) {
    return WorkoutTemplate(
      id: json['id'] as String,
      name: json['name'] as String,
      exerciseNames: List<String>.from(json['exerciseNames'] ?? []),
      exerciseIds: json['exerciseIds'] == null ? null : List<String>.from(json['exerciseIds']),
      createdAt: _createdAtFromJson(json['createdAt'], json['id'] as String?),
    );
  }

  @override
  String toString() => jsonEncode(toJson());
}

/// Whether the day of a workout is over at [now]. Someone who trains late goes on after midnight, so
/// it isn't until the last set was a while ago.
bool isWorkoutOver(DateTime day, DateTime? lastSetAt, DateTime now) {
  if (!DateTime(day.year, day.month, day.day).isBefore(DateTime(now.year, now.month, now.day))) return false;
  return lastSetAt == null || now.difference(lastSetAt).abs() >= const Duration(hours: 3);
}

class WorkoutInstance {
  final String id;
  final String? templateId;

  /// The name of its template at that time, or the user's own.
  final String? name;
  final DateTime date;
  final List<Exercise> exercises;
  final DateTime createdAt;
  // set when the user taps "Finish workout"
  final bool finished;

  /// How long it took up to [lastSetAt], when it was logged while training.
  final int? trainedSeconds;
  final DateTime? lastSetAt;

  /// Anything worth knowing about the whole workout, such as 'slept badly'.
  final String? note;

  /// What the user weighed at that time, always in kilograms. Null when they never logged it.
  final double? bodyWeightKg;

  WorkoutInstance({
    required this.id,
    this.templateId,
    this.name,
    required this.date,
    required this.exercises,
    DateTime? createdAt,
    this.finished = false,
    this.trainedSeconds,
    this.lastSetAt,
    this.bodyWeightKg,
    String? note,
  })  : createdAt = createdAt ?? DateTime.now(),
        note = textOrNull(note);

  /// True once nobody goes on with it anymore, see [isWorkoutOver].
  bool get isOver => isWorkoutOver(date, lastSetAt, DateTime.now());

  /// A workout is finished when the user says so, or when its day is over.
  bool get isFinished => finished || isOver;

  /// Without a value, everything stays as it is. An empty [note] removes it.
  WorkoutInstance copyWith({
    String? templateId,
    String? name,
    List<Exercise>? exercises,
    bool? finished,
    int? trainedSeconds,
    DateTime? lastSetAt,
    String? note,
  }) =>
      WorkoutInstance(
        id: id,
        templateId: templateId ?? this.templateId,
        name: name ?? this.name,
        date: date,
        exercises: exercises ?? this.exercises,
        createdAt: createdAt,
        finished: finished ?? this.finished,
        trainedSeconds: trainedSeconds ?? this.trainedSeconds,
        lastSetAt: lastSetAt ?? this.lastSetAt,
        bodyWeightKg: bodyWeightKg,
        note: note ?? this.note,
      );

  /// Today's workout from [template], without any sets yet.
  factory WorkoutInstance.fromTemplate(WorkoutTemplate template) => WorkoutInstance.create(
        templateId: template.id,
        name: template.name,
        date: DateTime.now(),
        exercises: [
          for (final (i, name) in template.exerciseNames.indexed)
            Exercise(
              id: template.exerciseIds[i],
              name: name,
              sets: [],
              target: template.exerciseTargets[i],
              superset: template.exerciseSupersets[i],
            ),
        ],
      );

  factory WorkoutInstance.create({String? templateId, String? name, required DateTime date, required List<Exercise> exercises}) {
    return WorkoutInstance(
      id: _newId(),
      templateId: templateId,
      name: name,
      date: date,
      exercises: exercises,
      createdAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'templateId': templateId,
        'name': name,
        'date': date.toIso8601String(),
        'exercises': exercises.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'finished': finished,
      };

  factory WorkoutInstance.fromJson(Map<String, dynamic> json) {
    return WorkoutInstance(
      id: json['id'] as String,
      templateId: json['templateId'] as String?,
      name: json['name'] as String?,
      date: DateTime.parse(json['date'] as String),
      exercises: (json['exercises'] as List<dynamic>? ?? [])
          .map((e) => Exercise.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
        createdAt: _createdAtFromJson(json['createdAt'], json['id'] as String?),
        finished: json['finished'] as bool? ?? false,
    );
  }
}

class Exercise {
  final String id;
  final String name;
  final List<SetEntry> sets;
  final DateTime createdAt;

  /// What to aim for, taken from the template.
  final String? target;

  /// What was special this time, such as 'left shoulder hurt'.
  final String? note;

  /// Whether it's done in turns with the next exercise of the workout. Means nothing for the last one.
  final bool superset;

  /// The [WorkoutInstance.bodyWeightKg] of its workout, when it was loaded.
  final double? bodyWeightKg;

  Exercise({
    required this.id,
    required this.name,
    required this.sets,
    DateTime? createdAt,
    this.target,
    this.superset = false,
    this.bodyWeightKg,
    String? note,
  })  : createdAt = createdAt ?? DateTime.now(),
        note = textOrNull(note);

  /// Without a value, everything stays as it is. An empty [note] removes it.
  Exercise copyWith({List<SetEntry>? sets, String? note, bool? superset}) => Exercise(
        id: id,
        name: name,
        sets: sets ?? this.sets,
        createdAt: createdAt,
        target: target,
        superset: superset ?? this.superset,
        bodyWeightKg: bodyWeightKg,
        note: note ?? this.note,
      );

  factory Exercise.create(String name) {
    return Exercise(
      id: _newId(),
      name: name,
      sets: [],
      createdAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'sets': sets.map((s) => s.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      sets: (json['sets'] as List<dynamic>? ?? [])
          .map((s) => SetEntry.fromJson(Map<String, dynamic>.from(s as Map)))
          .toList(),
        createdAt: _createdAtFromJson(json['createdAt'], json['id'] as String?),
    );
  }
}

/// What a set was for.
enum SetKind {
  working('Normal set', ''),
  warmUp('Warm-up', 'W'),
  drop('Drop set', 'D'),
  failure('To failure', 'F');

  const SetKind(this.label, this.mark);

  final String label;

  /// Shown in place of the number of the set.
  final String mark;
}

class SetEntry {
  // Stored internally as kilograms
  final double weightKg;
  final int reps;
  final int? durationSeconds;

  /// Null for sets that were logged before they had a kind. Those may include warm-ups.
  final SetKind? kind;

  /// How many more reps would have been possible, if the user said so.
  final int? repsLeft;

  SetEntry({
    required this.weightKg,
    required this.reps,
    this.durationSeconds,
    this.kind,
    this.repsLeft,
  });

  bool get isWarmUp => kind == SetKind.warmUp;

  /// Without a value, everything stays as it is.
  SetEntry copyWith({
    double? weightKg,
    int? reps,
    int? Function()? durationSeconds,
    SetKind? kind,
    int? Function()? repsLeft,
  }) =>
      SetEntry(
        weightKg: weightKg ?? this.weightKg,
        reps: reps ?? this.reps,
        durationSeconds: durationSeconds == null ? this.durationSeconds : durationSeconds(),
        kind: kind ?? this.kind,
        repsLeft: repsLeft == null ? this.repsLeft : repsLeft(),
      );

  Map<String, dynamic> toJson() => {
        'weightKg': weightKg,
        'reps': reps,
        'durationSeconds': durationSeconds,
      };

  factory SetEntry.fromJson(Map<String, dynamic> json) {
    return SetEntry(
      weightKg: (json['weightKg'] as num).toDouble(),
      reps: (json['reps'] as num).toInt(),
      durationSeconds: json['durationSeconds'] as int?,
    );
  }
}