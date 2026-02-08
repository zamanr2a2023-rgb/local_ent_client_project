import 'dart:developer' as developer;

import '../../../../core/data/firebase/realtime_db_service.dart';
import '../../domain/entities/driver_location.dart';
import '../../domain/repositories/driver_location_repository.dart';
import '../mappers/driver_location_realtime_db_mapper.dart';

class DriverLocationRepositoryImpl implements DriverLocationRepository {
  DriverLocationRepositoryImpl(this._realtimeDbService, this._mapper);

  final RealtimeDbService _realtimeDbService;
  final DriverLocationRealtimeDbMapper _mapper;
  static const _staleThreshold = Duration(minutes: 2);
  static const _locationCollection = 'driverLocations';

  @override
  Stream<DriverLocation?> watchLocation(String driverId) {
    final path = '$_locationCollection/$driverId';
    developer.log(
      'A iniciar stream de localização para o condutor $driverId em $path.',
      name: 'DriverLocationRepositoryImpl',
    );
    return _realtimeDbService.streamDriverLocation(driverId).map((payload) {
      if (payload == null) {
        developer.log(
          'Localização vazia para o condutor $driverId.',
          name: 'DriverLocationRepositoryImpl',
        );
        return null;
      }
      if (!_isValidPayload(payload)) {
        developer.log(
          'Payload de localização RTDB inválido para o condutor $driverId.',
          name: 'DriverLocationRepositoryImpl',
          level: 1000,
        );
        return null;
      }
      final location = _mapper.fromJson(payload);
      if (location == null) {
        developer.log(
          'Localização inválida para o condutor $driverId.',
          name: 'DriverLocationRepositoryImpl',
          level: 1000,
        );
        return null;
      }
      final lastUpdate = location.lastUpdatedAt ?? location.updatedAt;
      if (lastUpdate == null) {
        developer.log(
          'Localização sem timestamp para o condutor $driverId.',
          name: 'DriverLocationRepositoryImpl',
        );
        return location;
      }
      final now = DateTime.now();
      if (now.difference(lastUpdate) > _staleThreshold) {
        developer.log(
          'Localização do condutor $driverId está desatualizada '
          '(última: ${lastUpdate.toIso8601String()}, '
          'agora: ${now.toIso8601String()}).',
          name: 'DriverLocationRepositoryImpl',
        );
        return null;
      }
      return location;
    });
  }

  @override
  Future<void> updateLocation(String driverId, DriverLocation location) async {
    final path = '$_locationCollection/$driverId';
    developer.log(
      'A atualizar localização do condutor em $path via RTDB.',
      name: 'DriverLocationRepositoryImpl',
    );
    final payload = _mapper.toJson(location);
    if (!_isValidPayload(payload)) {
      developer.log(
        'CRITICAL: payload RTDB inválido para $driverId.',
        name: 'DriverLocationRepositoryImpl',
        level: 1000,
      );
      throw StateError('Payload RTDB inválido.');
    }
    await _realtimeDbService.setValue(
      path: path,
      value: payload,
    );
  }

  @override
  Future<void> clearLocation(String driverId) {
    final path = '$_locationCollection/$driverId';
    developer.log(
      'A limpar localização do condutor em $path.',
      name: 'DriverLocationRepositoryImpl',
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
