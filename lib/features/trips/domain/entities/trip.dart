import 'trip_location.dart';
import 'trip_metering_snapshot.dart';
import 'trip_participants.dart';
import 'trip_pricing_snapshot.dart';
import 'trip_state.dart';
import 'trip_timestamps.dart';
import 'trip_transport_type.dart';
import 'trip_extension_request.dart';
import 'trip_cancellation_info.dart';
import 'trip_payment.dart';
import 'trip_receipt.dart';
import 'trip_surcharge_request.dart';
import 'trip_rating.dart';
import 'trip_client_support.dart';
import 'trip_post_charge_extension_flow.dart';
import 'trip_package_coverage.dart';

class Trip {
  final String id;
  final TripState state;
  final TripParticipants participants;
  final TripLocation pickup;
  final TripLocation destination;
  final TripTransportType transportType;
  final TripPricingSnapshot pricingSnapshot;
  final TripTimestamps timestamps;
  final TripMeteringSnapshot? meteringSnapshot;
  final TripExtensionRequest extensionRequest;
  final TripCancellationInfo? cancellationInfo;
  final TripSurchargeRequest surchargeRequest;
  final TripPayment payment;
  final TripReceipt? receipt;
  final TripRating? rating;
  final String? unfulfilledReason;
  final DateTime? statusEnteredAt;
  final String? supportNote;
  final String? supportStatus;
  final DateTime? supportUpdatedAt;
  final String? supportUpdatedBy;
  final TripClientSupport? clientSupport;
  final TripPostChargeExtensionFlow postChargeExtension;
  final TripPackageCoverage? packageCoverage;

  const Trip({
    required this.id,
    required this.state,
    required this.participants,
    required this.pickup,
    required this.destination,
    required this.transportType,
    required this.pricingSnapshot,
    required this.timestamps,
    this.meteringSnapshot,
    required this.extensionRequest,
    this.cancellationInfo,
    this.surchargeRequest = const TripSurchargeRequest.none(),
    this.payment = const TripPayment.none(),
    this.receipt,
    this.rating,
    this.unfulfilledReason,
    this.statusEnteredAt,
    this.supportNote,
    this.supportStatus,
    this.supportUpdatedAt,
    this.supportUpdatedBy,
    this.clientSupport,
    this.postChargeExtension = const TripPostChargeExtensionFlow.none(),
    this.packageCoverage,
  });
}
