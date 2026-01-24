import 'dart:async';
import 'dart:developer' as developer;

import 'package:connectivity_plus/connectivity_plus.dart';

import '../../services/connectivity_service.dart';

class ConnectivityPlusService implements ConnectivityService {
  ConnectivityPlusService(this._connectivity) {
    _subscription = _connectivity.onConnectivityChanged.listen(
      _handleConnectivityChange,
    );
    _refreshStatus();
  }

  final Connectivity _connectivity;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isOnline = true;

  @override
  bool get isOnline => _isOnline;

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  Future<void> _refreshStatus() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _handleConnectivityChange(result);
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao obter estado de conectividade: $error',
        name: 'ConnectivityPlusService',
        stackTrace: stackTrace,
      );
      _controller.add(_isOnline);
    }
  }

  void _handleConnectivityChange(List<ConnectivityResult> results) {
    final isOnline = results.any((result) => result != ConnectivityResult.none);
    if (_isOnline != isOnline) {
      developer.log(
        isOnline
            ? 'Ligação restaurada.'
            : 'Ligação à rede indisponível.',
        name: 'ConnectivityPlusService',
      );
    }
    _isOnline = isOnline;
    _controller.add(isOnline);
  }

  void dispose() {
    _subscription?.cancel();
    _controller.close();
  }
}
