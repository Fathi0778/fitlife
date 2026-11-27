import 'dart:async';

/// Tracks writes that have been saved on the phone but not yet confirmed
/// by the Firebase server. Used by the sync status banner.
class SyncService {
  SyncService._();

  static final SyncService instance = SyncService._();

  int _pendingCount = 0;
  final _pendingController = StreamController<int>.broadcast();
  final _errorController = StreamController<Object>.broadcast();

  int get pendingCount => _pendingCount;

  /// Emits the number of writes still waiting for the server.
  Stream<int> get pendingChanges => _pendingController.stream;

  /// Emits when the server rejects a write (e.g. security rules).
  Stream<Object> get errors => _errorController.stream;

  /// Counts the write as pending until the server confirms or rejects it.
  /// We do NOT await it, so the app never waits on the network.
  void track(Future<void> write) {
    _pendingCount++;
    _pendingController.add(_pendingCount);
    write.then<void>(
      (_) => _finish(),
      onError: (Object error) {
        _finish();
        _errorController.add(error);
      },
    );
  }

  void _finish() {
    if (_pendingCount > 0) _pendingCount--;
    _pendingController.add(_pendingCount);
  }
}