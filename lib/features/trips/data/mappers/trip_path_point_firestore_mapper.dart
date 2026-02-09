import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/trip_path_point.dart';

class TripPathPointFirestoreMapper {
  const TripPathPointFirestoreMapper();

  static const int _pathPointTtlDays = 30;

  Map<String, dynamic> toJson(TripPathPoint point) {
    return {
      'latitude': point.latitude,
      'longitude': point.longitude,
      'timestamp': Timestamp.fromDate(point.timestamp),
      'pathPointExpiresAt': Timestamp.fromDate(
        DateTime.now().add(const Duration(days: _pathPointTtlDays)),
      ),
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
