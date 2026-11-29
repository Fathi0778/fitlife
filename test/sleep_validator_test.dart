import 'package:fitlife/core/validators/sleep_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final wakeDate = DateTime(2026, 11, 28);
  final now = DateTime(2026, 11, 28, 20, 0); // fixed "now" for testing

  String? check(int bedH, int bedM, int wakeH, int wakeM) =>
      SleepValidator.validate(
        wakeDate: wakeDate,
        bedHour: bedH,
        bedMinute: bedM,
        wakeHour: wakeH,
        wakeMinute: wakeM,
        now: now,
      );

  test('accepts a normal overnight sleep', () {
    expect(check(23, 0, 7, 0), isNull);
  });

  test('rejects sleep shorter than 1 hour', () {
    expect(check(6, 30, 7, 0), isNotNull);
  });

  test('rejects sleep longer than 16 hours', () {
    expect(check(10, 0, 7, 0), isNotNull); // 21 hours
  });

  test('rejects the same bedtime and wake-up time (24 hours)', () {
    expect(check(7, 0, 7, 0), isNotNull);
  });

  test('rejects a wake-up time in the future', () {
    expect(check(14, 0, 21, 0), isNotNull); // wakes at 21:00, now is 20:00
  });
}