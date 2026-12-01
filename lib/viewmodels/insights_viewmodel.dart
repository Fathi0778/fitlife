import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/insights/insight_engine.dart';
import '../core/utils/date_keys.dart';
import '../models/activity_model.dart';
import '../models/goal_model.dart';
import '../models/insight.dart';
import '../models/sleep_model.dart';
import '../models/workout_model.dart';
import '../repositories/goal_repository.dart';
import '../repositories/health_repository.dart';

/// Turns the last 14 days of records into DayData and runs the engine.
/// Because it listens to live streams, insights update whenever a record
/// is added, edited or deleted, including offline (from the local cache).
class InsightsViewModel extends ChangeNotifier {
  InsightsViewModel({
    required String uid,
    HealthRepository? healthRepository,
    GoalRepository? goalRepository,
  })  : _health = healthRepository ?? HealthRepository(),
        _goalRepository = goalRepository ?? GoalRepository() {
    final today = DateKeys.today();
    final from = DateTime(today.year, today.month, today.day - 13);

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
  GoalModel _goals = GoalModel.defaults;

  final Set<int> _loadedStreams = {};
  String? _errorMessage;

  bool get isLoaded => _loadedStreams.length == 4 || _errorMessage != null;
  String? get errorMessage => _errorMessage;

  void _markLoaded(int stream) {
    _loadedStreams.add(stream);
    notifyListeners();
  }

  void _onError(Object _) {
    _errorMessage = 'Some data could not be loaded for insights.';
    notifyListeners();
  }

  /// All insights, highest priority first.
  List<Insight> get insights => InsightEngine.generate(_buildInput());

  Insight? get topInsight => insights.firstOrNull;

  InsightInput _buildInput() {
    final today = DateKeys.today();
    final days = [
      for (var i = 13; i >= 0; i--)
        _dayData(DateTime(today.year, today.month, today.day - i)),
    ];

    // Weekly workout goal uses the calendar week (Monday to today).
    var weekMinutes = 0;
    final weekStart = DateKeys.startOfWeek(today);
    for (final day in DateKeys.daysBetween(weekStart, today)) {
      final list = _workoutsByDay[DateKeys.of(day)] ?? const <WorkoutModel>[];
      weekMinutes += list.fold(0, (sum, w) => sum + w.durationMinutes);
    }

    return InsightInput(
      days: days,
      goals: _goals,
      now: DateTime.now(),
      calendarWeekWorkoutMinutes: weekMinutes,
    );
  }

  DayData _dayData(DateTime day) {
    final key = DateKeys.of(day);
    final activity = _activityByDay[key];
    final workouts = _workoutsByDay[key] ?? const <WorkoutModel>[];
    final hasWorkoutCalories = workouts.any((w) => w.calories != null);
    final workoutCalories =
        workouts.fold<int>(0, (sum, w) => sum + (w.calories ?? 0));

    return DayData(
      day: day,
      steps: activity?.steps,
      calories: (activity == null && !hasWorkoutCalories)
          ? null
          : (activity?.calories ?? 0) + workoutCalories,
      waterMl: _waterByDay[key],
      sleepHours: _sleepByDay[key]?.durationHours,
      workoutMinutes: workouts.fold(0, (sum, w) => sum + w.durationMinutes),
      workoutCount: workouts.length,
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