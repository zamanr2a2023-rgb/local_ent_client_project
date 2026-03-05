import '../../../../core/domain/entities/sort_order.dart';
import 'trip_date_range.dart';

enum DriverTripStatusFilter {
  all,
  completed,
  cancelled,
}

class DriverTripFilter {
  const DriverTripFilter({
    this.dateRange,
    this.status = DriverTripStatusFilter.all,
    this.sortOrder = SortOrder.descending,
  });

  final TripDateRange? dateRange;
  final DriverTripStatusFilter status;
  final SortOrder sortOrder;
}
