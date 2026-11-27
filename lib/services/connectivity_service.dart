import 'package:connectivity_plus/connectivity_plus.dart';

/// Reports whether the phone has a network connection (Wi-Fi or mobile).
/// Note: this only means a network is available. Whether data has actually
/// synced with Firebase is checked separately using Firestore metadata.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Future<bool> isOnline() async {
    return _hasConnection(await _connectivity.checkConnectivity());
  }

  Stream<bool> get onlineChanges {
    return _connectivity.onConnectivityChanged.map(_hasConnection);
  }

  bool _hasConnection(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}