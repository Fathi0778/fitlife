import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/goal_model.dart';
import '../models/user_model.dart';
import 'sync_service.dart';

/// The only class that talks directly to Cloud Firestore.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Firestore applies a write to the local cache immediately, so the UI
  /// updates even offline. The Future only completes when the SERVER
  /// confirms, so it is tracked by SyncService instead of awaited.
  /// This way the app never hangs on a loading screen while offline.
  void _commit(Future<void> write) => SyncService.instance.track(write);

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

  // ---------- Health records (generic CRUD) ----------

  CollectionReference<Map<String, dynamic>> records(
      String uid, String collection) {
    return userDoc(uid).collection(collection);
  }

  /// Creates a new unique ID on the phone (works offline).
  String newRecordId(String uid, String collection) {
    return records(uid, collection).doc().id;
  }

  /// READ: live list of records, optionally limited to a date range.
  /// includeMetadataChanges: true makes the stream emit again when a
  /// pending (offline) write is confirmed, so "pending" badges clear.
  Stream<List<DocumentSnapshot<Map<String, dynamic>>>> watchRecords(
    String uid,
    String collection, {
    String? fromKey,
    String? toKey,
  }) {
    Query<Map<String, dynamic>> query = records(uid, collection);
    if (fromKey != null) {
      query = query.where('dateKey', isGreaterThanOrEqualTo: fromKey);
    }
    if (toKey != null) {
      query = query.where('dateKey', isLessThanOrEqualTo: toKey);
    }
    return query
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) => snapshot.docs);
  }

  /// CREATE / UPDATE: set with merge creates the document if it does not
  /// exist, or updates it if it does (same ID = no duplicates).
  void saveRecord(
    String uid,
    String collection,
    String id,
    Map<String, dynamic> data,
  ) {
    _commit(records(uid, collection).doc(id).set({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)));
  }

  /// DELETE
  void deleteRecord(String uid, String collection, String id) {
    _commit(records(uid, collection).doc(id).delete());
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