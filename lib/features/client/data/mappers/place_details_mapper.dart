import '../../domain/entities/place_details.dart';

class PlaceDetailsMapper {
  const PlaceDetailsMapper();

  PlaceDetails fromJson(Map<String, dynamic> json) {
    final geometry = json['geometry'] as Map<String, dynamic>;
    final location = geometry['location'] as Map<String, dynamic>;
    return PlaceDetails(
      latitude: (location['lat'] as num).toDouble(),
      longitude: (location['lng'] as num).toDouble(),
      formattedAddress: json['formatted_address'] as String,
    );
  }
}
