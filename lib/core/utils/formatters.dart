import 'package:intl/intl.dart';

/// Shared formatting so values look the same on every screen.
class Formatters {
  Formatters._();

  static final NumberFormat _number = NumberFormat.decimalPattern();

  /// 8000 → "8,000"
  static String number(num value) => _number.format(value);

  /// 8.0 → "8", 7.5 → "7.5"
  static String hours(double value) {
    return value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);
  }

  /// 45 → "45 min", 120 → "2 h", 135 → "2 h 15 min"
  static String duration(int minutes) {
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0 ? '$hours h' : '$hours h $rest min';
  }

  /// 19:30 → "7:30 PM"
  static String time(DateTime value) => DateFormat.jm().format(value);

  /// "28 Nov"
  static String shortDate(DateTime value) => DateFormat('d MMM').format(value);

  /// "Fathima Samha" → "FS"
  static String initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}