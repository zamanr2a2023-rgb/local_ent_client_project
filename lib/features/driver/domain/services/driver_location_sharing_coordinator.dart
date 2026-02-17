import '../../../../core/logging/app_logger.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../repositories/driver_presence_store.dart';
import '../usecases/driver_location_streamer.dart';
import '../usecases/should_share_driver_location.dart';

class DriverLocationSharingCoordinator {
  DriverLocationSharingCoordinator({
    required DriverLocationStreamer streamer,
    required ShouldShareDriverLocation shouldShareDriverLocation,
    required DriverPresenceStore presenceStore,
  }) : _streamer = streamer,
       _shouldShareDriverLocation = shouldShareDriverLocation,
       _presenceStore = presenceStore;

  final DriverLocationStreamer _streamer;
  final ShouldShareDriverLocation _shouldShareDriverLocation;
  final DriverPresenceStore _presenceStore;

  static const _idleStreamInterval = Duration(seconds: 45);
  static const _idleDistanceThresholdMeters = 50;
  static const _highFidelityStreamInterval = Duration(seconds: 30);
  static const _highFidelityDistanceThresholdMeters = 25;
  static const _logger = AppLogger('DriverLocationSharingCoordinator');

  String? _driverId;
  bool _isAvailable = false;
  TripState? _tripState;
  Duration? _activeStreamInterval;
  int? _activeDistanceThresholdMeters;
  bool? _activeHighFidelityMode;

  bool get isStreaming => _streamer.isRunning;

  Future<void> setDriverContext(String driverId) async {
    _driverId = driverId;
    await _presenceStore.startSession(
      driverId: driverId,
      isAvailable: _isAvailable,
    );
    await _refreshStreaming();
  }

  Future<void> updateAvailability(bool isAvailable) async {
    _isAvailable = isAvailable;
    final driverId = _driverId;
    if (driverId != null && driverId.isNotEmpty) {
      await _presenceStore.syncAvailability(
        driverId: driverId,
        isAvailable: isAvailable,
      );
    }
    await _refreshStreaming();
  }

  Future<void> updateTripState(TripState? tripState) async {
    _tripState = tripState;
    await _refreshStreaming();
  }

  Future<void> stopAndReset() async {
    _logger.info(
      'A terminar partilha de localização e a limpar contexto.',
      driverId: _driverId,
    );
    final driverId = _driverId;
    if (driverId != null && driverId.isNotEmpty) {
      await _presenceStore.stopSession(driverId);
    }
    await _streamer.stop();
    _driverId = null;
    _isAvailable = false;
    _tripState = null;
    _activeStreamInterval = null;
    _activeDistanceThresholdMeters = null;
    _activeHighFidelityMode = null;
  }

  Future<void> _refreshStreaming() async {
    final driverId = _driverId;
    if (driverId == null || driverId.isEmpty) {
      _logger.warn(
        'Sem driverId para coordenar partilha de localização.',
      );
      return;
    }
    final shouldShare = _shouldShareDriverLocation(
      isAvailable: _isAvailable,
      tripState: _tripState,
    );
    final isHighFidelityMode = _isHighFidelityTripState(_tripState);
    final streamInterval = isHighFidelityMode
        ? _highFidelityStreamInterval
        : _idleStreamInterval;
    final distanceThresholdMeters = isHighFidelityMode
        ? _highFidelityDistanceThresholdMeters
        : _idleDistanceThresholdMeters;
    _logger.debug(
      'Partilha de localização definida para $shouldShare.',
      driverId: driverId,
    );
    if (shouldShare && !_streamer.isRunning) {
      await _streamer.start(
        driverId: driverId,
        interval: streamInterval,
        distanceThresholdMeters: distanceThresholdMeters,
        isHighFidelityMode: isHighFidelityMode,
      );
      _activeStreamInterval = streamInterval;
      _activeDistanceThresholdMeters = distanceThresholdMeters;
      _activeHighFidelityMode = isHighFidelityMode;
      return;
    }
    if (shouldShare && _streamer.isRunning) {
      final changedProfile =
          _activeStreamInterval != streamInterval ||
          _activeDistanceThresholdMeters != distanceThresholdMeters ||
          _activeHighFidelityMode != isHighFidelityMode;
      if (changedProfile) {
        _logger.info(
          'Perfil de stream alterado. Reiniciar stream para aplicar nova cadência.',
          driverId: driverId,
        );
        await _streamer.stop();
        await _streamer.start(
          driverId: driverId,
          interval: streamInterval,
          distanceThresholdMeters: distanceThresholdMeters,
          isHighFidelityMode: isHighFidelityMode,
        );
        _activeStreamInterval = streamInterval;
        _activeDistanceThresholdMeters = distanceThresholdMeters;
        _activeHighFidelityMode = isHighFidelityMode;
      }
      return;
    }
    if (!shouldShare && _streamer.isRunning) {
      await _streamer.stop();
      _activeStreamInterval = null;
      _activeDistanceThresholdMeters = null;
      _activeHighFidelityMode = null;
    }
  }

  bool _isHighFidelityTripState(TripState? state) {
    if (state == null) {
      return false;
    }
    switch (state) {
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.driverArrived:
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
        return true;
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverDeclined:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
      case TripState.completed:
      case TripState.chargeApplied:
        return false;
    }
  }
}
