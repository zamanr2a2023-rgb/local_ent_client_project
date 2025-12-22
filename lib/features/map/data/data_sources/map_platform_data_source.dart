import '../../domain/entities/map_availability.dart';

abstract class MapPlatformDataSource {
  Future<MapAvailability> fetchAvailability();
}
