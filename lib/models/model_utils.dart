import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/utils/date_keys.dart';

// Small helpers that safely read values from Firestore documents.
// If a field is missing or has the wrong type, a safe default is used,
// so one bad record can never crash the app.

int readInt(Object? value, [int fallback = 0]) =>
    value is num ? value.toInt() : fallback;

double readDouble(Object? value, [double fallback = 0]) =>
    value is num ? value.toDouble() : fallback;

String readString(Object? value) => value is String ? value : '';

DateTime? readTimestamp(Object? value) =>
    value is Timestamp ? value.toDate() : null;

T readEnum<T extends Enum>(List<T> values, Object? value, T fallback) =>
    values.asNameMap()[value] ?? fallback;

/// Reads the record's calendar day from 'date', falling back to 'dateKey'.
DateTime readDay(Map<String, dynamic> map) {
  final date = readTimestamp(map['date']);
  if (date != null) return DateKeys.startOfDay(date);
  return DateTime.tryParse(readString(map['dateKey'])) ?? DateKeys.today();
}