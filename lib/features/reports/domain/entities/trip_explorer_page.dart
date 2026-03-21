import 'trip_explorer_query.dart';
import 'trip_explorer_record.dart';

class TripExplorerPage {
  const TripExplorerPage({
    required this.records,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<TripExplorerRecord> records;
  final TripExplorerCursor? nextCursor;
  final bool hasMore;
}
