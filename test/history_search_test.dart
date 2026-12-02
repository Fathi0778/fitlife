import 'package:fitlife/models/health_record_summary.dart';
import 'package:fitlife/models/workout_model.dart';
import 'package:fitlife/viewmodels/history_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day = DateTime(2026, 12, 1);

  final water = HealthRecordSummary(
    type: HealthRecordType.water,
    id: 'w1',
    title: 'Water',
    detail: '1,500 ml',
    date: day,
  );
  final running = HealthRecordSummary(
    type: HealthRecordType.workout,
    id: 'r1',
    title: 'Running',
    detail: '30 min · Moderate intensity',
    date: day,
    source: WorkoutModel(
      id: 'r1',
      date: day,
      type: WorkoutType.running,
      durationMinutes: 30,
      intensity: WorkoutIntensity.moderate,
      createdAt: day,
      notes: 'Park loop with friends',
    ),
  );
  final records = [water, running];

  test('empty search shows every record', () {
    expect(HistoryViewModel.applyFilters(records, query: '   ').length, 2);
  });

  test('search is case-insensitive and matches titles', () {
    final result = HistoryViewModel.applyFilters(records, query: 'RUNNING');
    expect(result, [running]);
  });

  test('numbers match with or without thousands separators', () {
    expect(HistoryViewModel.applyFilters(records, query: '1500'), [water]);
    expect(HistoryViewModel.applyFilters(records, query: '1,500'), [water]);
  });

  test('search includes notes and needs every word to match', () {
    expect(HistoryViewModel.applyFilters(records, query: 'park friends'),
        [running]);
    expect(HistoryViewModel.applyFilters(records, query: 'park water'),
        isEmpty);
  });

  test('search works together with the category filter', () {
    final result = HistoryViewModel.applyFilters(records,
        query: 'ml', category: HealthRecordType.workout);
    expect(result, isEmpty);
  });
}
