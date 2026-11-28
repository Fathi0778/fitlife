import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/utils/date_keys.dart';
import '../core/utils/formatters.dart';
import '../models/activity_model.dart';
import '../models/goal_model.dart';
import '../models/health_record_summary.dart';
import '../models/sleep_model.dart';
import '../models/water_model.dart';
import '../models/workout_model.dart';
import '../repositories/goal_repository.dart';
import '../repositories/health_repository.dart';

/// Collects today's records and goals, and calculates the health score.
/// Every value updates automatically when records are added, edited or
/// deleted, because it listens to live Firestore streams.
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({
    required String uid,
    HealthRepository? healthRepository,
    GoalRepository? goalRepository,
  })  : _uid = uid,
        _health = healthRepository ?? HealthRepository(),
        _goalRepository = goalRepository ?? GoalRepository() {
    _subscribe();
  }

  final String _uid;
  final HealthRepository _health;
  final GoalRepository _goalRepository;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  String _dayKey = '';
  bool _isDisposed = false;
  bool _isLoaded = false;
  String? _errorMessage;

  GoalModel _goals = GoalModel.defaults;
  ActivityModel? _activity;
  List<WorkoutModel> _weekWorkouts = [];
  List<WaterModel> _water = [];
  SleepModel? _sleep;

  void _subscribe() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();

    final today = DateKeys.today();
    final weekStart = DateKeys.startOfWeek(today);
    _dayKey = DateKeys.of(today);

    _subscriptions.addAll([
      _goalRepository.watchGoals(_uid).listen((goals) {
        _goals = goals;
        notifyListeners();
      }, onError: _onError),
      _health.watchActivities(_uid, from: today, to: today).listen((list) {
        _activity = list.isEmpty ? null : list.first;
        _markLoaded();
      }, onError: _onError),
      _health.watchWorkouts(_uid, from: weekStart, to: today).listen((list) {
        _weekWorkouts = list;
        _markLoaded();
      }, onError: _onError),
      _health.watchWater(_uid, from: today, to: today).listen((list) {
        _water = list;
        _markLoaded();
      }, onError: _onError),
      _health.watchSleep(_uid, from: today, to: today).listen((list) {
        _sleep = list.isEmpty ? null : list.first;
        _markLoaded();
      }, onError: _onError),
    ]);
  }

  void _markLoaded() {
    _isLoaded = true;
    notifyListeners();
  }

  void _onError(Object error) {
    _isLoaded = true;
    _errorMessage = 'Some of your data could not be loaded.';
    notifyListeners();
  }

  /// Moves the dashboard to the new day if the app stays open past midnight.
  void ensureCurrentDay() {
    if (_isDisposed) return;
    if (_dayKey != DateKeys.todayKey()) _subscribe();
  }

  // ---------- Values ----------

  bool get isLoaded => _isLoaded;
  String? get errorMessage => _errorMessage;
  GoalModel get goals => _goals;

  List<WorkoutModel> get todayWorkouts =>
      _weekWorkouts.where((w) => w.dateKey == _dayKey).toList();

  bool get hasActivity => _activity != null;
  int get steps => _activity?.steps ?? 0;

  /// Daily calories = everyday activity + today's workouts (no double counting).
  int get totalCalories =>
      (_activity?.calories ?? 0) +
      todayWorkouts.fold(0, (sum, w) => sum + (w.calories ?? 0));
  bool get hasCalories =>
      hasActivity || todayWorkouts.any((w) => w.calories != null);

  bool get hasWater => _water.isNotEmpty;
  int get waterMl => _water.fold(0, (sum, record) => sum + record.amountMl);

  bool get hasSleep => _sleep != null;
  double get sleepHours => _sleep?.durationHours ?? 0;

  bool get hasWorkoutsThisWeek => _weekWorkouts.isNotEmpty;
  int get weeklyWorkoutMinutes =>
      _weekWorkouts.fold(0, (sum, w) => sum + w.durationMinutes);

  bool get hasAnyDataToday =>
      hasActivity || hasWater || hasSleep || todayWorkouts.isNotEmpty;

  // ---------- Goal progress (each capped at 100%) ----------

  double get stepsProgress => _ratio(steps, _goals.dailySteps);
  double get caloriesProgress => _ratio(totalCalories, _goals.dailyCalories);
  double get waterProgress => _ratio(waterMl, _goals.dailyWaterMl);
  double get sleepProgress => _ratio(sleepHours, _goals.dailySleepHours);
  double get workoutProgress =>
      _ratio(weeklyWorkoutMinutes, _goals.weeklyWorkoutMinutes);

  List<double> get _allProgress => [
        stepsProgress,
        caloriesProgress,
        waterProgress,
        sleepProgress,
        workoutProgress,
      ];

  int get totalGoals => _allProgress.length;
  int get goalsCompleted => _allProgress.where((p) => p >= 1).length;

  /// Daily health score: the average goal completion, from 0 to 1.
  double get healthScore => scoreFrom(_allProgress);

  /// Each goal counts at most 100%, so exceeding one goal cannot hide
  /// another that was missed.
  static double scoreFrom(List<double> progress) {
    if (progress.isEmpty) return 0;
    final capped = progress.map((p) => p.clamp(0.0, 1.0).toDouble());
    return capped.reduce((a, b) => a + b) / progress.length;
  }

  double _ratio(num value, num target) {
    if (target <= 0) return 0;
    return (value / target).clamp(0.0, 1.0).toDouble();
  }

  // ---------- Simple insight (replaced by the full engine in Phase 15) ----------

  String get insight {
    if (!hasAnyDataToday) {
      return 'No health records yet today. Start by adding some water or '
          'your daily activity.';
    }
    if (goalsCompleted == totalGoals) {
      return 'You have completed all your selected goals today. Great work!';
    }
    if (hasWater && waterProgress < 0.5) {
      return 'Your recorded water intake is below half of your daily target.';
    }
    if (hasSleep && sleepProgress < 1) {
      return 'Your recorded sleep is below your selected target.';
    }
    if (stepsProgress >= 1) return 'You have reached your daily step goal.';
    return 'You have completed $goalsCompleted of $totalGoals goals so far '
        'today. Keep going!';
  }

  // ---------- Recent records ----------

  List<HealthRecordSummary> get recentRecords {
    final items = <HealthRecordSummary>[];

    final activity = _activity;
    if (activity != null) {
      items.add(HealthRecordSummary(
        type: HealthRecordType.activity,
        id: activity.id,
        title: 'Daily activity',
        detail: '${Formatters.number(activity.steps)} steps · '
            '${Formatters.number(activity.calories)} kcal',
        date: activity.date,
        hasTime: false,
        isPending: activity.isPending,
      ));
    }

    final sleep = _sleep;
    if (sleep != null) {
      items.add(HealthRecordSummary(
        type: HealthRecordType.sleep,
        id: sleep.id,
        title: 'Sleep',
        detail: '${Formatters.hours(sleep.durationHours)} h · '
            '${sleep.quality.label}',
        date: sleep.wakeTime,
        isPending: sleep.isPending,
      ));
    }

    for (final workout in todayWorkouts) {
      items.add(HealthRecordSummary(
        type: HealthRecordType.workout,
        id: workout.id,
        title: workout.type.label,
        detail: '${workout.durationMinutes} min · ${workout.intensity.label}',
        date: workout.createdAt,
        isPending: workout.isPending,
      ));
    }

    for (final record in _water) {
      items.add(HealthRecordSummary(
        type: HealthRecordType.water,
        id: record.id,
        title: 'Water',
        detail: '${Formatters.number(record.amountMl)} ml',
        date: record.consumedAt,
        isPending: record.isPending,
      ));
    }

    items.sort((a, b) => b.date.compareTo(a.date));
    return items.take(5).toList();
  }

  // ---------- Actions ----------

  /// Quick-add water. Saved instantly on the phone, synced later if offline.
  void addWater(int amountMl) {
    _health.saveWater(
      _uid,
      WaterModel(
        id: _health.newWaterId(_uid),
        consumedAt: DateTime.now(),
        amountMl: amountMl,
      ),
    );
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}