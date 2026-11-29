import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/utils/date_filter.dart';
import '../core/utils/date_keys.dart';
import '../models/goal_model.dart';
import '../models/sleep_model.dart';
import '../repositories/goal_repository.dart';
import '../repositories/health_repository.dart';

/// One day in the weekly sleep chart (minutes is null when not recorded).
class SleepDay {
  final DateTime day;
  final int? minutes;

  const SleepDay(this.day, this.minutes);
}

/// Summary of the current week (Monday to today).
class SleepWeekSummary {
  final List<SleepDay> days;
  final int nightsLogged;
  final int averageMinutes;
  final SleepQuality? averageQuality;
  final int nightsMetTarget;

  const SleepWeekSummary({
    required this.days,
    required this.nightsLogged,
    required this.averageMinutes,
    required this.averageQuality,
    required this.nightsMetTarget,
  });
}

/// State and actions for the Sleep tracker screens.
class SleepViewModel extends ChangeNotifier {
  SleepViewModel({
    required String uid,
    HealthRepository? repository,
    GoalRepository? goalRepository,
  })  : _uid = uid,
        _repository = repository ?? HealthRepository(),
        _goalRepository = goalRepository ?? GoalRepository() {
    _subscriptions.addAll([
      _repository.watchSleep(uid).listen(
        (records) {
          _records = records;
          _isLoaded = true;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (Object _) {
          _isLoaded = true;
          _errorMessage = 'Could not load your sleep records.';
          notifyListeners();
        },
      ),
      _goalRepository.watchGoals(uid).listen((goals) {
        _goals = goals;
        notifyListeners();
      }),
    ]);
  }

  final String _uid;
  final HealthRepository _repository;
  final GoalRepository _goalRepository;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  List<SleepModel> _records = [];
  GoalModel _goals = GoalModel.defaults;
  bool _isLoaded = false;
  String? _errorMessage;

  DateFilter _filter = DateFilter.all;
  DateTimeRange? _customRange;
  DateTime? _searchDate;

  bool get isLoaded => _isLoaded;
  String? get errorMessage => _errorMessage;
  GoalModel get goals => _goals;
  DateFilter get filter => _filter;
  DateTimeRange? get customRange => _customRange;
  DateTime? get searchDate => _searchDate;
  bool get hasActiveFilter => _searchDate != null || _filter != DateFilter.all;

  int get targetMinutes => (_goals.dailySleepHours * 60).round();

  List<SleepModel> get records {
    final search = _searchDate;
    if (search != null) {
      return _records.where((r) => DateKeys.isSameDay(r.date, search)).toList();
    }
    return _records
        .where((r) => isWithinFilter(r.date, _filter, _customRange))
        .toList();
  }

  /// One record per night, identified by the wake-up date.
  SleepModel? recordFor(DateTime day) {
    final key = DateKeys.of(day);
    return _records.where((r) => r.id == key).firstOrNull;
  }

  /// The sleep that ended this morning.
  SleepModel? get lastNight => recordFor(DateTime.now());

  double progressFor(SleepModel record) {
    if (targetMinutes <= 0) return 0;
    return (record.durationMinutes / targetMinutes).clamp(0.0, 1.0).toDouble();
  }

  SleepWeekSummary get weekSummary {
    final today = DateKeys.today();
    final start = DateKeys.startOfWeek(today);
    final days = <SleepDay>[];
    final logged = <SleepModel>[];

    for (var i = 0; i < 7; i++) {
      final day = DateTime(start.year, start.month, start.day + i);
      final record = day.isAfter(today) ? null : recordFor(day);
      days.add(SleepDay(day, record?.durationMinutes));
      if (record != null) logged.add(record);
    }

    if (logged.isEmpty) {
      return SleepWeekSummary(
        days: days,
        nightsLogged: 0,
        averageMinutes: 0,
        averageQuality: null,
        nightsMetTarget: 0,
      );
    }

    final totalMinutes = logged.fold(0, (sum, r) => sum + r.durationMinutes);
    final averageScore =
        (logged.fold(0, (sum, r) => sum + r.quality.score) / logged.length)
            .round();

    return SleepWeekSummary(
      days: days,
      nightsLogged: logged.length,
      averageMinutes: (totalMinutes / logged.length).round(),
      averageQuality: SleepQuality.values[averageScore.clamp(1, 4) - 1],
      nightsMetTarget:
          logged.where((r) => r.durationMinutes >= targetMinutes).length,
    );
  }

  // ---------- Filters ----------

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

  // ---------- CRUD ----------

  /// Create or update. Saving on a night that already has a record updates
  /// it. If an edit changes the date, the old record is removed.
  void save({
    required DateTime wakeDate,
    required TimeOfDay bedtime,
    required TimeOfDay wakeTime,
    required SleepQuality quality,
    String notes = '',
    SleepModel? original,
  }) {
    final record = SleepModel.create(
      wakeDate: wakeDate,
      bedHour: bedtime.hour,
      bedMinute: bedtime.minute,
      wakeHour: wakeTime.hour,
      wakeMinute: wakeTime.minute,
      quality: quality,
      notes: notes,
    );
    _repository.saveSleep(_uid, record);
    if (original != null && original.id != record.id) {
      _repository.deleteSleep(_uid, original.id);
    }
  }

  void delete(SleepModel record) => _repository.deleteSleep(_uid, record.id);

  /// Used by the Undo button after a delete.
  void restore(SleepModel record) => _repository.saveSleep(_uid, record);

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}