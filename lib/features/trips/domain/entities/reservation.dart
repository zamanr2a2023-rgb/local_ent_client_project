import 'reservation_status.dart';

class Reservation {
  final String id;
  final String clientId;
  final DateTime scheduledAt;
  final ReservationStatus status;
  final String? assignedDriverId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Reservation({
    required this.id,
    required this.clientId,
    required this.scheduledAt,
    required this.status,
    this.assignedDriverId,
    this.createdAt,
    this.updatedAt,
  });
}
