import 'package:cloud_firestore/cloud_firestore.dart';

/// A FitLife user profile stored in Firestore at users/{uid}.
/// Passwords are never stored here; Firebase Authentication handles them.
class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final DateTime? createdAt;

  const UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
    };
  }

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      uid: id,
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}