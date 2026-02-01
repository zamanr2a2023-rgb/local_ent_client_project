import 'geohash_encoder.dart';

class GeoHashQueryBounds {
  const GeoHashQueryBounds({
    required this.start,
    required this.end,
    required this.hash,
    required this.precision,
  });

  final String start;
  final String end;
  final String hash;
  final int precision;

  factory GeoHashQueryBounds.fromCoordinates({
    required double latitude,
    required double longitude,
    required double radiusKm,
    GeoHashEncoder encoder = const GeoHashEncoder(),
  }) {
    final precision = encoder.precisionForRadiusKm(radiusKm);
    final hash = encoder.encode(
      latitude: latitude,
      longitude: longitude,
      precision: precision,
    );
    return GeoHashQueryBounds(
      start: hash,
      end: '$hash\uf8ff',
      hash: hash,
      precision: precision,
    );
  }
}
