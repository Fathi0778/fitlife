import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/constants/api_config.dart';
import '../core/utils/app_exception.dart';
import '../core/utils/date_keys.dart';
import '../models/weekly_report.dart';
import '../repositories/report_repository.dart';

/// Loads the weekly report from the API (or the copy saved on the phone
/// when offline) and lets the user move between weeks.
class WeeklyReportViewModel extends ChangeNotifier {
  WeeklyReportViewModel({required String uid, ReportRepository? repository})
      : _uid = uid,
        _repository = repository ?? ReportRepository() {
    load();
  }

  final String _uid;
  final ReportRepository _repository;

  DateTime _weekStart = DateKeys.startOfWeek(DateKeys.today());
  WeeklyReport? _report;
  DateTime? _savedAt;
  String? _offlineReason;
  bool _isLoading = false;
  bool _isSlow = false;
  String? _errorMessage;
  bool _disposed = false;
  Timer? _slowTimer;

  DateTime get weekStart => _weekStart;
  DateTime get weekEnd =>
      DateTime(_weekStart.year, _weekStart.month, _weekStart.day + 6);
  WeeklyReport? get report => _report;

  /// When the shown report was saved on the phone (offline mode), or null
  /// when it came straight from the server.
  DateTime? get savedAt => _savedAt;
  String? get offlineReason => _offlineReason;
  bool get isOfflineCopy => _savedAt != null;
  bool get isLoading => _isLoading;

  /// True when the server is taking a while (usually waking up from sleep).
  bool get isSlow => _isSlow;
  String? get errorMessage => _errorMessage;

  /// The current week is the latest one; future weeks have no data.
  bool get isCurrentWeek =>
      !_weekStart.isBefore(DateKeys.startOfWeek(DateKeys.today()));

  Future<void> load() async {
    final week = _weekStart;
    _isLoading = true;
    _isSlow = false;
    _errorMessage = null;
    _slowTimer?.cancel();
    _slowTimer = Timer(ApiConfig.slowResponseHint, () {
      if (_isLoading && week == _weekStart) {
        _isSlow = true;
        _notify();
      }
    });
    _notify();

    try {
      final result = await _repository.weekly(_uid, week);
      if (week == _weekStart) {
        _report = result.report;
        _savedAt = result.savedAt;
        _offlineReason = result.problem;
      }
    } on AppException catch (e) {
      if (week == _weekStart) _errorMessage = e.message;
    } catch (_) {
      if (week == _weekStart) {
        _errorMessage = 'Something went wrong. Please try again.';
      }
    } finally {
      // Ignore results for a week the user has already moved away from.
      if (week == _weekStart) {
        _slowTimer?.cancel();
        _isLoading = false;
        _isSlow = false;
        _notify();
      }
    }
  }

  void previousWeek() => _changeWeek(-7);

  void nextWeek() {
    if (!isCurrentWeek) _changeWeek(7);
  }

  void _changeWeek(int days) {
    _weekStart =
        DateTime(_weekStart.year, _weekStart.month, _weekStart.day + days);
    _report = null;
    _savedAt = null;
    _offlineReason = null;
    load();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _slowTimer?.cancel();
    super.dispose();
  }
}
