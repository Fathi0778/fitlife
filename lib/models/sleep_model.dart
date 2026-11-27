import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/utils/date_keys.dart';
import 'model_utils.dart';

enum SleepQuality {
  poor,
  fair,
  good,
  excellent;

  String get label => switch (this) {
        SleepQuality.poor => 'Poor',
        SleepQuality.fair => 'Fair',
        SleepQuality.good => 'Good',
        SleepQuality.excellent => 'Excellent',
      };

  /// 1 (poor) to 4 (excellent), used for averages.
  int get score => index + 1;
}

/// One night's sleep: users/{uid}/sleep_records/{dateKey}.
/// The record belongs to the WAKE-UP date, so "today's sleep" means
/// the sleep that ended this morning. One record per night.
class SleepModel {
  final String id;
  final DateTime date;
  final DateTime bedtime;
  final DateTime wakeTime;
  final SleepQuality quality;
  final String notes;
  final bool isPending;

  const SleepModel({
    required this.id,
    required this.date,
    required this.bedtime,
    required this.wakeTime,
    required this.quality,
    this.notes = '',
    this.isPending = false,
  });

  /// Builds a record from clock times. If the bedtime is not earlier than
  /// the wake time (e.g. 23:00 → 07:00), the sleep started the previous
  /// evening, so the bedtime is moved back one day. This handles sessions
  /// that continue past midnight.
  factory SleepModel.create({
    required DateTime wakeDate,
    required int bedHour,
    required int bedMinute,
    required int wakeHour,
    required int wakeMinute,
    required SleepQuality quality,
    String notes = '',
  }) {
    final day = DateKeys.startOfDay(wakeDate);
    final wake = DateTime(day.year, day.month, day.day, wakeHour, wakeMinute);
    var bed = DateTime(day.year, day.month, day.day, bedHour, bedMinute);
    if (!bed.isBefore(wake)) {
      bed = DateTime(day.year, day.month, day.day - 1, bedHour, bedMinute);
    }
    return SleepModel(
      id: DateKeys.of(day),
      date: day,
      bedtime: bed,
      wakeTime: wake,
      quality: quality,
      notes: notes.trim(),
    );
  }

  int get durationMinutes => wakeTime.difference(bedtime).inMinutes;

  double get durationHours => durationMinutes / 60;

  String get dateKey => DateKeys.of(date);

  Map<String, dynamic> toMap() => {
        'date': Timestamp.fromDate(date),
        'dateKey': dateKey,
        'bedtime': Timestamp.fromDate(bedtime),
        'wakeTime': Timestamp.fromDate(wakeTime),
        'durationMinutes': durationMinutes,
        'quality': quality.name,
        'notes': notes,
      };

  factory SleepModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? const <String, dynamic>{};
    final day = readDay(map);
    return SleepModel(
      id: doc.id,
      date: day,
      bedtime: readTimestamp(map['bedtime']) ?? day,
      wakeTime: readTimestamp(map['wakeTime']) ?? day,
      quality: readEnum(SleepQuality.values, map['quality'], SleepQuality.good),
      notes: readString(map['notes']),
      isPending: doc.metadata.hasPendingWrites,
    );
  }
}