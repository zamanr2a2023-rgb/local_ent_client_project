import 'trip_explorer_record.dart';

class TripExplorerDataset {
  const TripExplorerDataset({
    required this.records,
    required this.isComplete,
  });

  final List<TripExplorerRecord> records;
  final bool isComplete;
}
