import 'dart:developer' as developer;

import '../entities/driver_trip_filter.dart';
import '../entities/trip.dart';
import '../entities/trip_date_range.dart';
import '../repositories/trip_repository.dart';

class GetDriverTrips {
  GetDriverTrips(this._tripRepository);

  final TripRepository _tripRepository;

  Future<List<Trip>> call({
    required String driverId,
    TripDateRange? dateRange,
    DriverTripFilter? filter,
  }) async {
    developer.log(
      'A obter viagens do motorista $driverId.',
      name: 'GetDriverTrips',
    );
    return _tripRepository.fetchTripsForDriver(
      driverId: driverId,
      dateRange: dateRange,
      filter: filter,
    );
  }
}
