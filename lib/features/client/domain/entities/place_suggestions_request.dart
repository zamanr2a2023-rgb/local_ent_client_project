import 'geo_coordinates.dart';

class PlaceSuggestionsRequest {
  const PlaceSuggestionsRequest({
    required this.query,
    required this.countryCode,
    required this.sessionToken,
    this.locationBias,
  });

  final String query;
  final String countryCode;
  final String sessionToken;
  final GeoCoordinates? locationBias;
}
