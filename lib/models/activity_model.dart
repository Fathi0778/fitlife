import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/utils/date_keys.dart';
import 'model_utils.dart';

/// One daily activity summary per user per day:
/// users/{uid}/activities/{dateKey}.
///
/// Calories here are from everyday movement only. Workout calories are stored
/// on each workout, and the daily total is activity + workout calories,
/// so nothing is counted twice.
class ActivityModel {
  final String id;
  final DateTime date;
  final int steps;
  final int calories;
  final String notes;
  final bool isPending;

  const ActivityModel({
    required this.id,
    required this.date,
    required this.steps,
    required this.calories,
    this.notes = '',
    this.isPending = false,
  });

  /// The document ID is the date, so each day can only have one record.
  factory ActivityModel.create({
    required DateTime date,
    required int steps,
    required int calories,
    String notes = '',
  }) {
    final day = DateKeys.startOfDay(date);
    return ActivityModel(
      id: DateKeys.of(day),
      date: day,
      steps: steps,
      calories: calories,
      notes: notes.trim(),
    );
  }

  String get dateKey => DateKeys.of(date);

  Map<String, dynamic> toMap() => {
        'date': Timestamp.fromDate(date),
        'dateKey': dateKey,
        'steps': steps,
        'calories': calories,
        'notes': notes,
      };

  factory ActivityModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? const <String, dynamic>{};
    return ActivityModel(
      id: doc.id,
      date: readDay(map),
      steps: readInt(map['steps']),
      calories: readInt(map['calories']),
      notes: readString(map['notes']),
      isPending: doc.metadata.hasPendingWrites,
    );
  }
}