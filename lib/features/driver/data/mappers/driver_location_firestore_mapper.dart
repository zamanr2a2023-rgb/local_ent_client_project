import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/driver_location.dart';

class DriverLocationFirestoreMapper {
  const DriverLocationFirestoreMapper();

  DriverLocation? fromJson(Map<String, dynamic> data) {
    final latitude = _asDouble(data['latitude'] ?? data['lat']);
    final longitude = _asDouble(data['longitude'] ?? data['lng']);
    if (latitude == null || longitude == null) {
      return null;
    }

    return DriverLocation(
      latitude: latitude,
      longitude: longitude,
      updatedAt: _asDateTime(data['updatedAt']),
      lastUpdatedAt: _asDateTime(data['lastUpdatedAt']),
      heading: _asDouble(data['heading']),
      speed: _asDouble(data['speed']),
    );
  }

  Map<String, dynamic> toJson({
    required DriverLocation location,
    required String geohash,
    required GeoPoint position,
    bool? isAvailable,
    bool? isActive,
    bool? availability,
  }) {
    final data = <String, dynamic>{
      'latitude': location.latitude,
      'longitude': location.longitude,
      'position': position,
      'geohash': geohash,
    };
    if (location.heading != null) {
      data['heading'] = location.heading;
    }
    if (location.speed != null) {
      data['speed'] = location.speed;
    }
    if (location.updatedAt != null) {
      data['updatedAt'] = Timestamp.fromDate(location.updatedAt!);
    }
    if (location.lastUpdatedAt != null) {
      data['lastUpdatedAt'] = Timestamp.fromDate(location.lastUpdatedAt!);
    }
    if (isAvailable != null) {
      data['isAvailable'] = isAvailable;
    }
    if (isActive != null) {
      data['isActive'] = isActive;
    }
    if (availability != null) {
      data['availability'] = availability;
    }
    return data;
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
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
