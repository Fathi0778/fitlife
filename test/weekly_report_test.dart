import 'package:fitlife/models/weekly_report.dart';
import 'package:flutter_test/flutter_test.dart';

// A response in the same shape the FitLife API returns.
final sample = <String, dynamic>{
  'weekStart': '2026-11-30',
  'weekEnd': '2026-12-06',
  'goals': {
    'dailySteps': 10000,
    'dailyCalories': 500,
    'dailyWaterMl': 3000,
    'dailySleepHours': 8,
    'weeklyWorkoutMinutes': 30,
  },
  'daysLogged': 1,
  'summary': {
    'steps': {'total': 3000, 'dailyAverage': 3000, 'daysGoalMet': 0},
    'calories': {'total': 1100, 'dailyAverage': 1100, 'daysGoalMet': 1},
    'water': {'dailyAverageMl': 500, 'daysGoalMet': 0},
    'sleep': {'averageHours': null, 'nightsLogged': 0, 'nightsGoalMet': 0},
    'workouts': {
      'count': 3,
      'totalMinutes': 55,
      'goalMinutes': 30,
      'goalPercent': 100,
    },
    'latestBmi': {'bmi': 22.6, 'category': 'healthy', 'dateKey': '2026-11-30'},
  },
  'days': [
    {
      'dateKey': '2026-12-01',
      'steps': 3000,
      'calories': 1100,
      'waterMl': 500,
      'sleepHours': null,
      'workoutMinutes': 55,
      'workoutCount': 3,
    },
    {
      'dateKey': '2026-12-02',
      'steps': null,
      'calories': null,
      'waterMl': null,
      'sleepHours': null,
      'workoutMinutes': 0,
      'workoutCount': 0,
    },
  ],
};

void main() {
  test('weekly report is read from the API response', () {
    final report = WeeklyReport.fromJson(sample);

    expect(report.weekStart, DateTime(2026, 11, 30));
    expect(report.goals.dailySteps, 10000);
    expect(report.daysLogged, 1);
    expect(report.caloriesTotal, 1100);
    expect(report.waterAverageMl, 500);
    expect(report.sleepAverageHours, isNull);
    expect(report.workoutMinutes, 55);
    expect(report.workoutGoalPercent, 100);
    expect(report.latestBmi, 22.6);
    expect(report.latestBmiCategory, 'healthy');
  });

  test('days keep the difference between "no data" and zero', () {
    final report = WeeklyReport.fromJson(sample);

    expect(report.days.length, 2);
    expect(report.days.first.hasData, isTrue);
    expect(report.days.last.hasData, isFalse);
    expect(report.days.last.steps, isNull);
    expect(report.days.last.workoutMinutes, 0);
  });

  test('missing parts of the response use safe defaults', () {
    final report = WeeklyReport.fromJson({
      'weekStart': '2026-11-30',
      'weekEnd': '2026-12-06',
    });

    expect(report.daysLogged, 0);
    expect(report.stepsAverage, isNull);
    expect(report.latestBmi, isNull);
    expect(report.days, isEmpty);
    expect(report.goals.dailySteps, 8000);
  });
}
