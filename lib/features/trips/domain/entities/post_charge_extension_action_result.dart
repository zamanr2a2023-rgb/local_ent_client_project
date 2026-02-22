import 'trip_post_charge_extension_closed_reason.dart';
import 'trip_post_charge_extension_error_code.dart';

enum PostChargeExtensionActionResultStatus {
  driverPending,
  active,
  closed,
  charged,
  noop,
  submitted,
  unknown,
}

class PostChargeExtensionActionResult {
  const PostChargeExtensionActionResult({
    required this.tripId,
    required this.status,
    this.cycleIndex,
    this.closedReason,
    this.errorCode,
    this.rawStatus,
    this.rawReason,
  });

  final String tripId;
  final PostChargeExtensionActionResultStatus status;
  final int? cycleIndex;
  final TripPostChargeExtensionClosedReason? closedReason;
  final TripPostChargeExtensionErrorCode? errorCode;
  final String? rawStatus;
  final String? rawReason;

  bool get isClosedTerminal =>
      status == PostChargeExtensionActionResultStatus.closed;
}
