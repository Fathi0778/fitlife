import 'dart:math' as math;

/// Time window for the Progress screen.
enum ProgressPeriod {
  week,
  month;

  String get label => switch (this) {
        ProgressPeriod.week => 'Last 7 days',
        ProgressPeriod.month => 'Last 30 days',
      };

  int get days => switch (this) {
        ProgressPeriod.week => 7,
        ProgressPeriod.month => 30,
      };
}

/// One day's value for a chart. [value] is null when nothing was recorded,
/// which is different from a recorded value of 0.
class DailyValue {
  final DateTime day;
  final double? value;

  const DailyValue(this.day, this.value);
}

/// A series of daily values plus statistics calculated from real records.
class MetricSeries {
  final List<DailyValue> days;
  final double goal;

  const MetricSeries(this.days, this.goal);

  /// Only the days that actually have data.
  List<double> get _recorded =>
      days.map((d) => d.value).whereType<double>().toList();

  int get daysWithData => _recorded.length;

  bool get hasData => daysWithData > 0;

  double get total => _recorded.fold(0.0, (sum, v) => sum + v);

  /// Average over days WITH data, so missing days don't lower it.
  double get average => hasData ? total / daysWithData : 0;

  double get best => hasData ? _recorded.reduce(math.max) : 0;

  int get daysGoalMet =>
      goal <= 0 ? 0 : _recorded.where((v) => v >= goal).length;
}