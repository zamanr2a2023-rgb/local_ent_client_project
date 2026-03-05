import '../../../../core/domain/entities/sort_order.dart';
import 'reservation_status.dart';
import 'trip_date_range.dart';

enum ClientReservationScopeFilter {
  all,
  upcoming,
  past,
}

class ClientReservationFilter {
  const ClientReservationFilter({
    this.dateRange,
    this.status,
    this.scope = ClientReservationScopeFilter.all,
    this.sortOrder = SortOrder.descending,
  });

  final TripDateRange? dateRange;
  final ReservationStatus? status;
  final ClientReservationScopeFilter scope;
  final SortOrder sortOrder;
}
