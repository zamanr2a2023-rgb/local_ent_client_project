import 'dart:developer' as developer;

import '../entities/operational_trip_filter.dart';
import '../entities/trip.dart';
import '../entities/trip_date_range.dart';
import '../repositories/trip_repository.dart';

class GetOperationalTrips {
  const GetOperationalTrips(this._repository);

  final TripRepository _repository;

  Future<List<Trip>> call({
    TripDateRange? dateRange,
    OperationalTripFilter? filter,
  }) {
    developer.log(
      'A carregar viagens operacionais.',
      name: 'GetOperationalTrips',
    );
    return _repository.fetchOperationalTrips(
      dateRange: dateRange,
      filter: filter,
    );
  }
}
