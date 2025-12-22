import '../entities/map_availability.dart';

abstract class MapAvailabilityRepository {
  Future<MapAvailability> fetchAvailability();
}
