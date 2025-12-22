import 'lat_lng.dart';

enum TripStatus {
  requested,
  accepted,
  arrived,
  started,
  completed,
  cancelled,
}

class Trip {
  const Trip({
    required this.id,
    required this.clientId,
    required this.driverId,
    required this.pickup,
    required this.destination,
    required this.status,
    required this.estimatedPrice,
    required this.distanceKm,
    required this.durationMinutes,
    required this.createdAt,
  });

  final String id;
  final String clientId;
  final String driverId;
  final LatLngEntity pickup;
  final LatLngEntity destination;
  final TripStatus status;
  final double estimatedPrice;
  final double distanceKm;
  final int durationMinutes;
  final DateTime createdAt;
}
