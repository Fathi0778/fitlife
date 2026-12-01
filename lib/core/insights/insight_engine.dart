import '../../models/goal_model.dart';
import '../../models/insight.dart';
import '../utils/formatters.dart';

/// The totals for one calendar day. A null value means nothing was logged.
class DayData {
  final DateTime day;
  final int? steps;
  final int? calories;
  final int? waterMl;
  final double? sleepHours;
  final int workoutMinutes;
  final int workoutCount;

  const DayData({
    required this.day,
    this.steps,
    this.calories,
    this.waterMl,
    this.sleepHours,
    this.workoutMinutes = 0,
    this.workoutCount = 0,
  });

  bool get hasData =>
      steps != null ||
      calories != null ||
      waterMl != null ||
      sleepHours != null ||
      workoutCount > 0;
}

/// Everything the engine needs. [days] holds 14 days, oldest first,
/// so the last item is today.
class InsightInput {
  final List<DayData> days;
  final GoalModel goals;
  final DateTime now;
  final int calendarWeekWorkoutMinutes;

  const InsightInput({
    required this.days,
    required this.goals,
    required this.now,
    required this.calendarWeekWorkoutMinutes,
  });
}

/// Rule-based insight generator. It is pure Dart (no Firebase, no Flutter),
/// so every rule can be unit tested with fixed data and a fixed "now".
/// Messages describe the user's own data and goals only; they never give
/// medical advice.
class InsightEngine {
  InsightEngine._();

  /// A trend is reported when the 7-day average changes by at least 10%.
  static const double trendThreshold = 0.10;

  /// Each 7-day window needs this many logged days before comparing.
  static const int minDaysForTrend = 3;

  /// Consecutive days needed before a streak is celebrated.
  static const int minStreak = 3;

  static List<Insight> generate(InsightInput input) {
    final days = input.days;
    final daysWithData = days.where((d) => d.hasData).length;

    if (days.isEmpty || daysWithData == 0) {
      return const [
        Insight(
          id: 'no-data',
          type: InsightType.info,
          category: InsightCategory.consistency,
          title: 'Start tracking to see insights',
          message: 'Log your steps, water, sleep or a workout and FitLife '
              'will show personal tips and trends here.',
          basis: 'No records yet',
          priority: 0,
        ),
      ];
    }

    final insights = <Insight>[
      ..._todayInsights(input),
      ..._weeklyWorkoutInsights(input),
      ..._trendInsights(days),
      ..._workoutCountInsights(days),
      ..._streakInsights(days, input.goals),
    ];

    if (daysWithData < minDaysForTrend) {
      insights.add(Insight(
        id: 'building',
        type: InsightType.info,
        category: InsightCategory.consistency,
        title: 'Building your insights',
        message: 'You have logged $daysWithData '
            '${daysWithData == 1 ? 'day' : 'days'} so far. Keep tracking for '
            'a few more days to unlock weekly trends.',
        basis: 'Last 14 days',
        priority: 10,
      ));
    }

    insights.sort((a, b) => b.priority.compareTo(a.priority));
    return insights;
  }

  // ---------- Today ----------

