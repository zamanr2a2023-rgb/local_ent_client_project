import 'dart:developer' as developer;

import '../../domain/entities/trips_status.dart';
import '../../domain/repositories/trips_repository.dart';

class TripsRepositoryImpl implements TripsRepository {
  @override
  Future<TripsStatus> fetchStatus() async {
    developer.log(
      'A carregar estado de viagens.',
      name: 'TripsRepositoryImpl',
    );
    return const TripsStatus(isAvailable: true);
  }
}
