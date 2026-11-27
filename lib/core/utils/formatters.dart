import 'package:intl/intl.dart';

/// Shared number formatting so values look the same on every screen.
class Formatters {
  Formatters._();

  static final NumberFormat _number = NumberFormat.decimalPattern();

  /// 8000 → "8,000"
  static String number(num value) => _number.format(value);

  /// 8.0 → "8", 7.5 → "7.5"
  static String hours(double value) {
    return value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);
  }
}