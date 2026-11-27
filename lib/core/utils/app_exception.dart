/// A friendly error the UI can show directly to the user.
/// Raw Firebase errors are converted into this in the repositories.
class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => message;
}