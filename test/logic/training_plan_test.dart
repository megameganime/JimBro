import 'package:flutter_test/flutter_test.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/models/workout_models.dart';

WorkoutTemplate _template(String id) => WorkoutTemplate(id: id, name: id.toUpperCase(), exerciseNames: ['Bench']);

final _a = _template('a'), _b = _template('b'), _c = _template('c');
final _wednesday = DateTime(2026, 12, 23, 12);

WorkoutInstance _workout(String templateId, {bool finished = false}) =>
    WorkoutInstance(id: 'w', templateId: templateId, date: _wednesday, exercises: [], finished: finished);

void main() {
  group('a week', () {
    final plan = TrainingPlan(week: [_a, null, _b, null, _c, null, null]);

    test('has a workout or a rest day for every weekday', () {
      final wednesday = PlanOfTheDay(plan, _wednesday);
      expect(wednesday.template, _b);
      expect([for (var day = 0; day <= 7; day++) wednesday.after(day)?.id], ['b', null, 'c', null, null, 'a', null, 'b']);
      expect(wednesday.next, (template: _c, days: 2));
      final saturday = PlanOfTheDay(plan, DateTime(2026, 12, 26));
      expect(saturday.template, isNull);
      expect(saturday.next, (template: _a, days: 2));
    });

    test('with one workout comes back to it after a week', () {
      expect(PlanOfTheDay(TrainingPlan(week: [null, null, _b, null, null, null, null]), _wednesday).next, (template: _b, days: 7));
      expect(PlanOfTheDay(const TrainingPlan(), _wednesday).next, isNull);
      expect(const TrainingPlan().isEmpty, isTrue);
    });

    test('knows the workout of today, but not one from another template', () {
      expect(PlanOfTheDay(plan, _wednesday, workouts: [_workout('a')]).workout, isNull);
      expect(PlanOfTheDay(plan, _wednesday, workouts: [_workout('b')]).isDone, isFalse);
      expect(PlanOfTheDay(plan, _wednesday, workouts: [_workout('b', finished: true)]).isDone, isTrue);
      expect(PlanOfTheDay(const TrainingPlan(), _wednesday, workouts: [_workout('a')]).workout, isNull);
    });
  });

  group('workouts that take turns', () {
    final plan = TrainingPlan(rotates: true, rotation: [_a, _b, _c]);

    test('go on with the one after the last, no matter how long ago that was', () {
      expect(plan.nextAfter([]), _a);
      expect(plan.nextAfter(['a']), _b);
      expect(plan.nextAfter(['c', 'b']), _a);
      expect(plan.nextAfter(['b', 'b', 'a']), _c, reason: 'one was done twice');
      expect(const TrainingPlan(rotates: true).nextAfter(['a']), isNull);
    });

    test('can contain one more than once', () {
      final twice = TrainingPlan(rotates: true, rotation: [_a, _b, _a, _c]);
      expect(twice.nextAfter(['a', 'c']), _b);
      expect(twice.nextAfter(['a', 'b', 'a']), _c);
      expect(twice.nextAfter(['c', 'a', 'b', 'a']), _a);
    });

    test('wait until the workout of today is done', () {
      var today = PlanOfTheDay(plan, _wednesday, done: ['a']);
      expect([today.template?.id, today.next?.template.id, today.next?.days], ['b', 'c', null]);
      expect([today.after(0)?.id, today.after(3)?.id], ['b', 'b']);

      today = PlanOfTheDay(plan, _wednesday, done: ['b', 'a'], workouts: [_workout('b')]);
      expect([today.template?.id, today.isDone, today.next?.template.id, today.after(1)?.id], ['b', false, 'c', 'b']);

      today = PlanOfTheDay(plan, _wednesday, done: ['b', 'a'], workouts: [_workout('b', finished: true)]);
      expect([today.template?.id, today.isDone, today.next?.template.id, today.after(1)?.id], ['b', true, 'c', 'c']);
    });
  });
}
