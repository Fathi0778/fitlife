import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/utils/date_filter.dart';
import '../core/utils/date_keys.dart';
import '../core/utils/formatters.dart';
import '../models/activity_model.dart';
import '../models/bmi_model.dart';
import '../models/health_record_summary.dart';
import '../models/sleep_model.dart';
import '../models/water_model.dart';
import '../models/workout_model.dart';
import '../repositories/health_repository.dart';

/// Combines all five record types into one searchable, filterable timeline.
class HistoryViewModel extends ChangeNotifier {
  HistoryViewModel({required String uid, HealthRepository? repository})
      : _uid = uid,
        _repository = repository ?? HealthRepository() {
    _subscriptions.addAll([
      _repository.watchActivities(uid).listen((records) {
        _activities = records;
        _markLoaded(HealthRecordType.activity);
      }, onError: _onError),
      _repository.watchWorkouts(uid).listen((records) {
        _workouts = records;
        _markLoaded(HealthRecordType.workout);
      }, onError: _onError),
      _repository.watchWater(uid).listen((records) {
        _water = records;
        _markLoaded(HealthRecordType.water);
      }, onError: _onError),
      _repository.watchSleep(uid).listen((records) {
        _sleep = records;
        _markLoaded(HealthRecordType.sleep);
      }, onError: _onError),
      _repository.watchBmi(uid).listen((records) {
        _bmi = records;
        _markLoaded(HealthRecordType.bmi);
      }, onError: _onError),
    ]);
  }

  final String _uid;
  final HealthRepository _repository;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  List<ActivityModel> _activities = [];
  List<WorkoutModel> _workouts = [];
  List<WaterModel> _water = [];
  List<SleepModel> _sleep = [];
  List<BmiModel> _bmi = [];

  final Set<HealthRecordType> _loadedTypes = {};
  String? _errorMessage;
  List<HealthRecordSummary>? _cache;

  HealthRecordType? _category;
  DateFilter _filter = DateFilter.all;
  DateTimeRange? _customRange;
  DateTime? _searchDate;
  String _query = '';

  bool get isLoaded =>
      _loadedTypes.length == HealthRecordType.values.length ||
      _errorMessage != null;
  String? get errorMessage => _errorMessage;
  HealthRecordType? get category => _category;
  DateFilter get filter => _filter;
  DateTimeRange? get customRange => _customRange;
  DateTime? get searchDate => _searchDate;
  String get query => _query;
  bool get hasActiveFilter =>
      _category != null ||
      _filter != DateFilter.all ||
      _searchDate != null ||
      _query.isNotEmpty;

  void _markLoaded(HealthRecordType type) {
    _loadedTypes.add(type);
    _cache = null; // rebuild the combined list
    notifyListeners();
  }

  void _onError(Object _) {
    _errorMessage = 'Some records could not be loaded.';
    notifyListeners();
  }

  // ---------- Combined timeline ----------

  /// Every record, newest first.
  List<HealthRecordSummary> get allRecords => _cache ??= _buildAll();

  List<HealthRecordSummary> _buildAll() {
    final items = <HealthRecordSummary>[
      for (final a in _activities)
        HealthRecordSummary(
          type: HealthRecordType.activity,
          id: a.id,
          title: 'Daily activity',
          detail: '${Formatters.number(a.steps)} steps · '
              '${Formatters.number(a.calories)} kcal',
          date: a.date,
          hasTime: false,
          isPending: a.isPending,
          source: a,
        ),
      for (final w in _workouts)
        HealthRecordSummary(
          type: HealthRecordType.workout,
          id: w.id,
          title: w.type.label,
          detail: '${Formatters.duration(w.durationMinutes)} · '
              '${w.intensity.label} intensity'
              '${w.calories == null ? '' : ' · ${w.calories} kcal'}',
          // The workout's day, ordered by when it was added.
          date: DateTime(w.date.year, w.date.month, w.date.day,
              w.createdAt.hour, w.createdAt.minute),
          hasTime: false,
          isPending: w.isPending,
          source: w,
        ),
      for (final r in _water)
        HealthRecordSummary(
          type: HealthRecordType.water,
          id: r.id,
          title: 'Water',
          detail: '${Formatters.number(r.amountMl)} ml',
          date: r.consumedAt,
          isPending: r.isPending,
          source: r,
        ),
      for (final s in _sleep)
        HealthRecordSummary(
          type: HealthRecordType.sleep,
          id: s.id,
          title: 'Sleep',
          detail: '${Formatters.duration(s.durationMinutes)} · '
              '${Formatters.time(s.bedtime)} → ${Formatters.time(s.wakeTime)} · '
              '${s.quality.label}',
          date: s.wakeTime,
          hasTime: false,
          isPending: s.isPending,
          source: s,
        ),
      for (final b in _bmi)
        HealthRecordSummary(
          type: HealthRecordType.bmi,
          id: b.id,
          title: 'BMI ${b.bmi.toStringAsFixed(1)}',
          detail: '${b.category.label} · ${_trim(b.heightCm)} cm · '
              '${_trim(b.weightKg)} kg',
          date: b.measuredAt,
          isPending: b.isPending,
          source: b,
        ),
    ];
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  static String _trim(double value) =>
      value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);

