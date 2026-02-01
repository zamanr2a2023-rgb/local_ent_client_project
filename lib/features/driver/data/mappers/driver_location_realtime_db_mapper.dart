import '../../../../core/data/geo/geohash_encoder.dart';
import '../../domain/entities/driver_location.dart';

class DriverLocationRealtimeDbMapper {
  const DriverLocationRealtimeDbMapper();

  static const _geohashPrecision = 9;

  DriverLocation? fromJson(Map<String, dynamic> data) {
    final listCoordinates = data['l'];
    final arrayLatitude = _asListCoordinate(listCoordinates, index: 0);
    final arrayLongitude = _asListCoordinate(listCoordinates, index: 1);
    final latitude =
        arrayLatitude ?? _asDouble(data['lat'] ?? data['latitude']);
    final longitude =
        arrayLongitude ?? _asDouble(data['lng'] ?? data['longitude']);
    if (latitude == null || longitude == null) {
      return null;
    }

    return DriverLocation(
      latitude: latitude,
      longitude: longitude,
      updatedAt: _asDateTime(data['ts'] ?? data['updatedAt']),
      heading: _asDouble(data['heading']),
      speed: _asDouble(data['speed']),
    );
  }

  Map<String, dynamic> toJson(DriverLocation location) {
    final updatedAt =
        location.updatedAt ?? location.lastUpdatedAt ?? DateTime.now();
    final geohash = const GeoHashEncoder()
        .encode(
          latitude: location.latitude,
          longitude: location.longitude,
          precision: _geohashPrecision,
        )
        .toLowerCase();
    final data = <String, dynamic>{
      'l': <double>[location.latitude, location.longitude],
      'g': geohash,
      'ts': updatedAt.millisecondsSinceEpoch,
    };
    if (location.heading != null) {
      data['heading'] = location.heading;
    }
    if (location.speed != null) {
      data['speed'] = location.speed;
    }
    return data;
  }

  double? _asListCoordinate(Object? value, {required int index}) {
    if (value is List && value.length > index) {
      return _asDouble(value[index]);
    }
    return null;
  }

  double? _asDouble(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  DateTime? _asDateTime(Object? value) {
    if (value is DateTime) {
      return value;
    }
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    if (value is String) {
      final timestamp = int.tryParse(value);
      if (timestamp != null) {
        return DateTime.fromMillisecondsSinceEpoch(timestamp);
      }
      return DateTime.tryParse(value);
    }
    return null;
  }
}
