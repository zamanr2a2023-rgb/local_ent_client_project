import 'dart:developer' as developer;

import '../../../../core/data/firebase/realtime_db_service.dart';
import '../../domain/entities/driver_location.dart';
import '../../domain/repositories/driver_location_repository.dart';
import '../mappers/driver_location_mapper.dart';

class DriverLocationRepositoryImpl implements DriverLocationRepository {
  DriverLocationRepositoryImpl(this._realtimeDbService, this._mapper);

  final RealtimeDbService _realtimeDbService;
  final DriverLocationMapper _mapper;

  @override
  Stream<DriverLocation?> watchLocation(String driverId) {
    developer.log(
      'A iniciar stream de localização para o condutor $driverId.',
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
      final location = _mapper.fromRealtimeMap(payload);
      if (location == null) {
        developer.log(
          'Dados de localização inválidos para o condutor $driverId.',
          name: 'DriverLocationRepositoryImpl',
        );
      }
      return location;
    });
  }

  @override
  Future<void> updateLocation(String driverId, DriverLocation location) {
    final path = 'driverLocations/$driverId';
    developer.log(
      'A atualizar localização do condutor em $path.',
      name: 'DriverLocationRepositoryImpl',
    );
    return _realtimeDbService.setValue(
      path: path,
      value: _mapper.toRealtimeMap(location),
    );
  }
}
