import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

/// Provides the logged-in user's Firestore profile (name, email).
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({required String uid, AuthRepository? repository})
      : _uid = uid,
        _repository = repository ?? AuthRepository() {
    _subscription = _repository.watchProfile(uid).listen(
      (profile) {
        _profile = profile;
        _isLoaded = true;
        notifyListeners();
      },
      onError: (Object _) {
        _isLoaded = true;
        notifyListeners();
      },
    );
  }

  final String _uid;
  final AuthRepository _repository;
  StreamSubscription<UserModel?>? _subscription;

  UserModel? _profile;
  bool _isLoaded = false;

  UserModel? get profile => _profile;
  bool get isLoaded => _isLoaded;

  String get fullName => _profile?.fullName.trim() ?? '';

  String get firstName {
    final name = fullName;
    return name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;
  }

  void updateName(String fullName) {
    _repository.updateName(_uid, fullName.trim());
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}