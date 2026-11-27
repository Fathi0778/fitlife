import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/goal_model.dart';
import '../repositories/goal_repository.dart';

/// Keeps the current user's goals up to date. Any screen that watches this
/// (dashboard, progress) updates automatically when goals change.
class GoalViewModel extends ChangeNotifier {
  GoalViewModel({required String uid, GoalRepository? repository})
      : _uid = uid,
        _repository = repository ?? GoalRepository() {
    _subscription = _repository.watchGoals(uid).listen(
      (goals) {
        _goals = goals;
        _isLoaded = true;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object _) {
        _isLoaded = true;
        _errorMessage = 'Could not load your goals. Default goals are shown.';
        notifyListeners();
      },
    );
  }

  final String _uid;
  final GoalRepository _repository;
  StreamSubscription<GoalModel>? _subscription;

  GoalModel _goals = GoalModel.defaults;
  bool _isLoaded = false;
  String? _errorMessage;

  GoalModel get goals => _goals;
  bool get isLoaded => _isLoaded;
  String? get errorMessage => _errorMessage;

  /// Saves instantly to the local cache (works offline) and syncs later.
  void saveGoals(GoalModel goals) => _repository.saveGoals(_uid, goals);

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}