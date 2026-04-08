import '../../../../core/domain/value_objects/money.dart';
import 'trip_package_cancellation.dart';
import 'trip_package_booking_approval.dart';
import 'trip_package_ops_issue_code.dart';
import 'trip_package_ops_queue_bucket.dart';
import 'trip_package_snapshot.dart';
import 'trip_package_transport_snapshot.dart';
import '../../../trips/domain/entities/trip_location.dart';

enum TripPackageBookingStatus {
  pendingApproval,
  approved,
  awaitingDriverAcceptance,
  driverAssigned,
  activationInProgress,
  cancelled,
  rejected,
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
    required this.approval,
    required this.opsQueueBucket,
    required this.opsIsActionable,
    this.tripId,
    this.assignedDriverId,
    this.assignedVehicleId,
    this.assignmentWindowStartsAt,
    this.nextAssignmentAttemptAt,
    this.lastAssignmentAttemptAt,
    this.opsNextActionAt,
    this.opsLastIssueCode = TripPackageOpsIssueCode.none,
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
  final TripPackageBookingApproval approval;
  final TripPackageOpsQueueBucket opsQueueBucket;
  final bool opsIsActionable;
  final DateTime? assignmentWindowStartsAt;
  final DateTime? nextAssignmentAttemptAt;
  final DateTime? lastAssignmentAttemptAt;
  final DateTime? opsNextActionAt;
  final TripPackageOpsIssueCode opsLastIssueCode;
  final int assignmentAttemptsCount;
  final TripPackageCancellation? cancellation;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool canSelfCancelAt(DateTime now) {
    switch (status) {
      case TripPackageBookingStatus.pendingApproval:
      case TripPackageBookingStatus.approved:
      case TripPackageBookingStatus.awaitingDriverAcceptance:
      case TripPackageBookingStatus.driverAssigned:
      case TripPackageBookingStatus.activationInProgress:
        return now.isBefore(clientCancellationClosesAt);
      case TripPackageBookingStatus.cancelled:
      case TripPackageBookingStatus.rejected:
      case TripPackageBookingStatus.completed:
        return false;
    }
  }
}
