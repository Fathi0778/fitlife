import 'goal_model.dart';

int? _int(Object? value) => value is num ? value.toInt() : null;

double? _double(Object? value) => value is num ? value.toDouble() : null;

Map<String, dynamic> _map(Object? value) =>
    value is Map<String, dynamic> ? value : const <String, dynamic>{};

/// One day in the weekly report. A null value means nothing was logged.
class WeeklyReportDay {
  final DateTime date;
  final int? steps;
  final int? calories;
  final int? waterMl;
  final double? sleepHours;
  final int workoutMinutes;
  final int workoutCount;

  const WeeklyReportDay({
    required this.date,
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

  factory WeeklyReportDay.fromJson(Map<String, dynamic> json) {
    return WeeklyReportDay(
      date: DateTime.parse(json['dateKey'] as String),
      steps: _int(json['steps']),
      calories: _int(json['calories']),
      waterMl: _int(json['waterMl']),
      sleepHours: _double(json['sleepHours']),
      workoutMinutes: _int(json['workoutMinutes']) ?? 0,
      workoutCount: _int(json['workoutCount']) ?? 0,
    );
  }
}

/// The Monday-to-Sunday summary returned by GET /api/reports/weekly.
class WeeklyReport {
  final DateTime weekStart;
  final DateTime weekEnd;
  final GoalModel goals;
  final int daysLogged;

  final int stepsTotal;
  final int? stepsAverage;
  final int stepsDaysGoalMet;

  final int caloriesTotal;
  final int? caloriesAverage;
  final int caloriesDaysGoalMet;

  final int? waterAverageMl;
  final int waterDaysGoalMet;

  final double? sleepAverageHours;
  final int sleepNightsLogged;
  final int sleepNightsGoalMet;

  final int workoutCount;
  final int workoutMinutes;
  final int workoutGoalMinutes;
  final int workoutGoalPercent;

  final double? latestBmi;
  final String? latestBmiCategory;

  final List<WeeklyReportDay> days;

  const WeeklyReport({
    required this.weekStart,
    required this.weekEnd,
    required this.goals,
    required this.daysLogged,
    required this.stepsTotal,
    required this.stepsAverage,
    required this.stepsDaysGoalMet,
    required this.caloriesTotal,
    required this.caloriesAverage,
    required this.caloriesDaysGoalMet,
    required this.waterAverageMl,
    required this.waterDaysGoalMet,
    required this.sleepAverageHours,
    required this.sleepNightsLogged,
    required this.sleepNightsGoalMet,
    required this.workoutCount,
    required this.workoutMinutes,
    required this.workoutGoalMinutes,
    required this.workoutGoalPercent,
    required this.latestBmi,
    required this.latestBmiCategory,
    required this.days,
  });

  factory WeeklyReport.fromJson(Map<String, dynamic> json) {
    final summary = _map(json['summary']);
    final steps = _map(summary['steps']);
    final calories = _map(summary['calories']);
    final water = _map(summary['water']);
    final sleep = _map(summary['sleep']);
    final workouts = _map(summary['workouts']);
    final bmi = summary['latestBmi'] is Map<String, dynamic>
        ? summary['latestBmi'] as Map<String, dynamic>
        : null;
    final goals = GoalModel.fromMap(_map(json['goals']));

    return WeeklyReport(
      weekStart: DateTime.parse(json['weekStart'] as String),
      weekEnd: DateTime.parse(json['weekEnd'] as String),
      goals: goals,
      daysLogged: _int(json['daysLogged']) ?? 0,
      stepsTotal: _int(steps['total']) ?? 0,
      stepsAverage: _int(steps['dailyAverage']),
      stepsDaysGoalMet: _int(steps['daysGoalMet']) ?? 0,
      caloriesTotal: _int(calories['total']) ?? 0,
      caloriesAverage: _int(calories['dailyAverage']),
      caloriesDaysGoalMet: _int(calories['daysGoalMet']) ?? 0,
      waterAverageMl: _int(water['dailyAverageMl']),
      waterDaysGoalMet: _int(water['daysGoalMet']) ?? 0,
      sleepAverageHours: _double(sleep['averageHours']),
      sleepNightsLogged: _int(sleep['nightsLogged']) ?? 0,
      sleepNightsGoalMet: _int(sleep['nightsGoalMet']) ?? 0,
      workoutCount: _int(workouts['count']) ?? 0,
      workoutMinutes: _int(workouts['totalMinutes']) ?? 0,
      workoutGoalMinutes:
          _int(workouts['goalMinutes']) ?? goals.weeklyWorkoutMinutes,
      workoutGoalPercent: _int(workouts['goalPercent']) ?? 0,
      latestBmi: _double(bmi?['bmi']),
      latestBmiCategory: bmi?['category'] as String?,
      days: [
        for (final day in (json['days'] as List<dynamic>? ?? const []))
          if (day is Map<String, dynamic>) WeeklyReportDay.fromJson(day),
      ],
    );
  }
}
