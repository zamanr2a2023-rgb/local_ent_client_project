import 'geo_point.dart';
import 'trip_status.dart';

class Trip {
  const Trip({
    required this.id,
    required this.riderId,
    required this.status,
    required this.requestedAt,
    required this.updatedAt,
    required this.pickup,
    required this.dropoff,
    this.driverId,
    this.vehicleId,
    this.estimatedFareCents,
    this.actualFareCents,
    this.waitingMinutes = 0,
    this.tripDurationSeconds = 0,
    this.tripDistanceMeters = 0,
    this.routePoints = const [],
    this.fareMultiplier,
  });

  final String id;
  final String riderId;
  final String? driverId;
  final String? vehicleId;
  final TripStatus status;
  final DateTime requestedAt;
  final DateTime updatedAt;
  final GeoPoint pickup;
  final GeoPoint dropoff;
  final int? estimatedFareCents;
  final int? actualFareCents;
  final int waitingMinutes;
  final int tripDurationSeconds;
  final int tripDistanceMeters;
  final List<GeoPoint> routePoints;
  final double? fareMultiplier;

  Trip copyWith({
    String? driverId,
    String? vehicleId,
    TripStatus? status,
    DateTime? updatedAt,
    GeoPoint? pickup,
    GeoPoint? dropoff,
    int? estimatedFareCents,
    int? actualFareCents,
    int? waitingMinutes,
    int? tripDurationSeconds,
    int? tripDistanceMeters,
    List<GeoPoint>? routePoints,
    double? fareMultiplier,
  }) {
    return Trip(
      id: id,
      riderId: riderId,
      driverId: driverId ?? this.driverId,
      vehicleId: vehicleId ?? this.vehicleId,
      status: status ?? this.status,
      requestedAt: requestedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      pickup: pickup ?? this.pickup,
      dropoff: dropoff ?? this.dropoff,
      estimatedFareCents: estimatedFareCents ?? this.estimatedFareCents,
      actualFareCents: actualFareCents ?? this.actualFareCents,
      waitingMinutes: waitingMinutes ?? this.waitingMinutes,
      tripDurationSeconds: tripDurationSeconds ?? this.tripDurationSeconds,
      tripDistanceMeters: tripDistanceMeters ?? this.tripDistanceMeters,
      routePoints: routePoints ?? this.routePoints,
      fareMultiplier: fareMultiplier ?? this.fareMultiplier,
    );
  }
}
