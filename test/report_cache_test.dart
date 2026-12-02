import 'package:fitlife/services/report_cache_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a saved report can be read back with its time', () {
    final savedAt = DateTime(2026, 12, 2, 16, 30);
    final text = ReportCacheService.encode(
      {'weekStart': '2026-11-30', 'daysLogged': 1},
      savedAt,
    );

    final cached = ReportCacheService.decode(text);

    expect(cached, isNotNull);
    expect(cached!.savedAt, savedAt);
    expect(cached.json['weekStart'], '2026-11-30');
    expect(cached.json['daysLogged'], 1);
  });

  test('damaged or unexpected data is ignored safely', () {
    expect(ReportCacheService.decode('not json'), isNull);
    expect(ReportCacheService.decode('[1, 2, 3]'), isNull);
    expect(ReportCacheService.decode('{"report": {}}'), isNull);
    expect(ReportCacheService.decode('{"savedAt": "x", "report": {}}'), isNull);
  });
}
