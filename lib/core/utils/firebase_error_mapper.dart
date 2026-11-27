import 'package:firebase_auth/firebase_auth.dart';

/// Converts Firebase error codes into clear messages for users,
/// so raw Firebase exceptions are never shown in the app.
class FirebaseErrorMapper {
  FirebaseErrorMapper._();

  static String auth(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'No internet connection. Please check your connection and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'operation-not-allowed':
        return 'Email and password sign-in is not enabled.';
            case 'requires-recent-login':
        return 'For security, please log out, log in again and try once more.';
      case 'no-current-user':
        return 'No user is currently logged in.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }

  static String firestore(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'You do not have permission to access this data.';
      case 'unavailable':
        return 'You need an internet connection to complete this action.';
      case 'not-found':
        return 'The requested record could not be found.';
      default:
        return 'Something went wrong while saving your data. Please try again.';
    }
  }
}