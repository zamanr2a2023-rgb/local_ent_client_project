import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../domain/entities/trip_package_booking.dart';
import '../../domain/entities/trip_package_booking_approval.dart';
import '../../domain/entities/trip_package_ops_issue_code.dart';
import '../../domain/entities/trip_package_ops_queue_bucket.dart';
import '../mappers/trip_package_firestore_mapper.dart';

class TripPackageBookingFirestoreMapper {
  const TripPackageBookingFirestoreMapper({
    this.packageMapper = const TripPackageFirestoreMapper(),
  });

  final TripPackageFirestoreMapper packageMapper;

  TripPackageBooking fromBookingJson(
    Map<String, dynamic> json, {
    required String id,
  }) {
    return TripPackageBooking(
      id: id,
      clientId: _readString(json, 'clientId'),
      packageId: _readString(json, 'packageId'),
      reservationId: _readString(json, 'reservationId'),
      tripId: _readNullableString(json, 'tripId'),
      assignedDriverId: _readNullableString(json, 'assignedDriverId'),
      assignedVehicleId: _readNullableString(json, 'assignedVehicleId'),
      assignmentStatus: _mapAssignmentStatus(
        json['assignmentStatus'] as String?,
      ),
      packageSnapshot: packageMapper.snapshotFromJson(json['packageSnapshot']),
      pickup: packageMapper.readLocation(
        json['pickup'],
        fieldName: 'tripPackageBookings.pickup',
      ),
      destinationSnapshot: packageMapper.readLocation(
        json['destinationSnapshot'],
        fieldName: 'tripPackageBookings.destinationSnapshot',
      ),
      scheduledAt: _requireDate(json['scheduledAt'], 'scheduledAt'),
      transportType: packageMapper.transportSnapshotFromJson(
        json['transportType'],
        fieldName: 'tripPackageBookings.transportType',
      ),
      price: Money.fromJson(
        json['price'],
        fieldName: 'tripPackageBookings.price',
      ),
      priceAdjustmentMinor: _readInt(
        json['priceAdjustmentMinor'],
        fallback: 0,
      ),
      clientCancellationClosesAt: _requireDate(
        json['clientCancellationClosesAt'],
        'clientCancellationClosesAt',
      ),
      status: _mapStatus(json['status'] as String?),
      refundStatus: _mapRefundStatus(json['refundStatus'] as String?),
      chargedAmount: Money.fromJson(
        json['chargedAmount'],
        fieldName: 'tripPackageBookings.chargedAmount',
      ),
      refundedAmount: Money.fromJson(
        json['refundedAmount'],
        fieldName: 'tripPackageBookings.refundedAmount',
      ),
      assignmentWindowStartsAt: _readDate(json['assignmentWindowStartsAt']),
      nextAssignmentAttemptAt: _readDate(json['nextAssignmentAttemptAt']),
      lastAssignmentAttemptAt: _readDate(json['lastAssignmentAttemptAt']),
      approval: _mapApproval(json['approval']),
      opsQueueBucket: _mapOpsQueueBucket(json['opsQueueBucket'] as String?),
      opsNextActionAt: _readDate(json['opsNextActionAt']),
      opsIsActionable: json['opsIsActionable'] as bool? ?? false,
      opsLastIssueCode: _mapOpsIssueCode(json['opsLastIssueCode'] as String?),
      assignmentAttemptsCount: _readInt(
        json['assignmentAttemptsCount'],
        fallback: 0,
      ),
      cancellation: packageMapper.readCancellation(json['cancellation']),
      createdAt: _readDate(json['createdAt']),
      updatedAt: _readDate(json['updatedAt']),
    );
  }

