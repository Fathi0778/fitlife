import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/utils/date_filter.dart';
import '../core/utils/date_keys.dart';
import '../models/activity_model.dart';
import '../models/goal_model.dart';
import '../repositories/goal_repository.dart';
import '../repositories/health_repository.dart';

/// State and actions for the Activity tracker screens.
class ActivityViewModel extends ChangeNotifier {
  ActivityViewModel({
    required String uid,
    HealthRepository? repository,
    GoalRepository? goalRepository,
  })  : _uid = uid,
        _repository = repository ?? HealthRepository(),
        _goalRepository = goalRepository ?? GoalRepository() {
    _subscriptions.addAll([
      _repository.watchActivities(uid).listen(
        (records) {
          _records = records;
          _isLoaded = true;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (Object _) {
          _isLoaded = true;
          _errorMessage = 'Could not load your activity records.';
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

  List<ActivityModel> _records = [];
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

  /// Records after applying the date search or the selected filter.
  List<ActivityModel> get records {
    final search = _searchDate;
    if (search != null) {
      return _records.where((r) => DateKeys.isSameDay(r.date, search)).toList();
    }
    return _records
        .where((r) => isWithinFilter(r.date, _filter, _customRange))
        .toList();
  }

  int get totalSteps => records.fold(0, (sum, r) => sum + r.steps);

  int get averageSteps =>
      records.isEmpty ? 0 : (totalSteps / records.length).round();

  /// The record for a given day, if one exists (max one per day).
  ActivityModel? recordFor(DateTime day) {
    final key = DateKeys.of(day);
    return _records.where((r) => r.id == key).firstOrNull;
  }

  ActivityModel? get todayRecord => recordFor(DateTime.now());

  double stepsProgress(ActivityModel record) {
    if (_goals.dailySteps <= 0) return 0;
    return (record.steps / _goals.dailySteps).clamp(0.0, 1.0).toDouble();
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

  /// Create or update. The record ID is the date, so saving on a day that
  /// already has a record updates it instead of creating a duplicate.
  /// If an edit moves a record to a different date, the old one is removed.
  void save({
    required DateTime date,
    required int steps,
    required int calories,
    String notes = '',
    ActivityModel? original,
  }) {
    final record = ActivityModel.create(
      date: date,
      steps: steps,
      calories: calories,
      notes: notes,
    );
    _repository.saveActivity(_uid, record);
    if (original != null && original.id != record.id) {
      _repository.deleteActivity(_uid, original.id);
    }
  }

  void delete(ActivityModel record) =>
      _repository.deleteActivity(_uid, record.id);

  /// Used by the Undo button after a delete.
  void restore(ActivityModel record) => _repository.saveActivity(_uid, record);

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}