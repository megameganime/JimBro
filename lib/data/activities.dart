import 'dart:math';

import 'package:flutter/material.dart' show IconData, Icons;
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/models/length_unit.dart';

/// An hour of weight lifting burns much less than an hour of cardio, so they are counted apart.
enum ActivityKind {
  lifting('Weight lifting'),
  cardio('Cardio and sports');

  const ActivityKind(this.label);

  final String label;
}

/// How hard an activity is done.
class Effort {
  /// How much energy it takes compared to resting (metabolic equivalent of task).
  final double met;

  final String? _label;
  final double? _minKmh, _maxKmh;

  const Effort(this.met, String this._label) : _minKmh = null, _maxKmh = null;

  /// An effort that depends on the speed, in km/h.
  const Effort.speed(this.met, double this._minKmh, double this._maxKmh) : _label = null;

  String describe(LengthUnit unit) {
    final min = _minKmh, max = _maxKmh;
    if (min == null || max == null) return _label!;
    final inMiles = unit == LengthUnit.inch;
    String format(double kmh) => Formats.decimal(inMiles ? kmh / 1.609344 : kmh);
    return '${min == max ? format(min) : '${format(min)}–${format(max)}'} ${inMiles ? 'mph' : 'km/h'}';
  }
}

class Activity {
  /// Stored with what the user logs, so it never changes.
  final String id;
  final String name;
  final IconData icon;
  final ActivityKind kind;

  /// From easy to hard. Empty when only the user can know the calories.
  final List<Effort> efforts;
  final int _usual;

  /// About how many steps a minute of it adds to a step counter.
  final int stepsPerMinute;

  const Activity(
    this.id,
    this.name,
    this.icon,
    this.efforts, {
    this.kind = ActivityKind.cardio,
    int usual = 0,
    this.stepsPerMinute = 0,
  }) : _usual = usual;

  /// The effort to start with.
  Effort? get usual => efforts.isEmpty ? null : efforts[_usual];

  /// The effort closest to a stored [met], in case the numbers above change one day.
  Effort? effortFor(double? met) => met == null || efforts.isEmpty
      ? usual
      : efforts.reduce((a, b) => (a.met - met).abs() <= (b.met - met).abs() ? a : b);
}

// Energy use from the 2024 Adult Compendium of Physical Activities, https://pacompendium.com

const weightLifting = Activity('weights', 'Weight lifting', Icons.fitness_center, kind: ActivityKind.lifting, [
  Effort(3.5, 'Normal, 8–15 reps'),
  Effort(5, 'Heavy squats or deadlifts'),
  Effort(6, 'Very hard'),
]);

const walking = Activity('walking', 'Walking', Icons.directions_walk, usual: 1, stepsPerMinute: 100, [
  Effort.speed(3.8, 4.5, 5.5),
  Effort.speed(4.8, 5.6, 6.3),
  Effort.speed(5.5, 6.4, 7.1),
  Effort.speed(7, 7.2, 7.9),
]);

const running = Activity('running', 'Running', Icons.directions_run, usual: 1, stepsPerMinute: 160, [
  Effort.speed(6.5, 6.4, 6.8),
  Effort.speed(8.5, 8, 8.4),
  Effort.speed(9.3, 9.7, 10.1),
  Effort.speed(10.5, 10.8, 10.8),
  Effort.speed(11.8, 12.1, 12.1),
]);

const cycling = Activity('cycling', 'Cycling', Icons.directions_bike, usual: 2, [
  Effort.speed(5.8, 15.1, 15.1),
  Effort.speed(6.8, 16.1, 19.2),
  Effort.speed(8, 19.3, 22.4),
  Effort.speed(10, 22.5, 25.6),
  Effort.speed(12, 25.7, 30.6),
]);

const swimming = Activity('swimming', 'Swimming', Icons.pool, [
  Effort(5.8, 'Slow laps'),
  Effort(8, 'Medium laps'),
  Effort(9.8, 'Fast laps'),
]);

const rowing = Activity('rowing', 'Rowing machine', Icons.rowing, [
  Effort(5, 'Under 100 watts'),
  Effort(7.5, '100–149 watts'),
  Effort(11, '150–199 watts'),
]);

const stairs = Activity('stairs', 'Climbing stairs', Icons.stairs, stepsPerMinute: 100, [
  Effort(4.5, 'Slow'),
  Effort(6.8, 'Normal pace'),
  Effort(9.3, 'Fast'),
]);

const jumpingRope = Activity('rope', 'Jumping rope', Icons.sports_gymnastics, stepsPerMinute: 100, [
  Effort(8.3, 'Under 100 jumps a minute'),
  Effort(11.8, '100–120 jumps a minute'),
  Effort(12.3, '120–160 jumps a minute'),
]);

/// Anything else. The user knows the calories from a watch or a machine.
const otherActivity = Activity('other', 'Other', Icons.more_horiz, []);

