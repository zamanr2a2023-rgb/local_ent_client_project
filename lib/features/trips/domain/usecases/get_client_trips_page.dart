import '../entities/client_trip_filter.dart';
import '../entities/trip_list_page.dart';
import '../repositories/trip_repository.dart';

class GetClientTripsPage {
  const GetClientTripsPage(this._tripRepository);

  final TripRepository _tripRepository;

  Future<TripListPage> call({
    required String clientId,
    ClientTripFilter? filter,
    String? cursorTripId,
    int pageSize = 20,
  }) {
    return _tripRepository.fetchTripsForClientPage(
      clientId: clientId,
      filter: filter,
      cursorTripId: cursorTripId,
      pageSize: pageSize,
    );
  }
}