  TripPackageBookingStatus _mapStatus(String? value) {
    switch (value) {
      case 'pending_approval':
        return TripPackageBookingStatus.pendingApproval;
      case 'approved':
      case 'confirmed':
        return TripPackageBookingStatus.approved;
      case 'awaiting_driver_acceptance':
        return TripPackageBookingStatus.awaitingDriverAcceptance;
      case 'driver_assigned':
        return TripPackageBookingStatus.driverAssigned;
      case 'activation_in_progress':
        return TripPackageBookingStatus.activationInProgress;
      case 'cancelled':
        return TripPackageBookingStatus.cancelled;
      case 'rejected':
        return TripPackageBookingStatus.rejected;
      case 'completed':
        return TripPackageBookingStatus.completed;
      default:
        return TripPackageBookingStatus.pendingApproval;
    }
  }

  TripPackageRefundStatus _mapRefundStatus(String? value) {
    switch (value) {
      case 'full':
        return TripPackageRefundStatus.full;
      default:
        return TripPackageRefundStatus.none;
    }
  }

  TripPackageBookingAssignmentStatus _mapAssignmentStatus(String? value) {
    switch (value) {
      case 'assigned':
        return TripPackageBookingAssignmentStatus.assigned;
      case 'failed':
        return TripPackageBookingAssignmentStatus.failed;
      default:
        return TripPackageBookingAssignmentStatus.pending;
    }
  }

  TripPackageBookingApproval _mapApproval(Object? value) {
    if (value is! Map) {
      return const TripPackageBookingApproval(
        requestedAt: null,
        decidedAt: null,
        decidedByUserId: null,
        decidedByRole: null,
        decision: TripPackageBookingApprovalDecision.pending,
        reason: null,
      );
    }
    final json = Map<String, dynamic>.from(value);
    return TripPackageBookingApproval(
      requestedAt: _readDate(json['requestedAt']),
      decidedAt: _readDate(json['decidedAt']),
      decidedByUserId: _readNullableString(json, 'decidedByUserId'),
      decidedByRole: _readNullableString(json, 'decidedByRole'),
      decision: _mapApprovalDecision(json['decision'] as String?),
      reason: _readNullableString(json, 'reason'),
    );
  }

  TripPackageBookingApprovalDecision _mapApprovalDecision(String? value) {
    switch (value) {
      case 'approved':
        return TripPackageBookingApprovalDecision.approved;
      case 'rejected':
        return TripPackageBookingApprovalDecision.rejected;
      default:
        return TripPackageBookingApprovalDecision.pending;
    }
  }

  TripPackageOpsQueueBucket _mapOpsQueueBucket(String? value) {
    switch (value) {
      case 'pending_approval':
        return TripPackageOpsQueueBucket.pendingApproval;
      case 'approved_waiting_ops_window':
        return TripPackageOpsQueueBucket.approvedWaitingOpsWindow;
      case 'awaiting_driver_acceptance':
        return TripPackageOpsQueueBucket.awaitingDriverAcceptance;
      case 'activation_issues':
        return TripPackageOpsQueueBucket.activationIssues;
      default:
        return TripPackageOpsQueueBucket.finalized;
    }
  }

  TripPackageOpsIssueCode _mapOpsIssueCode(String? value) {
    switch (value) {
      case 'no_eligible_drivers_found':
        return TripPackageOpsIssueCode.noEligibleDriversFound;
      case 'driver_acceptance_timed_out':
        return TripPackageOpsIssueCode.driverAcceptanceTimedOut;
      case 'driver_acceptance_declined_all':
        return TripPackageOpsIssueCode.driverAcceptanceDeclinedAll;
      case 'activation_window_missed':
        return TripPackageOpsIssueCode.activationWindowMissed;
      case 'activation_creation_failed':
        return TripPackageOpsIssueCode.activationCreationFailed;
      case 'operational_pre_execution_failed':
        return TripPackageOpsIssueCode.operationalPreExecutionFailed;
      default:
        return TripPackageOpsIssueCode.none;
    }
  }

  String _readString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    throw StateError('$key inválido.');
  }

  String? _readNullableString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String) {
      return null;
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  DateTime _requireDate(Object? value, String fieldName) {
    final date = _readDate(value);
    if (date != null) {
      return date;
    }
    throw StateError('$fieldName inválido.');
  }

  DateTime? _readDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }

  int _readInt(Object? value, {required int fallback}) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    return fallback;
  }
}
