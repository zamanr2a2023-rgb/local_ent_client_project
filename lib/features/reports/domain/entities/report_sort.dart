import '../../../../core/domain/entities/sort_order.dart';

enum ReportSortBy {
  totalCost,
  tripCount,
  totalDuration,
  label,
}

class ReportSort {
  const ReportSort({
    this.by = ReportSortBy.totalCost,
    this.order = SortOrder.descending,
  });

  final ReportSortBy by;
  final SortOrder order;
}
