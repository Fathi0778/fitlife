import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../services/connectivity_service.dart';

/// Tells screens whether the phone is currently online or offline.
class ConnectivityViewModel extends ChangeNotifier {
  ConnectivityViewModel({ConnectivityService? service})
      : _service = service ?? ConnectivityService() {
    _service.isOnline().then(_update);
    _subscription = _service.onlineChanges.listen(_update);
  }

  final ConnectivityService _service;
  StreamSubscription<bool>? _subscription;
  bool _isOnline = true;

  bool get isOnline => _isOnline;

  void _update(bool online) {
    if (online == _isOnline) return;
    _isOnline = online;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}