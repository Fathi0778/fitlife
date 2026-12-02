import '../core/utils/app_exception.dart';
import '../core/utils/date_keys.dart';
import '../models/weekly_report.dart';
import '../services/api_service.dart';
import '../services/report_cache_service.dart';

/// A weekly report and where it came from.
class WeeklyReportResult {
  final WeeklyReport report;

  /// Set when the server could not be reached and the copy saved on the
  /// phone is shown instead. Null for a fresh report from the server.
  final DateTime? savedAt;

  /// Why the saved copy is shown (for example, no internet connection).
  final String? problem;

  const WeeklyReportResult({
    required this.report,
    this.savedAt,
    this.problem,
  });

  bool get isFromCache => savedAt != null;
}

/// Gets reports from the FitLife API backend service (online mode) and
/// falls back to the last report saved on the phone (offline mode).
class ReportRepository {
  ReportRepository({ApiService? api, ReportCacheService? cache})
      : _api = api ?? ApiService(),
        _cache = cache ?? ReportCacheService();

  final ApiService _api;
  final ReportCacheService _cache;

  /// The Monday-to-Sunday report for the week that contains [weekStart].
  Future<WeeklyReportResult> weekly(String uid, DateTime weekStart) async {
    final weekKey = DateKeys.of(weekStart);

    try {
      final json = await _api.get(
        '/reports/weekly',
        query: {'weekStart': weekKey},
      );
      final report = WeeklyReport.fromJson(json);
      await _saveQuietly(uid, weekKey, json);
      return WeeklyReportResult(report: report);
    } on AppException catch (e) {
      final cached = await _loadQuietly(uid, weekKey);
      if (cached == null) rethrow;
      return WeeklyReportResult(
        report: WeeklyReport.fromJson(cached.json),
        savedAt: cached.savedAt,
        problem: e.message,
      );
    }
  }

  // Saving or reading the copy on the phone must never break the report.
  Future<void> _saveQuietly(
      String uid, String weekKey, Map<String, dynamic> json) async {
    try {
      await _cache.save(uid, weekKey, json);
    } catch (_) {}
  }

  Future<CachedReport?> _loadQuietly(String uid, String weekKey) async {
    try {
      return await _cache.load(uid, weekKey);
    } catch (_) {
      return null;
    }
  }
}
