import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Monitors device network connectivity and exposes an online/offline stream.
class ConnectivityMonitor {
  ConnectivityMonitor({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isOnline = true;

  final _onlineController = StreamController<bool>.broadcast();

  /// Emits `true` when network is available, `false` when lost.
  Stream<bool> get onlineStream => _onlineController.stream;
  bool get isOnline => _isOnline;

  /// Call once during app init (after DI is ready).
  Future<void> init() async {
    final initial = await _connectivity.checkConnectivity();
    _handleResults(initial);

    _subscription = _connectivity.onConnectivityChanged.listen(_handleResults);
  }

  void _handleResults(List<ConnectivityResult> results) {
    final nowOnline = results.any((r) => r != ConnectivityResult.none);

    if (nowOnline == _isOnline) return;
    _isOnline = nowOnline;
    _onlineController.add(_isOnline);
  }

  void dispose() {
    _subscription?.cancel();
    _onlineController.close();
  }
}
