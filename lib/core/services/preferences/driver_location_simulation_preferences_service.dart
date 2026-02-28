import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../logging/app_logger.dart';

class DriverLocationSimulationPreferencesService {
  DriverLocationSimulationPreferencesService();

  static const String _enabledKey = 'dev_driver_location_simulation_enabled';
  static const AppLogger _logger = AppLogger(
    'DriverLocationSimulationPreferencesService',
  );

  final StreamController<bool> _changesController =
      StreamController<bool>.broadcast();

  bool? _cachedEnabled;
  bool _isDisposed = false;

  Future<bool> read() async {
    if (_cachedEnabled != null) {
      return _cachedEnabled!;
    }
    final preferences = await SharedPreferences.getInstance();
    final enabled = preferences.getBool(_enabledKey) ?? false;
    _cachedEnabled = enabled;
    _logger.info(
      'Preferência de simulação de localização carregada: $enabled.',
    );
    return enabled;
  }

  Future<void> write(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_enabledKey, enabled);
    _cachedEnabled = enabled;
    _logger.info(
      'Preferência de simulação de localização atualizada: $enabled.',
    );
    if (!_isDisposed) {
      _changesController.add(enabled);
    }
  }

  Stream<bool> watch() async* {
    yield await read();
    yield* _changesController.stream.distinct();
  }

  void dispose() {
    if (_isDisposed) {
      return;
    }
    _isDisposed = true;
    _changesController.close();
  }
}
