import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/utils/date_keys.dart';
import '../models/goal_model.dart';
import '../models/water_model.dart';
import '../repositories/goal_repository.dart';
import '../repositories/health_repository.dart';

/// Total water for one day, used in the "Last 7 days" history.
class WaterDaySummary {
  final DateTime day;
  final int totalMl;
  final int count;

  const WaterDaySummary(this.day, this.totalMl, this.count);
}

/// State and actions for the Water tracker screen.
class WaterViewModel extends ChangeNotifier {
  WaterViewModel({
    required String uid,
    HealthRepository? repository,
    GoalRepository? goalRepository,
  })  : _uid = uid,
        _repository = repository ?? HealthRepository(),
        _goalRepository = goalRepository ?? GoalRepository() {
    _subscriptions.addAll([
      _repository.watchWater(uid).listen(
        (records) {
          _records = records;
          _isLoaded = true;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (Object _) {
          _isLoaded = true;
          _errorMessage = 'Could not load your water records.';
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

  List<WaterModel> _records = [];
  GoalModel _goals = GoalModel.defaults;
  bool _isLoaded = false;
  String? _errorMessage;
  DateTime _selectedDate = DateKeys.today();

  bool get isLoaded => _isLoaded;
  String? get errorMessage => _errorMessage;
  DateTime get selectedDate => _selectedDate;
  bool get isToday => DateKeys.isSameDay(_selectedDate, DateKeys.today());

  // ---------- Totals ----------

  /// Drinks recorded on the selected day, newest first.
  List<WaterModel> get selectedRecords => _records
      .where((r) => DateKeys.isSameDay(r.consumedAt, _selectedDate))
      .toList();

  /// The day's total is calculated from its records, so editing or
  /// deleting one drink always keeps the total correct.
  int totalFor(DateTime day) => _records
      .where((r) => DateKeys.isSameDay(r.consumedAt, day))
      .fold(0, (sum, r) => sum + r.amountMl);

  int get selectedTotal => totalFor(_selectedDate);
  int get target => _goals.dailyWaterMl;
  int get remaining => (target - selectedTotal).clamp(0, target);
  bool get isGoalReached => target > 0 && selectedTotal >= target;

  double progressFor(int totalMl) {
    if (target <= 0) return 0;
    return (totalMl / target).clamp(0.0, 1.0).toDouble();
  }

  List<WaterDaySummary> get lastSevenDays {
    final today = DateKeys.today();
    return [
      for (var i = 0; i < 7; i++)
        _summaryFor(DateTime(today.year, today.month, today.day - i)),
    ];
  }

  WaterDaySummary _summaryFor(DateTime day) {
    final records =
        _records.where((r) => DateKeys.isSameDay(r.consumedAt, day)).toList();
    final total = records.fold(0, (sum, r) => sum + r.amountMl);
    return WaterDaySummary(day, total, records.length);
  }

  // ---------- Day selection ----------

  void selectDate(DateTime date) {
    final day = DateKeys.startOfDay(date);
    if (day.isAfter(DateKeys.today())) return; // no future days
    _selectedDate = day;
    notifyListeners();
  }

  void previousDay() => selectDate(DateTime(
      _selectedDate.year, _selectedDate.month, _selectedDate.day - 1));

  void nextDay() {
    if (isToday) return;
    selectDate(DateTime(
        _selectedDate.year, _selectedDate.month, _selectedDate.day + 1));
  }

  // ---------- CRUD ----------

  /// Today with no time chosen uses "now"; other days default to midday.
  DateTime _timeOn(DateTime day, TimeOfDay? time) {
    if (time == null && DateKeys.isSameDay(day, DateKeys.today())) {
      return DateTime.now();
    }
    final t = time ?? const TimeOfDay(hour: 12, minute: 0);
    return DateTime(day.year, day.month, day.day, t.hour, t.minute);
  }

  /// Adds a drink to the selected day.
  /// Returns true if this drink is the one that reaches the target.
  bool add(int amountMl, {TimeOfDay? time}) {
    final before = selectedTotal;
    _repository.saveWater(
      _uid,
      WaterModel(
        id: _repository.newWaterId(_uid),
        consumedAt: _timeOn(_selectedDate, time),
        amountMl: amountMl,
      ),
    );
    return target > 0 && before < target && before + amountMl >= target;
  }

  void update(WaterModel original,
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

  void delete(WaterModel record) => _repository.deleteWater(_uid, record.id);

  /// Used by the Undo button after a delete.
  void restore(WaterModel record) => _repository.saveWater(_uid, record);

  /// Changes only the water target; the other goals stay the same.
  void updateTarget(int targetMl) {
    final g = _goals;
    _goalRepository.saveGoals(
      _uid,
      GoalModel(
        dailySteps: g.dailySteps,
        dailyCalories: g.dailyCalories,
        dailyWaterMl: targetMl,
        dailySleepHours: g.dailySleepHours,
        weeklyWorkoutMinutes: g.weeklyWorkoutMinutes,
      ),
    );
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}