  static List<Insight> _todayInsights(InsightInput input) {
    final today = input.days.last;
    final goals = input.goals;
    final result = <Insight>[];

    final stepsMet = (today.steps ?? 0) >= goals.dailySteps;
    final caloriesMet = (today.calories ?? 0) >= goals.dailyCalories;
    final waterMet = (today.waterMl ?? 0) >= goals.dailyWaterMl;
    final sleepMet = (today.sleepHours ?? 0) >= goals.dailySleepHours;

    if (stepsMet && caloriesMet && waterMet && sleepMet) {
      result.add(const Insight(
        id: 'all-goals',
        type: InsightType.achievement,
        category: InsightCategory.goals,
        title: 'All daily goals reached!',
        message: 'You hit your steps, calories, water and sleep goals today. '
            'Great work!',
        basis: 'Today',
        priority: 100,
      ));
    } else {
      if (stepsMet) {
        result.add(Insight(
          id: 'steps-goal',
          type: InsightType.achievement,
          category: InsightCategory.steps,
          title: 'Step goal reached',
          message: 'You walked ${Formatters.number(today.steps ?? 0)} steps today, '
              'reaching your goal of ${Formatters.number(goals.dailySteps)}.',
          basis: 'Today',
          priority: 80,
        ));
      }
      if (waterMet) {
        result.add(Insight(
          id: 'water-goal',
          type: InsightType.achievement,
          category: InsightCategory.water,
          title: 'Water goal reached',
          message: 'You drank ${Formatters.number(today.waterMl ?? 0)} ml today. '
              'Nice job staying hydrated.',
          basis: 'Today',
          priority: 80,
        ));
      }
      if (sleepMet) {
        result.add(Insight(
          id: 'sleep-goal',
          type: InsightType.achievement,
          category: InsightCategory.sleep,
          title: 'Sleep goal reached',
          message: 'You slept ${Formatters.hours(today.sleepHours ?? 0)} h last '
              'night, meeting your ${Formatters.hours(goals.dailySleepHours)} h '
              'goal.',
          basis: 'Today',
          priority: 80,
        ));
      }
      if (caloriesMet) {
        result.add(Insight(
          id: 'calories-goal',
          type: InsightType.achievement,
          category: InsightCategory.goals,
          title: 'Calorie goal reached',
          message: 'You burned ${Formatters.number(today.calories ?? 0)} kcal '
              'today through activity and workouts.',
          basis: 'Today',
          priority: 80,
        ));
      }
    }

    // Water reminder from 2 PM if less than half the goal is logged.
    final water = today.waterMl ?? 0;
    if (input.now.hour >= 14 && water < goals.dailyWaterMl / 2) {
      result.add(Insight(
        id: 'water-low',
        type: InsightType.suggestion,
        category: InsightCategory.water,
        title: 'Time for some water',
        message: 'You have logged ${Formatters.number(water)} ml of your '
            '${Formatters.number(goals.dailyWaterMl)} ml goal. Try having a '
            'glass of water now.',
        basis: 'Today',
        priority: 90,
      ));
    }

    // Step reminder from 6 PM if less than half the goal is logged.
    final steps = today.steps ?? 0;
    if (input.now.hour >= 18 && steps < goals.dailySteps / 2) {
      result.add(Insight(
        id: 'steps-low',
        type: InsightType.suggestion,
        category: InsightCategory.steps,
        title: 'A short walk could help',
        message: 'You are at ${Formatters.number(steps)} of '
            '${Formatters.number(goals.dailySteps)} steps. A 15-minute walk '
            'this evening would get you closer.',
        basis: 'Today',
        priority: 70,
      ));
    }

    // Short sleep (more than 1 hour under the goal).
    final sleep = today.sleepHours;
    if (sleep != null && sleep < goals.dailySleepHours - 1) {
      result.add(Insight(
        id: 'sleep-low',
        type: InsightType.suggestion,
        category: InsightCategory.sleep,
        title: 'Shorter night than usual',
        message: 'You slept ${Formatters.hours(sleep)} h, below your '
            '${Formatters.hours(goals.dailySleepHours)} h goal. An earlier '
            'bedtime tonight could help you catch up.',
        basis: 'Last night',
        priority: 75,
      ));
    }

    return result;
  }

  // ---------- Weekly workout goal (calendar week) ----------

  static List<Insight> _weeklyWorkoutInsights(InsightInput input) {
    final goal = input.goals.weeklyWorkoutMinutes;
    final done = input.calendarWeekWorkoutMinutes;
    if (goal <= 0) return const [];

    if (done >= goal) {
      return [
        Insight(
          id: 'workout-goal',
          type: InsightType.achievement,
          category: InsightCategory.workout,
          title: 'Weekly workout goal reached',
          message: 'You have done ${Formatters.duration(done)} of exercise '
              'this week, reaching your ${Formatters.duration(goal)} goal.',
          basis: 'This week',
          priority: 85,
        ),
      ];
    }

    // Days left in the week, including today (weeks start on Monday).
    final daysLeft = DateTime.sunday - input.now.weekday + 1;
    final remaining = goal - done;
    final perDay = (remaining / daysLeft).ceil();
    return [
      Insight(
        id: 'workout-remaining',
        type: InsightType.suggestion,
        category: InsightCategory.workout,
        title: '${Formatters.duration(remaining)} to your weekly goal',
        message: 'You have ${Formatters.duration(done)} of '
            '${Formatters.duration(goal)} so far. About '
            '${Formatters.duration(perDay)} a day over the next $daysLeft '
            '${daysLeft == 1 ? 'day' : 'days'} would get you there.',
        basis: 'This week',
        priority: 60,
      ),
    ];
  }

  // ---------- Trends (last 7 days vs the 7 days before) ----------

