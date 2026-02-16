import '../entities/trip_date_range.dart';
import '../entities/trip_list_page.dart';
import '../repositories/trip_repository.dart';

class GetOperationalTripsPage {
  const GetOperationalTripsPage(this._repository);

  final TripRepository _repository;

  Future<TripListPage> call({
    TripDateRange? dateRange,
    String? cursorTripId,
    int pageSize = 20,
  }) {
    return _repository.fetchOperationalTripsPage(
      dateRange: dateRange,
      cursorTripId: cursorTripId,
      pageSize: pageSize,
    );
  }
}