const activities = [
  weightLifting,
  Activity('body_weight', 'Body weight exercises', Icons.accessibility_new, kind: ActivityKind.lifting, [
    Effort(3, 'Normal'),
    Effort(6.5, 'Very hard'),
  ]),
  Activity('circuit', 'Circuit training', Icons.loop, kind: ActivityKind.lifting, usual: 1, [
    Effort(3.5, 'Easy'),
    Effort(5, 'Normal'),
    Effort(7.5, 'Hard, little rest'),
  ]),
  walking,
  running,
  cycling,
  swimming,
  rowing,
  Activity('elliptical', 'Cross trainer', Icons.nordic_walking, [Effort(5, 'Normal'), Effort(9, 'Hard')]),
  Activity('exercise_bike', 'Exercise bike', Icons.pedal_bike, usual: 1, [
    Effort(4, 'Easy, 50 watts'),
    Effort(6.8, '101–125 watts'),
    Effort(8, '126–150 watts'),
    Effort(9, 'Spinning class'),
  ]),
  stairs,
  Activity('stair_machine', 'Stair machine', Icons.stairs, [Effort(9.3, 'Normal')]),
  jumpingRope,
  Activity('hiit', 'Interval training (HIIT)', Icons.bolt, stepsPerMinute: 100, [Effort(7, 'Normal'), Effort(11, 'Hard')]),
  Activity('aerobics', 'Aerobics', Icons.sports_gymnastics, usual: 1, stepsPerMinute: 100, [
    Effort(4.8, 'Low impact'),
    Effort(7.3, 'Normal'),
    Effort(8, 'High impact'),
  ]),
  Activity('dancing', 'Dancing', Icons.music_note, usual: 1, stepsPerMinute: 100, [
    Effort(4.3, 'Easy'),
    Effort(6.5, 'Zumba class'),
    Effort(9.8, 'Wild'),
  ]),
  Activity('hiking', 'Hiking', Icons.hiking, usual: 1, stepsPerMinute: 100, [
    Effort(3.8, 'Slow'),
    Effort(5.3, 'Normal pace'),
    Effort(6, 'Cross country'),
  ]),
  Activity('football', 'Football (soccer)', Icons.sports_soccer, stepsPerMinute: 100, [Effort(7, 'For fun'), Effort(9.5, 'Match')]),
  Activity('basketball', 'Basketball', Icons.sports_basketball, usual: 1, stepsPerMinute: 100, [
    Effort(5, 'Shooting baskets'),
    Effort(7.5, 'For fun'),
    Effort(8, 'Match'),
  ]),
  Activity('volleyball', 'Volleyball', Icons.sports_volleyball, stepsPerMinute: 100, [
    Effort(3, 'For fun'),
    Effort(6, 'Match'),
    Effort(8, 'On the beach'),
  ]),
  Activity('tennis', 'Tennis', Icons.sports_tennis, usual: 1, stepsPerMinute: 100, [
    Effort(4.5, 'Doubles'),
    Effort(6.8, 'For fun'),
    Effort(8, 'Singles match'),
  ]),
  Activity('badminton', 'Badminton', Icons.sports_tennis, stepsPerMinute: 100, [Effort(5.5, 'For fun'), Effort(7, 'Match')]),
  Activity('table_tennis', 'Table tennis', Icons.sports_tennis, [Effort(4, 'Normal')]),
  Activity('boxing', 'Boxing', Icons.sports_mma, [
    Effort(5.8, 'Punching bag'),
    Effort(7.8, 'Sparring'),
    Effort(12.3, 'In the ring'),
  ]),
  Activity('martial_arts', 'Martial arts', Icons.sports_martial_arts, [
    Effort(5.3, 'Practice, slow'),
    Effort(10.3, 'Normal pace'),
  ]),
  Activity('climbing', 'Climbing', Icons.terrain, [
    Effort(5.8, 'Easy routes'),
    Effort(7.3, 'Hard routes'),
    Effort(8.8, 'Bouldering'),
  ]),
  Activity('ice_skating', 'Ice skating', Icons.ice_skating, usual: 1, [
    Effort(5.5, 'Slow'),
    Effort(7, 'Normal'),
    Effort(9, 'Fast'),
  ]),
  Activity('inline_skating', 'Inline skating', Icons.roller_skating, [
    Effort.speed(7.5, 14.5, 14.5),
    Effort.speed(9.8, 17.7, 17.7),
    Effort.speed(12.3, 21, 21.7),
  ]),
  Activity('skiing', 'Skiing or snowboarding', Icons.downhill_skiing, usual: 1, [
    Effort(4.3, 'Easy'),
    Effort(6.3, 'Normal'),
    Effort(8, 'Hard'),
  ]),
  Activity('cross_country_skiing', 'Cross-country skiing', Icons.nordic_walking, usual: 1, [
    Effort.speed(6.8, 4, 4),
    Effort.speed(8.5, 6.4, 7.9),
    Effort.speed(11.3, 8, 12.7),
  ]),
  Activity('yoga', 'Yoga', Icons.self_improvement, [Effort(2.3, 'Normal'), Effort(4, 'Power yoga')]),
  Activity('pilates', 'Pilates', Icons.self_improvement, [Effort(2.8, 'Normal')]),
  otherActivity,
];

Activity findActivity(String id) =>
    activities.firstWhere((activity) => activity.id == id, orElse: () => otherActivity);

/// What to suggest for burning calories. Weight lifting is there to compare.
const burnSuggestions = [walking, stairs, rowing, swimming, cycling, jumpingRope, running, weightLifting];

/// Splits more than an hour into sessions of the same length.
({int sessions, int minutes}) splitSessions(int minutes) {
  final sessions = max(1, (minutes / 60).ceil());
  return (sessions: sessions, minutes: (minutes / sessions).ceil());
}

String formatSessions(int minutes) {
  final split = splitSessions(minutes);
  return split.sessions == 1 ? '${split.minutes} min' : '${split.sessions} × ${split.minutes} min';
}
