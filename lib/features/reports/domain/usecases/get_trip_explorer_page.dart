import '../entities/trip_explorer_page.dart';
import '../entities/trip_explorer_query.dart';
import '../repositories/trip_explorer_repository.dart';

class GetTripExplorerPage {
  GetTripExplorerPage(this._repository);

  final TripExplorerRepository _repository;

  Future<TripExplorerPage> call(TripExplorerQuery query) {
    return _repository.fetchPage(query);
  }
}
