import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/utils/date_keys.dart';
import '../models/activity_model.dart';
import '../models/bmi_model.dart';
import '../models/sleep_model.dart';
import '../models/water_model.dart';
import '../models/workout_model.dart';
import '../services/firestore_service.dart';

/// Typed access to all health records. ViewModels use this class and never
/// talk to Firestore directly.
class HealthRepository {
  HealthRepository({FirestoreService? firestoreService})
      : _service = firestoreService ?? FirestoreService();

  final FirestoreService _service;

  static const String activities = 'activities';
  static const String workouts = 'workouts';
  static const String water = 'water_records';
  static const String sleep = 'sleep_records';
  static const String bmi = 'bmi_records';

  // ---------- Activity ----------

  Stream<List<ActivityModel>> watchActivities(String uid,
      {DateTime? from, DateTime? to}) {
    return _watch(uid, activities, ActivityModel.fromDoc, from, to,
        (a, b) => b.date.compareTo(a.date));
  }

  void saveActivity(String uid, ActivityModel activity) =>
      _service.saveRecord(uid, activities, activity.id, activity.toMap());

  void deleteActivity(String uid, String id) =>
      _service.deleteRecord(uid, activities, id);

  // ---------- Workouts ----------

  Stream<List<WorkoutModel>> watchWorkouts(String uid,
      {DateTime? from, DateTime? to}) {
    return _watch(uid, workouts, WorkoutModel.fromDoc, from, to, (a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
    });
  }

  String newWorkoutId(String uid) => _service.newRecordId(uid, workouts);

  void saveWorkout(String uid, WorkoutModel workout) =>
      _service.saveRecord(uid, workouts, workout.id, workout.toMap());

  void deleteWorkout(String uid, String id) =>
      _service.deleteRecord(uid, workouts, id);

  // ---------- Water ----------

  Stream<List<WaterModel>> watchWater(String uid,
      {DateTime? from, DateTime? to}) {
    return _watch(uid, water, WaterModel.fromDoc, from, to,
        (a, b) => b.consumedAt.compareTo(a.consumedAt));
  }

  String newWaterId(String uid) => _service.newRecordId(uid, water);

  void saveWater(String uid, WaterModel record) =>
      _service.saveRecord(uid, water, record.id, record.toMap());

  void deleteWater(String uid, String id) =>
      _service.deleteRecord(uid, water, id);

  // ---------- Sleep ----------

  Stream<List<SleepModel>> watchSleep(String uid,
      {DateTime? from, DateTime? to}) {
    return _watch(uid, sleep, SleepModel.fromDoc, from, to,
        (a, b) => b.date.compareTo(a.date));
  }

  void saveSleep(String uid, SleepModel record) =>
      _service.saveRecord(uid, sleep, record.id, record.toMap());

  void deleteSleep(String uid, String id) =>
      _service.deleteRecord(uid, sleep, id);

  // ---------- BMI ----------

  Stream<List<BmiModel>> watchBmi(String uid, {DateTime? from, DateTime? to}) {
    return _watch(uid, bmi, BmiModel.fromDoc, from, to,
        (a, b) => b.measuredAt.compareTo(a.measuredAt));
  }

  String newBmiId(String uid) => _service.newRecordId(uid, bmi);

  void saveBmi(String uid, BmiModel record) =>
      _service.saveRecord(uid, bmi, record.id, record.toMap());

  void deleteBmi(String uid, String id) =>
      _service.deleteRecord(uid, bmi, id);

  // ---------- Shared ----------

  /// Converts Firestore documents into models and sorts them newest first.
  /// Sorting happens on the phone, so no extra Firestore indexes are needed.
  Stream<List<T>> _watch<T>(
    String uid,
    String collection,
    T Function(DocumentSnapshot<Map<String, dynamic>>) fromDoc,
    DateTime? from,
    DateTime? to,
    int Function(T a, T b) compare,
  ) {
    return _service
        .watchRecords(
          uid,
          collection,
          fromKey: from == null ? null : DateKeys.of(from),
          toKey: to == null ? null : DateKeys.of(to),
        )
        .map((docs) => docs.map(fromDoc).toList()..sort(compare));
  }
}