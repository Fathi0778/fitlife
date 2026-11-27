import 'package:intl/intl.dart';

/// Helpers for working with calendar days.
/// Records store a "dateKey" such as 2026-11-28. This format sorts
/// alphabetically in date order, so Firestore can filter a date range on a
/// single field without needing extra indexes.
class DateKeys {
  DateKeys._();

  static final DateFormat _format = DateFormat('yyyy-MM-dd');

  static String of(DateTime date) => _format.format(date);

  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime today() => startOfDay(DateTime.now());

  static String todayKey() => of(DateTime.now());

  /// Weeks start on Monday.
  static DateTime startOfWeek(DateTime date) =>
      DateTime(date.year, date.month, date.day - (date.weekday - DateTime.monday));

  static DateTime startOfMonth(DateTime date) => DateTime(date.year, date.month);

  static bool isFuture(DateTime date) => startOfDay(date).isAfter(today());

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Every day from start to end (inclusive).
  static List<DateTime> daysBetween(DateTime start, DateTime end) {
    final days = <DateTime>[];
    var day = startOfDay(start);
    final last = startOfDay(end);
    while (!day.isAfter(last)) {
      days.add(day);
      day = DateTime(day.year, day.month, day.day + 1);
    }
    return days;
  }
}