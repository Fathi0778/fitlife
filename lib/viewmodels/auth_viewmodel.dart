import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import '../core/utils/app_exception.dart';
import '../repositories/auth_repository.dart';

/// Holds the login state for the whole app and exposes actions
/// (register, login, reset password, logout) to the screens.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({AuthRepository? repository})
      : _repository = repository ?? AuthRepository() {
    _subscription = _repository.userChanges.listen((user) {
      _user = user;
      _isInitialised = true;
      notifyListeners();
    });
  }

  final AuthRepository _repository;
  StreamSubscription<User?>? _subscription;

  User? _user;
  bool _isInitialised = false;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isInitialised => _isInitialised;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get displayName => _user?.displayName?.trim() ?? '';
  String get email => _user?.email ?? '';
  DateTime? get createdAt => _user?.metadata.creationTime;

  String get firstName {
    final name = displayName;
    return name.isEmpty ? '' : name.split(' ').first;
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _run(() => _repository.register(
          fullName: fullName.trim(),
          email: email.trim(),
          password: password,
        ));
  }

  Future<bool> login({required String email, required String password}) {
    return _run(() => _repository.login(email: email.trim(), password: password));
  }

  Future<bool> sendPasswordReset(String email) {
    return _run(() => _repository.sendPasswordReset(email.trim()));
  }

  Future<void> logout() async {
    await _run(_repository.logout);
  }
  
  Future<bool> deleteAccount(String password) {
    return _run(() => _repository.deleteAccount(password));
  }

  /// Shared logic: shows loading, blocks double-taps, stores errors.
  Future<bool> _run(Future<void> Function() action) async {
    if (_isLoading) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}