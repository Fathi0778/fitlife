import 'package:fitlife/core/utils/date_filter.dart';
import 'package:fitlife/core/utils/date_keys.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final today = DateKeys.today();

  test('"Today" only includes today', () {
    expect(isWithinFilter(today, DateFilter.today, null), isTrue);
    expect(
      isWithinFilter(today.subtract(const Duration(days: 1)), DateFilter.today, null),
      isFalse,
    );
  });

  test('"All" includes old records', () {
    expect(isWithinFilter(DateTime(2021, 1, 1), DateFilter.all, null), isTrue);
  });

  test('custom range includes both end dates', () {
    final range = DateTimeRange(
      start: DateTime(2026, 11, 1),
      end: DateTime(2026, 11, 10),
    );
    expect(isWithinFilter(DateTime(2026, 11, 1), DateFilter.custom, range), isTrue);
    expect(isWithinFilter(DateTime(2026, 11, 10), DateFilter.custom, range), isTrue);
    expect(isWithinFilter(DateTime(2026, 11, 11), DateFilter.custom, range), isFalse);
  });
}