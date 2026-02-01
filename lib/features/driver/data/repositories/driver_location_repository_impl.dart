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
      final location = payload == null ? null : _mapper.fromJson(payload);
      if (location == null) {
        developer.log(
          'Localização vazia para o condutor $driverId.',
          name: 'DriverLocationRepositoryImpl',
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
    await _realtimeDbService.setValue(
      path: path,
      value: _mapper.toJson(location),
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
}
