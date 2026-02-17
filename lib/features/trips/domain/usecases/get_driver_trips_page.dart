import '../entities/trip_date_range.dart';
import '../entities/trip_list_page.dart';
import '../repositories/trip_repository.dart';

class GetDriverTripsPage {
  const GetDriverTripsPage(this._tripRepository);

  final TripRepository _tripRepository;

  Future<TripListPage> call({
    required String driverId,
    TripDateRange? dateRange,
    String? cursorTripId,
    int pageSize = 20,
  }) {
    return _tripRepository.fetchTripsForDriverPage(
      driverId: driverId,
      dateRange: dateRange,
      cursorTripId: cursorTripId,
      pageSize: pageSize,
    );
  }
}