  static List<Insight> _trendInsights(List<DayData> days) {
    if (days.length < 14) return const [];
    final previous = days.sublist(days.length - 14, days.length - 7);
    final current = days.sublist(days.length - 7);
    final result = <Insight>[];

    void compare({
      required String key,
      required String label,
      required InsightCategory category,
      required num? Function(DayData) value,
      required String Function(double) format,
    }) {
      final before = _average(previous, value);
      final after = _average(current, value);
      if (before == null || after == null || before == 0) return;

      final change = (after - before) / before;
      if (change.abs() < trendThreshold) return;

      final percent = (change.abs() * 100).round();
      final up = change > 0;
      result.add(Insight(
        id: '$key-${up ? 'up' : 'down'}',
        type: InsightType.trend,
        category: category,
        title: '$label ${up ? 'up' : 'down'} $percent%',
        message: 'Your daily average was ${format(after)} over the last 7 '
            'days, compared with ${format(before)} the week before.',
        basis: 'Last 7 days vs previous 7',
        priority: up ? 50 : 55,
      ));
    }

    compare(
      key: 'steps',
      label: 'Steps',
      category: InsightCategory.steps,
      value: (d) => d.steps,
      format: (v) => '${Formatters.number(v.round())} steps',
    );
    compare(
      key: 'water',
      label: 'Water',
      category: InsightCategory.water,
      value: (d) => d.waterMl,
      format: (v) => '${Formatters.number(v.round())} ml',
    );
    compare(
      key: 'sleep',
      label: 'Sleep',
      category: InsightCategory.sleep,
      value: (d) => d.sleepHours,
      format: (v) => '${Formatters.hours((v * 10).round() / 10)} h',
    );

    return result;
  }

  /// Average over the days that have a value, or null if fewer than
  /// [minDaysForTrend] days were logged.
  static double? _average(
      List<DayData> days, num? Function(DayData) value) {
    final values = [
      for (final d in days)
        if (value(d) case final v?) v,
    ];
    if (values.length < minDaysForTrend) return null;
    return values.fold<num>(0, (sum, v) => sum + v) / values.length;
  }

  static List<Insight> _workoutCountInsights(List<DayData> days) {
    if (days.length < 14) return const [];
    final previous = days
        .sublist(days.length - 14, days.length - 7)
        .fold(0, (sum, d) => sum + d.workoutCount);
    final current =
        days.sublist(days.length - 7).fold(0, (sum, d) => sum + d.workoutCount);

    if (current > previous && current >= 2) {
      return [
        Insight(
          id: 'workouts-more',
          type: InsightType.trend,
          category: InsightCategory.workout,
          title: 'More active than last week',
          message: 'You logged $current workouts in the last 7 days, '
              'compared with $previous the week before.',
          basis: 'Last 7 days vs previous 7',
          priority: 50,
        ),
      ];
    }
    if (current < previous) {
      return [
        Insight(
          id: 'workouts-fewer',
          type: InsightType.trend,
          category: InsightCategory.workout,
          title: 'Fewer workouts this week',
          message: 'You logged $current '
              '${current == 1 ? 'workout' : 'workouts'} in the last 7 days, '
              'compared with $previous the week before. Even a short session '
              'counts.',
          basis: 'Last 7 days vs previous 7',
          priority: 55,
        ),
      ];
    }
    return const [];
  }

  // ---------- Streaks ----------

  static List<Insight> _streakInsights(List<DayData> days, GoalModel goals) {
    final result = <Insight>[];

    void check({
      required String key,
      required String label,
      required InsightCategory category,
      required bool Function(DayData) met,
    }) {
      final streak = _streak(days, met);
      if (streak < minStreak) return;
      result.add(Insight(
        id: '$key-streak',
        type: InsightType.achievement,
        category: category,
        title: '$streak-day $label streak',
        message: 'You have met your $label goal $streak days in a row. '
            'Keep it going!',
        basis: 'Last $streak days',
        priority: 65,
      ));
    }

    check(
      key: 'steps',
      label: 'step',
      category: InsightCategory.steps,
      met: (d) => (d.steps ?? 0) >= goals.dailySteps,
    );
    check(
      key: 'water',
      label: 'water',
      category: InsightCategory.water,
      met: (d) => (d.waterMl ?? 0) >= goals.dailyWaterMl,
    );
    check(
      key: 'sleep',
      label: 'sleep',
      category: InsightCategory.sleep,
      met: (d) => (d.sleepHours ?? 0) >= goals.dailySleepHours,
    );

    return result;
  }

  /// Consecutive days meeting the goal, counting back from today.
  /// If today is not met yet, counting starts from yesterday so the
  /// streak is not shown as broken in the middle of the day.
  static int _streak(List<DayData> days, bool Function(DayData) met) {
    var index = days.length - 1;
    if (index >= 0 && !met(days[index])) index--;
    var count = 0;
    while (index >= 0 && met(days[index])) {
      count++;
      index--;
    }
    return count;
  }
}