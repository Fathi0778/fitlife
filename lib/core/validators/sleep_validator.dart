import '../../models/sleep_model.dart';

/// Checks that a sleep session is realistic before it is saved.
class SleepValidator {
  SleepValidator._();

  static const int minMinutes = 60; // 1 hour
  static const int maxMinutes = 16 * 60; // 16 hours

  /// Returns an error message, or null if the times are valid.
  /// [now] can be passed in for testing; it defaults to the current time.
  static String? validate({
    required DateTime wakeDate,
    required int bedHour,
    required int bedMinute,
    required int wakeHour,
    required int wakeMinute,
    DateTime? now,
  }) {
    final sleep = SleepModel.create(
      wakeDate: wakeDate,
      bedHour: bedHour,
      bedMinute: bedMinute,
      wakeHour: wakeHour,
      wakeMinute: wakeMinute,
      quality: SleepQuality.good,
    );

    if (sleep.wakeTime.isAfter(now ?? DateTime.now())) {
      return 'The wake-up time cannot be in the future.';
    }
    if (sleep.durationMinutes < minMinutes) {
      return 'Sleep must be at least 1 hour. Please check your times.';
    }
    if (sleep.durationMinutes > maxMinutes) {
      return 'Sleep cannot be longer than 16 hours. Please check your times.';
    }
    return null;
  }
}