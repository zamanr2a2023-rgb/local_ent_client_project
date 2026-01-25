import 'dart:developer' as developer;

import '../../../trips/domain/entities/trip_state.dart';
import '../usecases/driver_location_streamer.dart';
import '../usecases/should_share_driver_location.dart';

class DriverLocationSharingCoordinator {
  DriverLocationSharingCoordinator({
    required DriverLocationStreamer streamer,
    required ShouldShareDriverLocation shouldShareDriverLocation,
  })  : _streamer = streamer,
        _shouldShareDriverLocation = shouldShareDriverLocation;

  final DriverLocationStreamer _streamer;
  final ShouldShareDriverLocation _shouldShareDriverLocation;

  static const _streamInterval = Duration(seconds: 30);
  static const _distanceThresholdMeters = 25;

  String? _driverId;
  bool _isAvailable = false;
  TripState? _tripState;

  bool get isStreaming => _streamer.isRunning;

  Future<void> setDriverContext(String driverId) async {
    _driverId = driverId;
    await _refreshStreaming();
  }

  Future<void> updateAvailability(bool isAvailable) async {
    _isAvailable = isAvailable;
    await _refreshStreaming();
  }

  Future<void> updateTripState(TripState? tripState) async {
    _tripState = tripState;
    await _refreshStreaming();
  }

  Future<void> stopAndReset() async {
    developer.log(
      'A terminar partilha de localização e a limpar contexto.',
      name: 'DriverLocationSharingCoordinator',
    );
    await _streamer.stop();
    _driverId = null;
    _isAvailable = false;
    _tripState = null;
  }

  Future<void> _refreshStreaming() async {
    final driverId = _driverId;
    if (driverId == null || driverId.isEmpty) {
      developer.log(
        'Sem driverId para coordenar partilha de localização.',
        name: 'DriverLocationSharingCoordinator',
      );
      return;
    }
    final shouldShare = _shouldShareDriverLocation(
      isAvailable: _isAvailable,
      tripState: _tripState,
    );
    developer.log(
      'Partilha de localização definida para $shouldShare.',
      name: 'DriverLocationSharingCoordinator',
    );
    if (shouldShare && !_streamer.isRunning) {
      await _streamer.start(
        driverId: driverId,
        interval: _streamInterval,
        distanceThresholdMeters: _distanceThresholdMeters,
      );
      return;
    }
    if (!shouldShare && _streamer.isRunning) {
      await _streamer.stop();
    }
  }
}
