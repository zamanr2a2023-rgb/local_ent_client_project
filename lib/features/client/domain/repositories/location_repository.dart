import '../entities/geo_coordinates.dart';

abstract class LocationRepository {
  Future<GeoCoordinates> fetchCurrentLocation();
  Future<GeoCoordinates?> fetchCurrentLocationIfAuthorized();
}
