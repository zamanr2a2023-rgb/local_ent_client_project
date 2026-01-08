import '../../../trips/domain/entities/geo_point.dart';

enum ReservationStatus { scheduled, dispatched, completed, failed }

class Reservation {
  const Reservation({
    required this.id,
    required this.riderId,
    required this.scheduledAt,
    required this.pickup,
    required this.dropoff,
    this.status = ReservationStatus.scheduled,
    this.notes,
    this.tripId,
  });

  final String id;
  final String riderId;
  final DateTime scheduledAt;
  final GeoPoint pickup;
  final GeoPoint dropoff;
  final ReservationStatus status;
  final String? notes;
  final String? tripId;

  Reservation copyWith({
    DateTime? scheduledAt,
    GeoPoint? pickup,
    GeoPoint? dropoff,
    ReservationStatus? status,
    String? notes,
    String? tripId,
  }) {
    return Reservation(
      id: id,
      riderId: riderId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      pickup: pickup ?? this.pickup,
      dropoff: dropoff ?? this.dropoff,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      tripId: tripId ?? this.tripId,
    );
  }
}
