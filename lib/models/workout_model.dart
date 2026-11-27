import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/utils/date_keys.dart';
import 'model_utils.dart';

enum WorkoutType {
  walking,
  running,
  cycling,
  yoga,
  strength,
  cardio,
  other;

  String get label => switch (this) {
        WorkoutType.walking => 'Walking',
        WorkoutType.running => 'Running',
        WorkoutType.cycling => 'Cycling',
        WorkoutType.yoga => 'Yoga',
        WorkoutType.strength => 'Strength training',
        WorkoutType.cardio => 'Cardio',
        WorkoutType.other => 'Other',
      };
}

enum WorkoutIntensity {
  low,
  moderate,
  high;

  String get label => switch (this) {
        WorkoutIntensity.low => 'Low',
        WorkoutIntensity.moderate => 'Moderate',
        WorkoutIntensity.high => 'High',
      };
}

/// One exercise session: users/{uid}/workouts/{autoId}.
/// Several workouts can be recorded on the same day.
class WorkoutModel {
  final String id;
  final DateTime date;
  final WorkoutType type;
  final int durationMinutes;
  final WorkoutIntensity intensity;

  /// Optional: only counted if the user enters it.
  final int? calories;
  final String notes;
  final DateTime createdAt;
  final bool isPending;

  const WorkoutModel({
    required this.id,
    required this.date,
    required this.type,
    required this.durationMinutes,
    required this.intensity,
    required this.createdAt,
    this.calories,
    this.notes = '',
    this.isPending = false,
  });

  String get dateKey => DateKeys.of(date);

  Map<String, dynamic> toMap() => {
        'date': Timestamp.fromDate(DateKeys.startOfDay(date)),
        'dateKey': dateKey,
        'type': type.name,
        'durationMinutes': durationMinutes,
        'intensity': intensity.name,
        'calories': calories,
        'notes': notes,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory WorkoutModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? const <String, dynamic>{};
    final day = readDay(map);
    return WorkoutModel(
      id: doc.id,
      date: day,
      type: readEnum(WorkoutType.values, map['type'], WorkoutType.other),
      durationMinutes: readInt(map['durationMinutes']),
      intensity: readEnum(
          WorkoutIntensity.values, map['intensity'], WorkoutIntensity.moderate),
      calories: map['calories'] is num ? (map['calories'] as num).toInt() : null,
      notes: readString(map['notes']),
      createdAt: readTimestamp(map['createdAt']) ?? day,
      isPending: doc.metadata.hasPendingWrites,
    );
  }
}