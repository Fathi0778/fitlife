import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

/// The only class that talks directly to Cloud Firestore.
/// Health record methods are added in later phases.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// users/{uid}: every user's data lives under their own document.
  DocumentReference<Map<String, dynamic>> userDoc(String uid) {
    return _db.collection('users').doc(uid);
  }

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
}