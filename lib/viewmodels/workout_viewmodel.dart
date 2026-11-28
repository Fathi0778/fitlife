import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/utils/date_filter.dart';
import '../core/utils/date_keys.dart';
import '../models/goal_model.dart';
import '../models/workout_model.dart';
import '../repositories/goal_repository.dart';
import '../repositories/health_repository.dart';

/// State and actions for the Workout tracker screens.
class WorkoutViewModel extends ChangeNotifier {
  WorkoutViewModel({
    required String uid,
    HealthRepository? repository,
    GoalRepository? goalRepository,
  })  : _uid = uid,
        _repository = repository ?? HealthRepository(),
        _goalRepository = goalRepository ?? GoalRepository() {
    _subscriptions.addAll([
      _repository.watchWorkouts(uid).listen(
        (records) {
          _records = records;
          _isLoaded = true;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (Object _) {
          _isLoaded = true;
          _errorMessage = 'Could not load your workouts.';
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

  List<WorkoutModel> _records = [];
  GoalModel _goals = GoalModel.defaults;
  bool _isLoaded = false;
  String? _errorMessage;

  DateFilter _filter = DateFilter.all;
  DateTimeRange? _customRange;
  DateTime? _searchDate;
  WorkoutType? _typeFilter;

  bool get isLoaded => _isLoaded;
  String? get errorMessage => _errorMessage;
  GoalModel get goals => _goals;
  DateFilter get filter => _filter;
  DateTimeRange? get customRange => _customRange;
  DateTime? get searchDate => _searchDate;
  WorkoutType? get typeFilter => _typeFilter;

  bool get hasActiveFilter =>
      _searchDate != null || _filter != DateFilter.all || _typeFilter != null;

  /// Workouts after applying the date search/filter and the type filter.
  List<WorkoutModel> get records {
    final search = _searchDate;
    Iterable<WorkoutModel> list = search != null
        ? _records.where((w) => DateKeys.isSameDay(w.date, search))
        : _records.where((w) => isWithinFilter(w.date, _filter, _customRange));
    final type = _typeFilter;
    if (type != null) list = list.where((w) => w.type == type);
    return list.toList();
  }

  /// Total duration of the workouts currently shown.
  int get totalMinutes => records.fold(0, (sum, w) => sum + w.durationMinutes);

  List<WorkoutModel> get thisWeek {
    final start = DateKeys.startOfWeek(DateKeys.today());
    return _records.where((w) => !w.date.isBefore(start)).toList();
  }

  int get weekMinutes => thisWeek.fold(0, (sum, w) => sum + w.durationMinutes);

  double get weekProgress {
    if (_goals.weeklyWorkoutMinutes <= 0) return 0;
    return (weekMinutes / _goals.weeklyWorkoutMinutes).clamp(0.0, 1.0).toDouble();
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

  void setTypeFilter(WorkoutType? type) {
    _typeFilter = type;
    notifyListeners();
  }

  // ---------- CRUD ----------

  /// Create (new ID) or update (same ID as the original). Several workouts
  /// can exist on the same day because each has its own ID.
  void save({
    WorkoutModel? original,
    required DateTime date,
    required WorkoutType type,
    required int durationMinutes,
    required WorkoutIntensity intensity,
    int? calories,
    String notes = '',
  }) {
    final workout = WorkoutModel(
      id: original?.id ?? _repository.newWorkoutId(_uid),
      date: DateKeys.startOfDay(date),
      type: type,
      durationMinutes: durationMinutes,
      intensity: intensity,
      calories: calories,
      notes: notes.trim(),
      createdAt: original?.createdAt ?? DateTime.now(),
    );
    _repository.saveWorkout(_uid, workout);
  }

  void delete(WorkoutModel workout) =>
      _repository.deleteWorkout(_uid, workout.id);

  /// Used by the Undo button after a delete.
  void restore(WorkoutModel workout) => _repository.saveWorkout(_uid, workout);

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}