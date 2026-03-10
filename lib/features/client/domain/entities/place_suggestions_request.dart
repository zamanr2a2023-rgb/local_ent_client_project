import 'geo_coordinates.dart';

class PlaceSuggestionsRequest {
  const PlaceSuggestionsRequest({
    required this.query,
    required this.countryCodes,
    required this.sessionToken,
    this.locationBias,
  }) : assert(
         countryCodes.length > 0,
         'PlaceSuggestionsRequest requires at least one country code.',
       );

  final String query;
  final List<String> countryCodes;
  final String sessionToken;
  final GeoCoordinates? locationBias;
}
