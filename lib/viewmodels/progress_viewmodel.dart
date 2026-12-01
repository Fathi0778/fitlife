import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/utils/date_keys.dart';
import '../models/activity_model.dart';
import '../models/bmi_model.dart';
import '../models/goal_model.dart';
import '../models/progress_data.dart';
import '../models/sleep_model.dart';
import '../models/workout_model.dart';
import '../repositories/goal_repository.dart';
import '../repositories/health_repository.dart';
import 'dashboard_viewmodel.dart';

/// Builds weekly/monthly chart data and statistics from the user's records.
class ProgressViewModel extends ChangeNotifier {
  ProgressViewModel({
    required String uid,
    HealthRepository? healthRepository,
    GoalRepository? goalRepository,
  })  : _health = healthRepository ?? HealthRepository(),
        _goalRepository = goalRepository ?? GoalRepository() {
    // Load the last 30 days once; the week view is a subset of it.
    final today = DateKeys.today();
    final from = DateTime(today.year, today.month, today.day - 29);

    _subscriptions.addAll([
      _health.watchActivities(uid, from: from).listen((list) {
        _activityByDay = {for (final a in list) a.dateKey: a};
        _markLoaded(0);
      }, onError: _onError),
      _health.watchWorkouts(uid, from: from).listen((list) {
        final map = <String, List<WorkoutModel>>{};
        for (final w in list) {
          map.putIfAbsent(w.dateKey, () => []).add(w);
        }
        _workoutsByDay = map;
        _markLoaded(1);
      }, onError: _onError),
      _health.watchWater(uid, from: from).listen((list) {
        final map = <String, int>{};
        for (final r in list) {
          map[r.dateKey] = (map[r.dateKey] ?? 0) + r.amountMl;
        }
        _waterByDay = map;
        _markLoaded(2);
      }, onError: _onError),
      _health.watchSleep(uid, from: from).listen((list) {
        _sleepByDay = {for (final s in list) s.dateKey: s};
        _markLoaded(3);
      }, onError: _onError),
      _health.watchBmi(uid, from: from).listen((list) {
        _bmi = [...list]..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
        _markLoaded(4);
      }, onError: _onError),
      _goalRepository.watchGoals(uid).listen((goals) {
        _goals = goals;
        notifyListeners();
      }),
    ]);
  }

  final HealthRepository _health;
  final GoalRepository _goalRepository;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  Map<String, ActivityModel> _activityByDay = {};
  Map<String, List<WorkoutModel>> _workoutsByDay = {};
  Map<String, int> _waterByDay = {};
  Map<String, SleepModel> _sleepByDay = {};
  List<BmiModel> _bmi = [];
  GoalModel _goals = GoalModel.defaults;

  final Set<int> _loadedStreams = {};
  String? _errorMessage;
  ProgressPeriod _period = ProgressPeriod.week;

  bool get isLoaded => _loadedStreams.length == 5 || _errorMessage != null;
  String? get errorMessage => _errorMessage;
  ProgressPeriod get period => _period;
  GoalModel get goals => _goals;

  void _markLoaded(int stream) {
    _loadedStreams.add(stream);
    notifyListeners();
  }

  void _onError(Object _) {
    _errorMessage = 'Some progress data could not be loaded.';
    notifyListeners();
  }

  void setPeriod(ProgressPeriod period) {
    _period = period;
    notifyListeners();
  }

  /// The days in the selected period, oldest first.
  List<DateTime> get days {
    final today = DateKeys.today();
    return [
      for (var i = _period.days - 1; i >= 0; i--)
        DateTime(today.year, today.month, today.day - i),
    ];
  }

  MetricSeries _series(double goal, double? Function(String key) valueFor) {
    return MetricSeries(
      [for (final day in days) DailyValue(day, valueFor(DateKeys.of(day)))],
      goal,
    );
  }

  // ---------- Metrics ----------

  MetricSeries get steps => _series(_goals.dailySteps.toDouble(),
      (key) => _activityByDay[key]?.steps.toDouble());

  /// Activity calories + workout calories (no double counting).
  /// Null when the day has neither.
  double? _caloriesFor(String key) {
    final activity = _activityByDay[key];
    final workouts = _workoutsByDay[key] ?? const <WorkoutModel>[];
    final hasWorkoutCalories = workouts.any((w) => w.calories != null);
    if (activity == null && !hasWorkoutCalories) return null;
    final workoutCalories =
        workouts.fold<int>(0, (sum, w) => sum + (w.calories ?? 0));
    return ((activity?.calories ?? 0) + workoutCalories).toDouble();
  }

  MetricSeries get calories =>
      _series(_goals.dailyCalories.toDouble(), _caloriesFor);

  MetricSeries get water => _series(
      _goals.dailyWaterMl.toDouble(), (key) => _waterByDay[key]?.toDouble());

  MetricSeries get sleep => _series(
      _goals.dailySleepHours, (key) => _sleepByDay[key]?.durationHours);

  /// Daily workout minutes. The daily guide line is the weekly goal ÷ 7.
  MetricSeries get workouts => _series(
        _goals.weeklyWorkoutMinutes / 7,
        (key) {
          final list = _workoutsByDay[key];
          if (list == null || list.isEmpty) return null;
          return list
              .fold<int>(0, (sum, w) => sum + w.durationMinutes)
              .toDouble();
        },
      );

  /// The workout goal for the whole period (weekly goal scaled to the days).
  double get workoutPeriodGoal =>
      _goals.weeklyWorkoutMinutes * _period.days / 7;

  double get workoutPeriodProgress {
    if (workoutPeriodGoal <= 0) return 0;
    return (workouts.total / workoutPeriodGoal).clamp(0.0, 1.0).toDouble();
  }

  /// Daily completion of the four daily goals (steps, calories, water,
  /// sleep), each capped at 100%. Null for days with no records at all.
  MetricSeries get completion {
    final g = _goals;
    return _series(1, (key) {
      final s = _activityByDay[key]?.steps.toDouble();
      final c = _caloriesFor(key);
      final w = _waterByDay[key]?.toDouble();
      final sl = _sleepByDay[key]?.durationHours;
      if (s == null && c == null && w == null && sl == null) return null;
      return DashboardViewModel.scoreFrom([
        _ratio(s, g.dailySteps),
        _ratio(c, g.dailyCalories),
        _ratio(w, g.dailyWaterMl),
        _ratio(sl, g.dailySleepHours),
      ]);
    });
  }

  double _ratio(double? value, num target) {
    if (value == null || target <= 0) return 0;
    return (value / target).clamp(0.0, 1.0).toDouble();
  }

  /// BMI results inside the selected period, oldest first.
  List<BmiModel> get bmiInPeriod {
    final start = days.first;
    return _bmi.where((b) => !b.date.isBefore(start)).toList();
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}