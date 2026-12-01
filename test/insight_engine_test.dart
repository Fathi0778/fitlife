import 'package:fitlife/core/insights/insight_engine.dart';
import 'package:fitlife/models/goal_model.dart';
import 'package:fitlife/models/insight.dart';
import 'package:flutter_test/flutter_test.dart';

// Defaults: 8000 steps, 500 kcal, 2000 ml water, 8 h sleep, 150 min/week.
final start = DateTime(2026, 11, 18); // index 13 = 1 Dec 2026 (today)
final now = DateTime(2026, 12, 1, 15); // Tuesday, 3 PM

DayData day(int i,
        {int? steps,
        int? calories,
        int? water,
        double? sleep,
        int minutes = 0,
        int count = 0}) =>
    DayData(
      day: start.add(Duration(days: i)),
      steps: steps,
      calories: calories,
      waterMl: water,
      sleepHours: sleep,
      workoutMinutes: minutes,
      workoutCount: count,
    );

List<Insight> run(Map<int, DayData> overrides, {int weekMinutes = 0}) {
  final days = [for (var i = 0; i < 14; i++) overrides[i] ?? day(i)];
  return InsightEngine.generate(InsightInput(
    days: days,
    goals: GoalModel.defaults,
    now: now,
    calendarWeekWorkoutMinutes: weekMinutes,
  ));
}

List<String> ids(List<Insight> insights) => insights.map((i) => i.id).toList();

void main() {
  test('no data gives a "start tracking" message', () {
    expect(ids(run({})), contains('no-data'));
  });

  test('all daily goals met is the top insight', () {
    final result = run({
      13: day(13, steps: 9000, calories: 600, water: 2500, sleep: 8.5),
    });
    expect(result.first.id, 'all-goals');
  });

  test('low water after 2 PM is detected', () {
    expect(ids(run({13: day(13, water: 500)})), contains('water-low'));
  });

  test('step trend up 20% compared with the previous week', () {
    final overrides = <int, DayData>{
      for (var i = 0; i < 7; i++) i: day(i, steps: 5000),
      for (var i = 7; i < 14; i++) i: day(i, steps: 6000),
    };
    expect(ids(run(overrides)), contains('steps-up'));
  });

  test('more workouts than the previous week', () {
    final result = run({
      2: day(2, minutes: 30, count: 1),
      9: day(9, minutes: 30, count: 1),
      11: day(11, minutes: 30, count: 1),
      12: day(12, minutes: 30, count: 1),
    });
    expect(ids(result), contains('workouts-more'));
  });

  test('3-day water streak is celebrated', () {
    final result = run({
      11: day(11, water: 2000),
      12: day(12, water: 2100),
      13: day(13, water: 2000),
    });
    expect(ids(result), contains('water-streak'));
  });

  test('too little data shows "building your insights"', () {
    expect(ids(run({13: day(13, steps: 3000)})), contains('building'));
  });

  test('messages never make medical claims', () {
    final all = [
      ...run({}),
      ...run({13: day(13, steps: 3000, water: 300, sleep: 5)}),
      ...run({13: day(13, steps: 9000, calories: 600, water: 2500, sleep: 9)}),
    ];
    for (final insight in all) {
      final text = '${insight.title} ${insight.message}'.toLowerCase();
      expect(text.contains('diagnos'), isFalse);
      expect(text.contains('disease'), isFalse);
      expect(text.contains('treatment'), isFalse);
    }
  });
}