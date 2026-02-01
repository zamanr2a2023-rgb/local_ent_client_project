import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/trip_path_point.dart';

class TripPathPointFirestoreMapper {
  const TripPathPointFirestoreMapper();

  Map<String, dynamic> toJson(TripPathPoint point) {
    return {
      'latitude': point.latitude,
      'longitude': point.longitude,
      'timestamp': Timestamp.fromDate(point.timestamp),
    };
  }

  TripPathPoint? fromJson(Map<String, dynamic> json) {
    final latitude = json['latitude'];
    final longitude = json['longitude'];
    if (latitude is! num || longitude is! num) {
      return null;
    }
    final timestamp = _mapDate(json['timestamp']);
    if (timestamp == null) {
      return null;
    }
    return TripPathPoint(
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      timestamp: timestamp,
    );
  }

  DateTime? _mapDate(Object? value) {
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
