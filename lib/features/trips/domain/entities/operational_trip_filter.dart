import '../../../../core/domain/entities/sort_order.dart';
import 'trip_date_range.dart';

enum OperationalTripStatusFilter {
  all,
  open,
  finalized,
  cancelled,
  noDriversAvailable,
}

class OperationalTripFilter {
  const OperationalTripFilter({
    this.dateRange,
    this.status = OperationalTripStatusFilter.all,
    this.sortOrder = SortOrder.descending,
  });

  final TripDateRange? dateRange;
  final OperationalTripStatusFilter status;
  final SortOrder sortOrder;
}
