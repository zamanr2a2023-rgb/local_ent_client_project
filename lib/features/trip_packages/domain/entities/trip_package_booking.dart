import '../../../../core/domain/value_objects/money.dart';
import 'trip_package_cancellation.dart';
import 'trip_package_snapshot.dart';
import 'trip_package_transport_snapshot.dart';
import '../../../trips/domain/entities/trip_location.dart';

enum TripPackageBookingStatus {
  confirmed,
  cancelled,
  completed,
}

enum TripPackageRefundStatus {
  none,
  full,
}

enum TripPackageBookingAssignmentStatus {
  pending,
  assigned,
  failed,
}

class TripPackageBooking {
  const TripPackageBooking({
    required this.id,
    required this.clientId,
    required this.packageId,
    required this.reservationId,
    required this.assignmentStatus,
    required this.packageSnapshot,
    required this.pickup,
    required this.destinationSnapshot,
    required this.scheduledAt,
    required this.transportType,
    required this.price,
    required this.priceAdjustmentMinor,
    required this.clientCancellationClosesAt,
    required this.status,
    required this.refundStatus,
    required this.chargedAmount,
    required this.refundedAmount,
    this.tripId,
    this.assignedDriverId,
    this.assignedVehicleId,
    this.assignmentWindowStartsAt,
    this.nextAssignmentAttemptAt,
    this.lastAssignmentAttemptAt,
    this.assignmentAttemptsCount = 0,
    this.cancellation,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String clientId;
  final String packageId;
  final String reservationId;
  final String? tripId;
  final String? assignedDriverId;
  final String? assignedVehicleId;
  final TripPackageBookingAssignmentStatus assignmentStatus;
  final TripPackageSnapshot packageSnapshot;
  final TripLocation pickup;
  final TripLocation destinationSnapshot;
  final DateTime scheduledAt;
  final TripPackageTransportSnapshot transportType;
  final Money price;
  final int priceAdjustmentMinor;
  final DateTime clientCancellationClosesAt;
  final TripPackageBookingStatus status;
  final TripPackageRefundStatus refundStatus;
  final Money chargedAmount;
  final Money refundedAmount;
  final DateTime? assignmentWindowStartsAt;
  final DateTime? nextAssignmentAttemptAt;
  final DateTime? lastAssignmentAttemptAt;
  final int assignmentAttemptsCount;
  final TripPackageCancellation? cancellation;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool canSelfCancelAt(DateTime now) {
    return status == TripPackageBookingStatus.confirmed &&
        now.isBefore(clientCancellationClosesAt);
  }
}
