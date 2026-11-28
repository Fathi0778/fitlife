import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import '../core/utils/firebase_error_mapper.dart';
import '../services/connectivity_service.dart';
import '../services/sync_service.dart';

enum SyncStatus { synced, pending, offline, failed }

/// Combines network status with Firestore write tracking.
/// A network connection alone does not mean data is synced: "synced" is
/// only shown when no writes are still waiting for the server.
class SyncViewModel extends ChangeNotifier {
  SyncViewModel({ConnectivityService? connectivity, SyncService? syncService})
      : _connectivity = connectivity ?? ConnectivityService(),
        _sync = syncService ?? SyncService.instance {
    _pendingCount = _sync.pendingCount;
    _connectivity.isOnline().then(_setOnline);
    _subscriptions.addAll([
      _connectivity.onlineChanges.listen(_setOnline),
      _sync.pendingChanges.listen((count) {
        _pendingCount = count;
        notifyListeners();
      }),
      _sync.errors.listen((error) {
        _errorMessage = error is FirebaseException
            ? FirebaseErrorMapper.firestore(error)
            : 'Some changes could not be synced. Please try again.';
        notifyListeners();
      }),
    ]);
  }

  final ConnectivityService _connectivity;
  final SyncService _sync;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  bool _isOnline = true;
  int _pendingCount = 0;
  String? _errorMessage;

  bool get isOnline => _isOnline;
  int get pendingCount => _pendingCount;
  String? get errorMessage => _errorMessage;

  SyncStatus get status {
    if (_errorMessage != null) return SyncStatus.failed;
    if (!_isOnline) return SyncStatus.offline;
    if (_pendingCount > 0) return SyncStatus.pending;
    return SyncStatus.synced;
  }

  void dismissError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setOnline(bool online) {
    if (online == _isOnline) return;
    _isOnline = online;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}