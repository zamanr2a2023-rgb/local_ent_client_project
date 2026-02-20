import 'reservation_status.dart';
import 'trip_location.dart';
import 'trip_transport_type.dart';
import 'reservation_recurrence_metadata.dart';

class Reservation {
  final String id;
  final String clientId;
  final DateTime scheduledAt;
  final ReservationStatus status;
  final TripLocation pickup;
  final TripLocation destination;
  final TripTransportType transportType;
  final String? assignedDriverId;
  final ReservationRecurrenceMetadata? recurrence;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Reservation({
    required this.id,
    required this.clientId,
    required this.scheduledAt,
    required this.status,
    required this.pickup,
    required this.destination,
    required this.transportType,
    this.assignedDriverId,
    this.recurrence,
    this.createdAt,
    this.updatedAt,
  });

  bool get isRecurring => recurrence != null;
}
