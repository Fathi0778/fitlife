import 'package:material_ui/material_ui.dart';
import 'date_keys.dart';

/// Quick date filters used on record lists.
enum DateFilter {
  all,
  today,
  week,
  month,
  custom;

  String get label => switch (this) {
        DateFilter.all => 'All',
        DateFilter.today => 'Today',
        DateFilter.week => 'This week',
        DateFilter.month => 'This month',
        DateFilter.custom => 'Custom',
      };
}

/// True if [date] falls inside the selected filter.
bool isWithinFilter(DateTime date, DateFilter filter, DateTimeRange? customRange) {
  final day = DateKeys.startOfDay(date);
  final today = DateKeys.today();

  switch (filter) {
    case DateFilter.all:
      return true;
    case DateFilter.today:
      return DateKeys.isSameDay(day, today);
    case DateFilter.week:
      return !day.isBefore(DateKeys.startOfWeek(today)) && !day.isAfter(today);
    case DateFilter.month:
      return !day.isBefore(DateKeys.startOfMonth(today)) && !day.isAfter(today);
    case DateFilter.custom:
      if (customRange == null) return true;
      return !day.isBefore(DateKeys.startOfDay(customRange.start)) &&
          !day.isAfter(DateKeys.startOfDay(customRange.end));
  }
}