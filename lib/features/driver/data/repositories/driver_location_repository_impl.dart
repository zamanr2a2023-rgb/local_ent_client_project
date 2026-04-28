import '../../../../core/data/firebase/realtime_db_service.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/driver_location.dart';
import '../../domain/repositories/driver_location_repository.dart';
import '../mappers/driver_location_realtime_db_mapper.dart';

class DriverLocationRepositoryImpl implements DriverLocationRepository {
  DriverLocationRepositoryImpl(this._realtimeDbService, this._mapper);

  final RealtimeDbService _realtimeDbService;
  final DriverLocationRealtimeDbMapper _mapper;
  static const _staleThreshold = Duration(minutes: 2);
  static const _locationCollection = 'driverLocations';
  static const _logger = AppLogger('DriverLocationRepositoryImpl');

  @override
  Stream<DriverLocation?> watchLocation(String driverId) {
    final path = '$_locationCollection/$driverId';
    _logger.info(
      'A iniciar stream de localização para o condutor $driverId em $path.',
      driverId: driverId,
    );
    return _realtimeDbService.streamDriverLocation(driverId).map((payload) {
      if (payload == null) {
        _logger.debugSampled(
          'Localização vazia para o condutor $driverId.',
          sampleKey: 'empty_location:$driverId',
          sampleRate: 0.15,
          driverId: driverId,
        );
        return null;
      }
      if (!_isValidPayload(payload)) {
        _logger.error(
          'Payload de localização RTDB inválido para o condutor $driverId.',
          driverId: driverId,
        );
        return null;
      }
      final location = _mapper.fromJson(payload);
      if (location == null) {
        _logger.error(
          'Localização inválida para o condutor $driverId.',
          driverId: driverId,
        );
        return null;
      }
      final lastUpdate = location.lastUpdatedAt ?? location.updatedAt;
      if (lastUpdate == null) {
        _logger.warn(
          'Localização sem timestamp para o condutor $driverId.',
          driverId: driverId,
        );
        return location;
      }
      final now = DateTime.now();
      if (now.difference(lastUpdate) > _staleThreshold) {
        _logger.debugSampled(
          'Localização do condutor $driverId está desatualizada '
          '(última: ${lastUpdate.toIso8601String()}, '
          'agora: ${now.toIso8601String()}). A manter último ponto conhecido '
          'para acompanhamento visual.',
          sampleKey: 'stale_location:$driverId',
          sampleRate: 0.2,
          driverId: driverId,
        );
      }
      return location;
    });
  }

  @override
  Future<void> updateLocation(String driverId, DriverLocation location) async {
    final path = '$_locationCollection/$driverId';
    _logger.debugSampled(
      'A atualizar localização do condutor em $path via RTDB.',
      sampleKey: 'update_location:$driverId',
      sampleRate: 0.15,
      driverId: driverId,
    );
    final payload = _mapper.toJson(location);
    if (!_isValidPayload(payload)) {
      _logger.error(
        'CRITICAL: payload RTDB inválido para $driverId.',
        driverId: driverId,
      );
      throw StateError('Payload RTDB inválido.');
    }
    await _realtimeDbService.updateValue(
      path: path,
      value: payload,
    );
  }

  @override
  Future<void> clearLocation(String driverId) {
    final path = '$_locationCollection/$driverId';
    _logger.info(
      'A limpar localização do condutor em $path.',
      driverId: driverId,
    );
    return _realtimeDbService.clearValue(path: path);
  }

  bool _isValidPayload(Map<String, dynamic> payload) {
    final coordinates = payload['l'];
    if (coordinates is! List || coordinates.length < 2) {
      return false;
    }
    if (coordinates[0] is! num || coordinates[1] is! num) {
      return false;
    }
    final geohash = payload['g'];
    if (geohash is! String || geohash.isEmpty) {
      return false;
    }
    if (payload['ts'] is! num) {
      return false;
    }
    final heading = payload['heading'];
    if (heading != null && heading is! num) {
      return false;
    }
    final speed = payload['speed'];
    if (speed != null && speed is! num) {
      return false;
    }
    return true;
  }
}
