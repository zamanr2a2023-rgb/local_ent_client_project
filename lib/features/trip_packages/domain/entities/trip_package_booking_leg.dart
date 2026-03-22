import '../../../trips/domain/entities/trip_location.dart';
import '../../../trips/domain/entities/trip_transport_type.dart';

enum TripPackageLegType { outbound, returnLeg }

enum TripPackageLegStatus {
  reserved,
  activating,
  tripCreated,
  cancelled,
  completed,
  opsException,
}

class TripPackageBookingLeg {
  const TripPackageBookingLeg({
    required this.id,
    required this.legType,
    required this.status,
    required this.pickupAt,
    required this.pickup,
    required this.dropoff,
    required this.transportType,
    required this.assignedDriverId,
    required this.vehicleId,
    required this.activationAt,
    this.tripId,
    this.updatedAt,
  });

  final String id;
  final TripPackageLegType legType;
  final TripPackageLegStatus status;
  final DateTime pickupAt;
  final TripLocation pickup;
  final TripLocation dropoff;
  final TripTransportType transportType;
  final String assignedDriverId;
  final String vehicleId;
  final DateTime activationAt;
  final String? tripId;
  final DateTime? updatedAt;
}
