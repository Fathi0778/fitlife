import 'package:fitlife/models/progress_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day = DateTime(2026, 12, 1);
  DailyValue v(int offset, double? value) =>
      DailyValue(day.add(Duration(days: offset)), value);

  test('average ignores days with no data', () {
    final series = MetricSeries([v(0, 6000), v(1, null), v(2, 10000)], 8000);
    expect(series.daysWithData, 2);
    expect(series.average, 8000);
  });

  test('a recorded zero counts as data', () {
    final series = MetricSeries([v(0, 0), v(1, null)], 8000);
    expect(series.daysWithData, 1);
    expect(series.hasData, isTrue);
  });

  test('counts the days the goal was met and the best day', () {
    final series =
        MetricSeries([v(0, 9000), v(1, 7000), v(2, 12000)], 8000);
    expect(series.daysGoalMet, 2);
    expect(series.best, 12000);
  });

  test('empty series has no data', () {
    final series = MetricSeries([v(0, null), v(1, null)], 8000);
    expect(series.hasData, isFalse);
    expect(series.average, 0);
  });
}