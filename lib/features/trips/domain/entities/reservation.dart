import 'reservation_source.dart';
import 'reservation_status.dart';
import 'trip_location.dart';
import 'trip_transport_type.dart';

class Reservation {
  final String id;
  final ReservationSource source;
  final String clientId;
  final String assignedDriverId;
  final DateTime scheduledAt;
  final ReservationStatus status;
  final TripLocation pickup;
  final TripLocation destination;
  final TripTransportType transportType;
  final String? createdByUserId;
  final String? createdByRole;
  final String? vehicleId;
  final String? packageId;
  final String? packageBookingId;
  final String? packageLegType;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Reservation({
    required this.id,
    required this.source,
    required this.clientId,
    required this.assignedDriverId,
    required this.scheduledAt,
    required this.status,
    required this.pickup,
    required this.destination,
    required this.transportType,
    this.createdByUserId,
    this.createdByRole,
    this.vehicleId,
    this.packageId,
    this.packageBookingId,
    this.packageLegType,
    this.createdAt,
    this.updatedAt,
  });

  bool get isInternalStaff => source == ReservationSource.internalStaff;

  bool get isPackage => source == ReservationSource.package;
}
