import '../entities/trip_explorer_dataset.dart';
import '../entities/trip_explorer_query.dart';
import '../repositories/trip_explorer_repository.dart';

class GetTripExplorerDataset {
  const GetTripExplorerDataset(this._repository);

  final TripExplorerRepository _repository;

  Future<TripExplorerDataset> call(
    TripExplorerQuery query, {
    required int maxRecords,
  }) {
    return _repository.fetchDataset(query, maxRecords: maxRecords);
  }
}
