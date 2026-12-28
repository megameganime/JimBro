import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/burn_rate.dart';
import 'package:jim_bro/logic/cardio_score.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';

void main() {
  final start = DateTime(2026, 12, 1);
  BurnRate rate([double? weight]) => BurnRate(
        profile: const BodyProfile(),
        weights: [if (weight != null) (day: start, weightKg: weight)],
        usualSteps: 5000,
      );
  ActivityEntry entry(Activity activity, int minutes, {int day = 1, Effort? effort, int? kcal, String? name}) => ActivityEntry(
        day: DateTime(2026, 12, day),
        activity: activity,
        effort: effort ?? activity.usual,
        minutes: minutes,
        kcal: kcal,
        isMeasured: kcal != null,
        otherName: name,
      );

  test('longer and harder cardio is worth more', () {
    int score(int minutes, Effort effort) => scoreCardio(entry(running, minutes, effort: effort), rate())!;
    expect(score(30, running.efforts[1]), 255); // 8.5 x 30
    expect(score(40, running.efforts[1]), greaterThan(score(30, running.efforts[1])));
    expect(score(30, running.efforts[3]), greaterThan(score(30, running.efforts[1])));
  });

  test('measured calories say how hard it was, whatever the user weighs', () {
    // 80 kg burn 40 kcal at rest in half an hour, so 360 more are 10 times as much
    expect(scoreCardio(entry(running, 30, kcal: 360), rate(80)), 300);
    expect(scoreCardio(entry(running, 30, kcal: 270), rate(60)), 300);
    expect(scoreCardio(entry(otherActivity, 30, kcal: 360), rate(80)), 300);
    expect(scoreCardio(entry(running, 30, kcal: 360), rate()), 255, reason: 'without a weight, only the effort says it');
    expect(scoreCardio(entry(otherActivity, 30, kcal: 360), rate()), isNull);
  });

  test('weight lifting and steps have no cardio score', () {
    expect(scoreCardio(entry(weightLifting, 60), rate(80)), isNull);
    final steps = StepsEntry(day: start, total: 9000, walked: 9000, minutes: 90, kcal: 200, extraKcal: 0);
    expect(scoreCardio(steps, rate(80)), isNull);
  });

  test('it is compared with the last time of the same', () {
    final all = [
      entry(running, 20),
      entry(otherActivity, 10, kcal: 100, name: 'Paddling', day: 2),
      entry(running, 30, day: 3),
      entry(swimming, 30, day: 4),
      entry(otherActivity, 10, kcal: 100, name: 'Surfing', day: 5),
      entry(running, 40, day: 6),
      entry(running, 10, day: 6),
    ];
    final last = [for (final one in all) scoreLastCardio(one, all, rate(80))];
    expect(last, [null, null, 170, null, null, 255, 340]);
  });
}
