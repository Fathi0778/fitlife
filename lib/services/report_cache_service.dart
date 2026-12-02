import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// A weekly report saved on the phone, with the time it was saved.
class CachedReport {
  final Map<String, dynamic> json;
  final DateTime savedAt;

  const CachedReport({required this.json, required this.savedAt});
}

/// Keeps the last weekly report received from the FitLife API on the phone,
/// so the report can still be shown when there is no internet connection.
/// Reports are stored per user and per week.
class ReportCacheService {
  ReportCacheService({SharedPreferencesAsync? preferences})
      : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  static String _key(String uid, String weekKey) =>
      'weekly_report_${uid}_$weekKey';

  Future<void> save(
    String uid,
    String weekKey,
    Map<String, dynamic> json, {
    DateTime? savedAt,
  }) {
    return _preferences.setString(
      _key(uid, weekKey),
      encode(json, savedAt ?? DateTime.now()),
    );
  }

  Future<CachedReport?> load(String uid, String weekKey) async {
    final value = await _preferences.getString(_key(uid, weekKey));
    return value == null ? null : decode(value);
  }

  /// Turns a report into text for storage.
  static String encode(Map<String, dynamic> json, DateTime savedAt) {
    return jsonEncode({
      'savedAt': savedAt.toIso8601String(),
      'report': json,
    });
  }

  /// Reads stored text back. Returns null if it is missing or damaged.
  static CachedReport? decode(String value) {
    try {
      final data = jsonDecode(value);
      if (data is! Map<String, dynamic>) return null;
      final report = data['report'];
      final savedAt = DateTime.tryParse(data['savedAt'] as String? ?? '');
      if (report is! Map<String, dynamic> || savedAt == null) return null;
      return CachedReport(json: report, savedAt: savedAt);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
