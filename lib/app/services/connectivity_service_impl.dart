import 'dart:async';
import 'dart:developer';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../../core/services/connectivity_service.dart';

/// Implementation of [ConnectivityService] using connectivity_plus package.
///
/// Monitors device connectivity via platform channels and emits status changes.
/// Provides consistent interface for checking online/offline state.
final class ConnectivityServiceImpl implements ConnectivityService {
  ConnectivityServiceImpl() : _connectivity = Connectivity() {
    _initializeConnectivity();
  }

  final Connectivity _connectivity;
  final StreamController<bool> _connectivityController =
      StreamController<bool>.broadcast();

  bool _isOnline = true; // Assume online until proven otherwise

  @override
  bool get isOnline => _isOnline;

  @override
  Stream<bool> get onConnectivityChanged => _connectivityController.stream;

  Future<void> _initializeConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _updateConnectivity(result);
      _connectivity.onConnectivityChanged.listen(
        _updateConnectivity,
        onError: (error, stackTrace) {
          log(
            'ConnectivityServiceImpl: connectivity stream error.',
            name: 'ConnectivityServiceImpl',
            error: error,
            stackTrace: stackTrace,
          );
        },
      );
    } catch (error, stackTrace) {
      log(
        'ConnectivityServiceImpl: failed to initialize connectivity.',
        name: 'ConnectivityServiceImpl',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _updateConnectivity(List<ConnectivityResult> results) {
    // If any result is not "none", we consider ourselves online
    final wasOnline = _isOnline;
    _isOnline = !results.contains(ConnectivityResult.none);

    if (wasOnline != _isOnline) {
      log(
        'ConnectivityServiceImpl: connectivity changed isOnline=$_isOnline.',
        name: 'ConnectivityServiceImpl',
      );
      _connectivityController.add(_isOnline);
    }
  }

  void dispose() {
    _connectivityController.close();
  }
}
