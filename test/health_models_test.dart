import 'package:fitlife/core/utils/date_keys.dart';
import 'package:fitlife/models/activity_model.dart';
import 'package:fitlife/models/bmi_model.dart';
import 'package:fitlife/models/sleep_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateKeys', () {
    test('formats a date as yyyy-MM-dd', () {
      expect(DateKeys.of(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('week starts on Monday', () {
      // 28 November 2026 is a Saturday.
      expect(DateKeys.startOfWeek(DateTime(2026, 11, 28)),
          DateTime(2026, 11, 23));
    });
  });

  group('ActivityModel', () {
    test('uses the date as the document ID (one record per day)', () {
      final activity = ActivityModel.create(
          date: DateTime(2026, 11, 28, 15, 30), steps: 6000, calories: 250);
      expect(activity.id, '2026-11-28');
    });
  });

  group('SleepModel duration', () {
    test('handles sleep that continues past midnight', () {
      final sleep = SleepModel.create(
        wakeDate: DateTime(2026, 11, 28),
        bedHour: 23,
        bedMinute: 0,
        wakeHour: 7,
        wakeMinute: 0,
        quality: SleepQuality.good,
      );
      expect(sleep.durationMinutes, 8 * 60);
      expect(sleep.bedtime.day, 27);
    });

    test('handles sleep that starts after midnight', () {
      final sleep = SleepModel.create(
        wakeDate: DateTime(2026, 11, 28),
        bedHour: 1,
        bedMinute: 30,
        wakeHour: 8,
        wakeMinute: 0,
        quality: SleepQuality.fair,
      );
      expect(sleep.durationMinutes, 6 * 60 + 30);
    });
  });

  group('BMI', () {
    test('calculates BMI with the standard formula', () {
      expect(BmiModel.calculate(175, 70), 22.9);
    });

    test('assigns the correct category', () {
      expect(BmiModel.categoryFor(18.4), BmiCategory.underweight);
      expect(BmiModel.categoryFor(22.9), BmiCategory.healthy);
      expect(BmiModel.categoryFor(25.0), BmiCategory.overweight);
      expect(BmiModel.categoryFor(30.0), BmiCategory.obese);
    });
  });
}