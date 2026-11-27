import 'package:firebase_auth/firebase_auth.dart';
import '../core/utils/app_exception.dart';
import '../core/utils/firebase_error_mapper.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

/// Combines Firebase Authentication and Firestore for account features,
/// and converts Firebase errors into friendly AppExceptions.
class AuthRepository {
  AuthRepository({
    AuthService? authService,
    FirestoreService? firestoreService,
  })  : _authService = authService ?? AuthService(),
        _firestoreService = firestoreService ?? FirestoreService();

  final AuthService _authService;
  final FirestoreService _firestoreService;

  Stream<User?> get userChanges => _authService.userChanges();

  User? get currentUser => _authService.currentUser;

  /// Creates the login account, saves the name, then creates the
  /// user's profile document in Firestore.
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final credential = await _authService.register(email, password);
      final user = credential.user;
      if (user == null) {
        throw const AppException('Registration failed. Please try again.');
      }
      await _authService.updateDisplayName(fullName);
      await _firestoreService.createUserProfile(
        UserModel(uid: user.uid, fullName: fullName, email: email),
      );
    });
  }

  Future<void> login({required String email, required String password}) {
    return _guard(() => _authService.login(email, password));
  }

  Future<void> sendPasswordReset(String email) {
    return _guard(() => _authService.sendPasswordReset(email));
  }

  Future<void> logout() => _guard(_authService.logout);

  /// Runs a Firebase call and turns any error into an AppException.
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on AppException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AppException(FirebaseErrorMapper.auth(e));
    } on FirebaseException catch (e) {
      throw AppException(FirebaseErrorMapper.firestore(e));
    } catch (_) {
      throw const AppException('Something went wrong. Please try again.');
    }
  }
}