  /// Records after applying the text search, category, date filter or
  /// date search.
  List<HealthRecordSummary> get records => applyFilters(
        allRecords,
        category: _category,
        filter: _filter,
        customRange: _customRange,
        searchDate: _searchDate,
        query: _query,
      );

  /// Pure filtering logic, kept static so it can be unit tested.
  static List<HealthRecordSummary> applyFilters(
    List<HealthRecordSummary> records, {
    HealthRecordType? category,
    DateFilter filter = DateFilter.all,
    DateTimeRange? customRange,
    DateTime? searchDate,
    String query = '',
  }) {
    return records.where((record) {
      if (category != null && record.type != category) return false;
      if (!matchesQuery(record, query)) return false;
      if (searchDate != null) return DateKeys.isSameDay(record.date, searchDate);
      return isWithinFilter(record.date, filter, customRange);
    }).toList();
  }

  /// True when every word of [query] appears in the record's type, title,
  /// details or notes (case-insensitive). Numbers match with or without
  /// thousands separators, so "1500" finds "1,500 ml".
  static bool matchesQuery(HealthRecordSummary record, String query) {
    final words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return true;

    final text = '${record.type.label} ${record.title} ${record.detail} '
            '${_notesOf(record.source)}'
        .toLowerCase();
    final searchable = '$text ${text.replaceAll(',', '')}';
    return words.every(searchable.contains);
  }

  static String _notesOf(Object? source) => switch (source) {
        ActivityModel activity => activity.notes,
        WorkoutModel workout => workout.notes,
        SleepModel sleep => sleep.notes,
        _ => '',
      };

  /// Filtered records grouped by day, newest day first.
  List<(DateTime, List<HealthRecordSummary>)> get groupedRecords {
    final groups = <(DateTime, List<HealthRecordSummary>)>[];
    for (final record in records) {
      final day = DateKeys.startOfDay(record.date);
      if (groups.isEmpty || !DateKeys.isSameDay(groups.last.$1, day)) {
        groups.add((day, [record]));
      } else {
        groups.last.$2.add(record);
      }
    }
    return groups;
  }

  // ---------- Filters ----------

  void setCategory(HealthRecordType? category) {
    _category = category;
    notifyListeners();
  }

  void setFilter(DateFilter filter) {
    _filter = filter;
    _searchDate = null;
    notifyListeners();
  }

  void setCustomRange(DateTimeRange range) {
    _customRange = range;
    _filter = DateFilter.custom;
    _searchDate = null;
    notifyListeners();
  }

  void setSearchDate(DateTime? date) {
    _searchDate = date;
    notifyListeners();
  }

  void setQuery(String query) {
    final trimmed = query.trim();
    if (trimmed == _query) return;
    _query = trimmed;
    notifyListeners();
  }

  // ---------- Edit / delete ----------

  void updateWater(WaterModel original,
      {required int amountMl, required TimeOfDay time}) {
    final day = original.date;
    _repository.saveWater(
      _uid,
      WaterModel(
        id: original.id,
        consumedAt:
            DateTime(day.year, day.month, day.day, time.hour, time.minute),
        amountMl: amountMl,
      ),
    );
  }

  void delete(HealthRecordSummary record) {
    switch (record.type) {
      case HealthRecordType.activity:
        _repository.deleteActivity(_uid, record.id);
      case HealthRecordType.workout:
        _repository.deleteWorkout(_uid, record.id);
      case HealthRecordType.water:
        _repository.deleteWater(_uid, record.id);
      case HealthRecordType.sleep:
        _repository.deleteSleep(_uid, record.id);
      case HealthRecordType.bmi:
        _repository.deleteBmi(_uid, record.id);
    }
  }

  /// Saves the original record again (used by Undo).
  void restore(HealthRecordSummary record) {
    switch (record.source) {
      case ActivityModel activity:
        _repository.saveActivity(_uid, activity);
      case WorkoutModel workout:
        _repository.saveWorkout(_uid, workout);
      case WaterModel water:
        _repository.saveWater(_uid, water);
      case SleepModel sleep:
        _repository.saveSleep(_uid, sleep);
      case BmiModel bmi:
        _repository.saveBmi(_uid, bmi);
    }
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}