import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/goal_model.dart';
import '../models/user_model.dart';

/// The only class that talks directly to Cloud Firestore.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // ---------- Sync errors ----------

  static final StreamController<Object> _syncErrorController =
      StreamController<Object>.broadcast();

  /// Emits when a saved change is later rejected by the server
  /// (for example by the security rules after reconnecting).
  static Stream<Object> get syncErrors => _syncErrorController.stream;

  /// Firestore applies a write to the local cache immediately, so the UI
  /// updates even offline. The Future only completes when the SERVER
  /// confirms, so we deliberately do not wait for it. That way the app never
  /// hangs on a loading screen while offline.
  void _commit(Future<void> write) {
    write.then<void>(
      (_) {},
      onError: (Object error) => _syncErrorController.add(error),
    );
  }

  // ---------- Users ----------

  /// users/{uid}: every user's data lives under their own document.
  DocumentReference<Map<String, dynamic>> userDoc(String uid) {
    return _db.collection('users').doc(uid);
  }

  /// Called during registration (online), so it is awaited.
  Future<void> createUserProfile(UserModel user) {
    return userDoc(user.uid).set({
      ...user.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<UserModel?> watchUserProfile(String uid) {
    return userDoc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) return null;
      return UserModel.fromMap(snapshot.id, data);
    });
  }

  void updateUserName(String uid, String fullName) {
    _commit(userDoc(uid).set({
      'fullName': fullName,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)));
  }

  // ---------- Goals ----------

  /// users/{uid}/goals/daily_goals: one fixed document per user.
  DocumentReference<Map<String, dynamic>> goalsDoc(String uid) {
    return userDoc(uid).collection('goals').doc('daily_goals');
  }

  Stream<GoalModel> watchGoals(String uid) {
    return goalsDoc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      return data == null ? GoalModel.defaults : GoalModel.fromMap(data);
    });
  }

  void saveGoals(String uid, GoalModel goals) {
    _commit(goalsDoc(uid).set({
      ...goals.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)));
  }

  
  // ---------- Account deletion ----------

  /// Every sub-collection stored under users/{uid}.
  static const List<String> userCollections = [
    'activities',
    'workouts',
    'water_records',
    'sleep_records',
    'bmi_records',
    'goals',
  ];

  /// Permanently deletes all of a user's records and their profile.
  /// Reads from the SERVER so every record is found; this means it only
  /// works online, which is intended for a permanent action.
  Future<void> deleteAllUserData(String uid) async {
    for (final name in userCollections) {
      final snapshot = await userDoc(uid)
          .collection(name)
          .get(const GetOptions(source: Source.server));
      final docs = snapshot.docs;

      // A batch can hold up to 500 operations, so delete in groups.
      for (var i = 0; i < docs.length; i += 400) {
        final batch = _db.batch();
        for (final doc in docs.skip(i).take(400)) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    }
    await userDoc(uid).delete();
  }
}