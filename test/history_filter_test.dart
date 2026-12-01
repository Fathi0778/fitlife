import 'package:fitlife/core/utils/date_filter.dart';
import 'package:fitlife/core/utils/date_keys.dart';
import 'package:fitlife/models/health_record_summary.dart';
import 'package:fitlife/viewmodels/history_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

HealthRecordSummary _record(HealthRecordType type, DateTime date) =>
    HealthRecordSummary(
      type: type,
      id: '${type.name}-$date',
      title: type.label,
      detail: '',
      date: date,
    );

void main() {
  final today = DateKeys.today();
  final lastYear = DateTime(today.year - 1, 1, 15);

  final records = [
    _record(HealthRecordType.water, today),
    _record(HealthRecordType.sleep, today),
    _record(HealthRecordType.water, lastYear),
  ];

  test('category filter shows only that type', () {
    final result = HistoryViewModel.applyFilters(records,
        category: HealthRecordType.water);
    expect(result.length, 2);
    expect(result.every((r) => r.type == HealthRecordType.water), isTrue);
  });

  test('"Today" filter hides older records', () {
    final result =
        HistoryViewModel.applyFilters(records, filter: DateFilter.today);
    expect(result.length, 2);
  });

  test('category and date filters work together', () {
    final result = HistoryViewModel.applyFilters(records,
        category: HealthRecordType.water, filter: DateFilter.today);
    expect(result.length, 1);
  });

  test('date search finds records on that exact day', () {
    final result =
        HistoryViewModel.applyFilters(records, searchDate: lastYear);
    expect(result.length, 1);
    expect(result.first.date, lastYear);
  });
}