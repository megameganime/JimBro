import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/data/activities.dart';
import 'package:jim_bro/logic/burn_rate.dart';
import 'package:jim_bro/logic/health_data.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/body_profile.dart';
import 'package:jim_bro/models/health_session.dart';

import '../helpers.dart';

void main() {
  final day = DateTime(2026, 12, 26);

  BurnRate rate({DailyLife? dailyLife, double? weightKg = 80}) => BurnRate(
        profile: BodyProfile(dailyLife: dailyLife),
        weights: [if (weightKg != null) (day: DateTime(2026, 12, 1), weightKg: weightKg)],
        usualSteps: (dailyLife ?? DailyLife.someWalking).usualSteps,
      );

  List<ActivityEntry> merge({
    List<ActivityEntry> logged = const [],
    List<ActivityEntry> measured = const [],
    int? steps,
    BurnRate? burnRate,
  }) =>
      mergeActivities(
        logged: logged,
        measured: measured,
        steps: steps == null ? {} : {day: steps},
        burnRate: burnRate ?? rate(),
      );

  ActivityEntry logged(Activity activity, {int minutes = 30, int? kcal = 200, String? name}) => ActivityEntry(
      id: 1, day: day, activity: activity, otherName: name, minutes: minutes, kcal: kcal, isMeasured: true);

  ActivityEntry workout({int? id, String workoutId = 'w'}) => ActivityEntry(
      id: id, day: day, activity: weightLifting, effort: weightLifting.usual, minutes: 30, kcal: 100, workoutId: workoutId);

  ActivityEntry measured(Activity activity, {String id = 'a', int minutes = 60, int? kcal = 300, String? name, int? steps}) =>
      ActivityEntry(
        day: day,
        activity: activity,
        otherName: name,
        effort: activity.usual,
        minutes: minutes,
        kcal: kcal,
        isMeasured: kcal != null,
        healthId: id,
        app: 'Garmin Connect',
        steps: steps,
      );

  group('the same activity recorded by two apps counts once', () {
    List<String> kept(List<HealthSession> sessions) =>
        [for (final session in withoutDuplicates(sessions)) session.id];

    test('with its calories if one of them knows them', () {
      expect(
        kept([
          aSession(running, id: 'long', minutes: 40),
          aSession(running, id: 'calories', minutes: 30, kcal: 300),
        ]),
        ['calories'],
      );
    });

    test('and otherwise the longer one', () {
      expect(
        kept([
          aSession(running, id: 'short', minutes: 30, kcal: 250),
          aSession(walking, id: 'long', minutes: 40, kcal: 300),
        ]),
        ['long'],
      );
      expect(
        kept([aSession(running, id: 'b'), aSession(running, id: 'a')]),
        kept([aSession(running, id: 'a'), aSession(running, id: 'b')]),
      );
    });

    test('but not what only touches or follows it', () {
      expect(
        kept([
          aSession(cycling, id: 'later', hour: 18, minutes: 30),
          aSession(running, id: 'first', hour: 10, minutes: 70),
          aSession(weightLifting, id: 'second', hour: 11, minutes: 60),
        ]),
        ['first', 'second', 'later'],
      );
    });

    test('and what was stopped at once is left out', () {
      expect(kept([aSession(running, minutes: 0)]), isEmpty);
    });
  });

  group('what was logged', () {
    test('as a workout takes the time and calories that were measured', () {
      final entry = merge(logged: [workout()], measured: [measured(weightLifting, minutes: 62, kcal: 327)]).single;
      expect([entry.minutes, entry.kcal, entry.isMeasured], [62, 327, true]);
      expect([entry.workoutId, entry.app, entry.id], ['w', 'Garmin Connect', null]);
    });

    test('as a workout is estimated for the measured time when nobody knows the calories', () {
      final entry = merge(logged: [workout()], measured: [measured(weightLifting, minutes: 60, kcal: null)]).single;
      expect([entry.minutes, entry.kcal, entry.isMeasured], [60, 200, false]);
    });

    test('as a workout keeps what the user corrected', () {
      final entry = merge(logged: [workout(id: 5)], measured: [measured(weightLifting)]).single;
      expect([entry.id, entry.minutes, entry.kcal, entry.app], [5, 30, 100, null]);
    });

    test('as two workouts takes one measurement each', () {
      final entries = merge(
        logged: [workout(), workout(workoutId: 'x')],
        measured: [measured(findActivity('body_weight'), minutes: 20), measured(running), measured(weightLifting, id: 'b', minutes: 50)],
      );
      expect(entries.map((entry) => (entry.workoutId, entry.activity, entry.minutes)),
          [('w', weightLifting, 20), ('x', weightLifting, 50), (null, running, 60)]);
    });

    test('by hand replaces one measurement of the same activity', () {
      final entries = merge(
        logged: [logged(running)],
        measured: [measured(running), measured(running, id: 'b', kcal: 150), measured(cycling, id: 'c', kcal: 400)],
      );
      expect(entries.map((entry) => entry.kcal), [200, 150, 400]);
    });

    test('as something else only stands for what has the same name', () {
      Iterable<String> names(String? own, String? other) => merge(
            logged: [logged(otherActivity, name: own)],
            measured: [measured(otherActivity, name: other)],
          ).map((entry) => entry.name);
      expect(names('golf', 'Golf'), ['golf']);
      expect(names('Golf', 'Sailing'), ['Golf', 'Sailing']);
      expect(names(null, 'Golf'), ['Other', 'Golf']);
      expect(names(null, null), ['Other', 'Other']);
    });
  });

  group('a usual day', () {
    int? usual(Map<int, int> stepsByDaysAgo, {List<ActivityEntry> activities = const []}) {
      DateTime ago(int days) => DateTime(day.year, day.month, day.day - days);
      return findUsualSteps(
        mergeActivities(
          logged: const [],
          measured: activities,
          steps: {for (final MapEntry(key: days, value: count) in stepsByDaysAgo.entries) ago(days): count},
          burnRate: rate(),
        ),
        DateTime(day.year, day.month, day.day + 1, 9),
      );
    }

    test('is the middle one, so a hike or a day without the phone changes little', () {
      expect(usual({0: 4000, 1: 30000, 2: 5000, 3: 100, 4: 6000}), 5000);
      expect(usual({0: 4000, 1: 5000, 2: 6000, 3: 7000}), 5500);
    });

    test('needs three days in the last four weeks, not counting today', () {
      expect(usual({0: 4000, 1: 5000}), isNull);
      expect(usual({-1: 900, 0: 4000, 1: 5000}), isNull, reason: 'today is not over');
      expect(usual({0: 4000, 1: 5000, 28: 6000}), isNull);
      expect(usual({0: 4000, 1: 5000, 27: 6000}), 5000);
    });

    test('includes walks but not the steps of other activities', () {
      final run = measured(running, steps: 5000), walk = measured(walking, id: 'b', steps: 3000);
      expect(usual({0: 12000, 1: 6900, 2: 7100}, activities: [run, walk]), 7000);
    });
  });

  group('steps', () {
    StepsEntry steps(List<ActivityEntry> entries) => entries.first as StepsEntry;

    test('all burn calories, but only those above a usual day are extra', () {
      final few = steps(merge(steps: 1047));
      expect([few.total, few.minutes, few.kcal, few.extraKcal], [1047, 10, 28, 0]);
      final more = steps(merge(steps: 8000, burnRate: rate(dailyLife: DailyLife.sitting)));
      expect([more.total, more.minutes, more.kcal, more.extraKcal], [8000, 80, 213, 80]);
      for (final (dailyLife, kcal) in [(null, 13), (DailyLife.someWalking, 13), (DailyLife.standing, 0), (DailyLife.physicalWork, 0)]) {
        expect(steps(merge(steps: 8000, burnRate: rate(dailyLife: dailyLife))).extraKcal, kcal, reason: '$dailyLife');
      }
    });

    test('include the walks that were recorded', () {
      final entries = merge(
        steps: 10800,
        measured: [measured(walking, kcal: 300, steps: 6600)],
        burnRate: rate(dailyLife: DailyLife.sitting),
      );
      expect(steps(entries).kcal, 412, reason: '300 for the walk and 112 for the other 4200 steps');
      expect(steps(entries).extraKcal, 264, reason: '800 of the 6600 steps are still part of a usual day');
      final walk = entries.last;
      expect([walk.isInSteps, walk.kcal, walk.countedKcal], [true, 300, 0]);
      expect(entries.fold(0, (sum, entry) => sum + entry.countedKcal), 412);
      expect(entries.fold(0, (sum, entry) => sum + entry.extraKcal), 264);
    });

    test('are estimated for walks without them', () {
      final entries = merge(steps: 9000, measured: [measured(walking, minutes: 60, kcal: 300)], burnRate: rate(dailyLife: DailyLife.sitting));
      expect(steps(entries).kcal, 380);
      expect(steps(entries).extraKcal, 200, reason: '4000 of about 6000 steps are more than usual');
    });

    test('of other activities are left out, because those count themselves', () {
      final entries = merge(
        steps: 10900,
        measured: [measured(running, minutes: 30, kcal: 300, steps: 4900)],
        burnRate: rate(dailyLife: DailyLife.sitting),
      );
      expect(entries.map((entry) => entry.countedKcal), [160, 300]);
      expect(entries.map((entry) => entry.extraKcal), [27, 300]);
      // about 160 a minute when they are unknown
      expect(steps(merge(steps: 10900, logged: [logged(running)], burnRate: rate(dailyLife: DailyLife.sitting))).minutes, 61);
      expect(steps(merge(steps: 10900, logged: [logged(cycling)], burnRate: rate(dailyLife: DailyLife.sitting))).minutes, 109);
      expect(steps(merge(steps: 2000, logged: [logged(running)])).kcal, 0);
    });

    test('of a walk the user logged are left out too', () {
      final entries = merge(
        steps: 11000,
        logged: [logged(walking, minutes: 60, kcal: 250)],
        measured: [measured(walking, minutes: 55, steps: 6000)],
        burnRate: rate(dailyLife: DailyLife.sitting),
      );
      expect(entries.map((entry) => (entry.isInSteps, entry.countedKcal)), [(false, 133), (false, 250)]);
      expect(entries.map((entry) => entry.extraKcal), [0, 250]);
    });

    test('need the weight', () {
      expect(steps(merge(steps: 12000, burnRate: rate(weightKg: null))).kcal, isNull);
      expect(steps(merge(steps: 0, burnRate: rate(weightKg: null))).kcal, 0);
    });

    test('may be missing, then walks count themselves', () {
      final walk = merge(measured: [measured(walking)]).single;
      expect([walk.isInSteps, walk.countedKcal], [false, 300]);
    });
  });

  test('the days are in order', () {
    final entries = mergeActivities(
      logged: [ActivityEntry(day: DateTime(2026, 12, 20), activity: running, minutes: 30)],
      measured: [measured(cycling)],
      steps: {DateTime(2026, 12, 24): 4000, DateTime(2026, 12, 19): 5000},
      burnRate: rate(),
    );
    expect(entries.map((entry) => entry.day.day), [19, 20, 24, 26]);
  });
}
