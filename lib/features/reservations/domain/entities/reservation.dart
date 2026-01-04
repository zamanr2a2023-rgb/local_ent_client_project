import '../../../trips/domain/entities/geo_point.dart';

class Reservation {
  const Reservation({
    required this.id,
    required this.riderId,
    required this.scheduledAt,
    required this.pickup,
    required this.dropoff,
    this.notes,
    this.tripId,
  });

  final String id;
  final String riderId;
  final DateTime scheduledAt;
  final GeoPoint pickup;
  final GeoPoint dropoff;
  final String? notes;
  final String? tripId;

  Reservation copyWith({
    DateTime? scheduledAt,
    GeoPoint? pickup,
    GeoPoint? dropoff,
    String? notes,
    String? tripId,
  }) {
    return Reservation(
      id: id,
      riderId: riderId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      pickup: pickup ?? this.pickup,
      dropoff: dropoff ?? this.dropoff,
      notes: notes ?? this.notes,
      tripId: tripId ?? this.tripId,
    );
  }
}
