import '../../../../core/domain/entities/sort_order.dart';
import 'client_trip_status.dart';
import 'trip_date_range.dart';

class ClientTripFilter {
  final ClientTripStatus? status;
  final TripDateRange? dateRange;
  final SortOrder sortOrder;

  const ClientTripFilter({
    this.status,
    this.dateRange,
    this.sortOrder = SortOrder.descending,
  });
}
