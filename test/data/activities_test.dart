import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/models/length_unit.dart';

void main() {
  test('every activity has its own id and efforts from easy to hard', () {
    expect({for (final activity in activities) activity.id}, hasLength(activities.length));
    for (final activity in activities) {
      expect(findActivity(activity.id), activity);
      final mets = [for (final effort in activity.efforts) effort.met];
      expect(mets, [...mets]..sort(), reason: activity.name);
      expect(mets.toSet(), hasLength(mets.length), reason: activity.name);
      expect(mets.every((met) => met > 1.5 && met < 15), isTrue, reason: activity.name);
      expect(activity.efforts.contains(activity.usual), activity != otherActivity);
      for (final unit in LengthUnit.values) {
        expect(activity.efforts.map((effort) => effort.describe(unit)).toSet(), hasLength(mets.length), reason: activity.name);
      }
    }
  });

  test('an hour of lifting takes less energy than an hour of cardio', () {
    for (final cardio in [running, cycling, swimming, rowing, jumpingRope]) {
      expect(cardio.usual!.met, greaterThan(weightLifting.usual!.met), reason: cardio.name);
    }
  });

  test('speed is in the unit of the user', () {
    expect(walking.usual!.describe(LengthUnit.cm), '5.6–6.3 km/h');
    expect(walking.usual!.describe(LengthUnit.inch), '3.5–3.9 mph');
    expect(running.effortFor(10.5)!.describe(LengthUnit.cm), '10.8 km/h');
  });

  test('what was stored is still found when the numbers change', () {
    expect(findActivity('no longer there'), otherActivity);
    expect(running.effortFor(8.4), running.usual);
    expect(running.effortFor(null), running.usual);
    expect(otherActivity.effortFor(5), isNull);
  });
}
