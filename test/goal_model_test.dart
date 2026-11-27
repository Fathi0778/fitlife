import 'package:fitlife/core/validators/validators.dart';
import 'package:fitlife/models/goal_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GoalModel', () {
    test('uses default values for missing fields', () {
      final goals = GoalModel.fromMap({'dailySteps': 10000});
      expect(goals.dailySteps, 10000);
      expect(goals.dailyWaterMl, GoalModel.defaults.dailyWaterMl);
    });

    test('keeps the same values after toMap and fromMap', () {
      const original = GoalModel(
        dailySteps: 9000,
        dailyCalories: 600,
        dailyWaterMl: 2500,
        dailySleepHours: 7.5,
        weeklyWorkoutMinutes: 200,
      );
      final copy = GoalModel.fromMap(original.toMap());
      expect(copy.dailySleepHours, 7.5);
      expect(copy.weeklyWorkoutMinutes, 200);
    });
  });

  group('Number validators', () {
    test('rejects negative values', () {
      expect(Validators.wholeNumber('-5', field: 'steps', min: 1000, max: 50000),
          isNotNull);
    });
    test('rejects text that is not a number', () {
      expect(Validators.wholeNumber('abc', field: 'steps', min: 1000, max: 50000),
          isNotNull);
    });
    test('accepts a decimal sleep goal', () {
      expect(Validators.decimalNumber('7.5', field: 'sleep', min: 4, max: 12),
          isNull);
    });
  });
}