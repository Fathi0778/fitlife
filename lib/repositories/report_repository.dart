import '../core/utils/date_keys.dart';
import '../models/weekly_report.dart';
import '../services/api_service.dart';

/// Gets reports from the FitLife API backend service.
class ReportRepository {
  ReportRepository({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  /// The Monday-to-Sunday report for the week that contains [weekStart].
  Future<WeeklyReport> weekly(DateTime weekStart) async {
    final json = await _api.get(
      '/reports/weekly',
      query: {'weekStart': DateKeys.of(weekStart)},
    );
    return WeeklyReport.fromJson(json);
  }
}
