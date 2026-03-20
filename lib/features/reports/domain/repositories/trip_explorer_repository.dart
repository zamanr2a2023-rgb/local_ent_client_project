import '../entities/trip_explorer_page.dart';
import '../entities/trip_explorer_query.dart';

abstract class TripExplorerRepository {
  Future<TripExplorerPage> fetchPage(TripExplorerQuery query);
}
