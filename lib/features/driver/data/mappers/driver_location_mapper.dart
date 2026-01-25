import '../../domain/entities/driver_location.dart';

class DriverLocationMapper {
  const DriverLocationMapper();

  DriverLocation? fromRealtimeMap(Map<String, dynamic> data) {
    final latitude = _asDouble(data['latitude'] ?? data['lat']);
    final longitude = _asDouble(data['longitude'] ?? data['lng']);
    if (latitude == null || longitude == null) {
      return null;
    }

    return DriverLocation(
      latitude: latitude,
      longitude: longitude,
      updatedAt: _asDateTime(data['updatedAt'] ?? data['timestamp']),
      lastUpdatedAt: _asDateTime(data['lastUpdatedAt']),
      heading: _asDouble(data['heading']),
      speed: _asDouble(data['speed']),
    );
  }

  Map<String, dynamic> toRealtimeMap(DriverLocation location) {
    return {
      'latitude': location.latitude,
      'longitude': location.longitude,
      if (location.heading != null) 'heading': location.heading,
      if (location.speed != null) 'speed': location.speed,
      if (location.updatedAt != null)
        'updatedAt': location.updatedAt!.millisecondsSinceEpoch,
      if (location.lastUpdatedAt != null)
        'lastUpdatedAt': location.lastUpdatedAt!.millisecondsSinceEpoch,
    };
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
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
      final millis = int.tryParse(value);
      if (millis != null) {
        return DateTime.fromMillisecondsSinceEpoch(millis);
      }
    }
    return null;
  }
}
