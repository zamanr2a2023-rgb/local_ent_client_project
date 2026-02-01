import 'client_trip_status.dart';
import 'trip_date_range.dart';

class ClientTripFilter {
  final ClientTripStatus? status;
  final TripDateRange? dateRange;

  const ClientTripFilter({this.status, this.dateRange});
}
