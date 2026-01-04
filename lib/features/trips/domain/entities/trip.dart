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

  Trip copyWith({
    String? driverId,
    String? vehicleId,
    TripStatus? status,
    DateTime? updatedAt,
    GeoPoint? pickup,
    GeoPoint? dropoff,
    int? estimatedFareCents,
    int? actualFareCents,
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
    );
  }
}
