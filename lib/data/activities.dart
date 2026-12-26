import 'dart:math';

import 'package:flutter/material.dart' show IconData, Icons;
import 'package:jim_bro/models/length_unit.dart';

/// A way to burn calories. [met] is how much more energy it takes than resting, from the 2024
/// Adult Compendium of Physical Activities.
class Activity {
  final String name;
  final IconData icon;
  final double met;

  /// The pace [met] is for: a speed in km/h, or a description.
  final ({double min, double max})? speed;
  final String? effort;

  const Activity(this.name, this.icon, this.met, {this.speed, this.effort});

  /// Minutes it takes someone who weighs [weightKg] to burn [kcal] more than they would have
  /// at rest, which is about 1 kcal per kilogram and hour.
  int minutesFor(num kcal, {required double weightKg}) => (kcal / ((met - 1) * weightKg) * 60).ceil();

  String pace(LengthUnit unit) {
    final speed = this.speed;
    if (speed == null) return effort ?? '';
    final inMiles = unit == LengthUnit.inch;
    String format(double kmh) => (inMiles ? kmh / 1.609344 : kmh).toStringAsFixed(1);
    return '${format(speed.min)}–${format(speed.max)} ${inMiles ? 'mph' : 'km/h'}';
  }
}

const briskWalking = Activity('Brisk walking', Icons.directions_walk, 4.8, speed: (min: 5.6, max: 6.3));
const jogging = Activity('Jogging', Icons.directions_run, 8.5, speed: (min: 8.0, max: 8.4));

const activities = [
  briskWalking,
  Activity('Climbing stairs', Icons.stairs, 4.5, effort: 'Slow pace'),
  Activity('Rowing machine', Icons.rowing, 5, effort: 'Under 100 watts'),
  Activity('Swimming', Icons.pool, 5.8, effort: 'Slow laps'),
  Activity('Cycling', Icons.directions_bike, 8, speed: (min: 19.3, max: 22.4)),
  Activity('Jumping rope', Icons.sports_gymnastics, 8.3, effort: 'Under 100 jumps a minute'),
  jogging,
  Activity('Running', Icons.directions_run, 9.3, speed: (min: 9.7, max: 10.1)),
];

/// Splits more than an hour into sessions of the same length.
String formatSessions(int minutes) {
  final sessions = max(1, (minutes / 60).ceil());
  final each = (minutes / sessions).ceil();
  return sessions == 1 ? '$each min' : '$sessions × $each min';
}
