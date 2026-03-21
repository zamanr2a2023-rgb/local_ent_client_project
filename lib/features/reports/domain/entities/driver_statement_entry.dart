import '../../../../core/domain/value_objects/money.dart';
import '../../../trips/domain/entities/trip_payment_status.dart';
import '../../../trips/domain/entities/trip_state.dart';

class DriverStatementEntry {
  const DriverStatementEntry({
    required this.tripId,
    required this.requestedAt,
    required this.acceptedAt,
    required this.arrivedAt,
    required this.completedAt,
    required this.driverName,
    required this.clientName,
    required this.vehicleName,
    required this.vehiclePlate,
    required this.status,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.distanceKm,
    required this.duration,
    required this.finalCost,
    required this.totalDebt,
    required this.paymentStatus,
  });

  final String tripId;
  final DateTime? requestedAt;
  final DateTime? acceptedAt;
  final DateTime? arrivedAt;
  final DateTime? completedAt;
  final String driverName;
  final String clientName;
  final String? vehicleName;
  final String? vehiclePlate;
  final TripState status;
  final String pickupAddress;
  final String destinationAddress;
  final double distanceKm;
  final Duration duration;
  final Money? finalCost;
  final Money? totalDebt;
  final TripPaymentStatus paymentStatus;
}
