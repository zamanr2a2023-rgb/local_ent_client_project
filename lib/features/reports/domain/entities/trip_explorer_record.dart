import '../../../../core/domain/value_objects/money.dart';
import '../../../trips/domain/entities/trip_cancellation_type.dart';
import '../../../trips/domain/entities/trip_payment_status.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/domain/entities/trip_transport_type.dart';

class TripExplorerRecord {
  const TripExplorerRecord({
    required this.operational,
    required this.financial,
    required this.relational,
    required this.audit,
  });

  final TripExplorerOperationalBlock operational;
  final TripExplorerFinancialBlock financial;
  final TripExplorerRelationalBlock relational;
  final TripExplorerAuditBlock audit;
}

class TripExplorerOperationalBlock {
  const TripExplorerOperationalBlock({
    required this.tripId,
    required this.status,
    required this.transportType,
    required this.requestedAt,
    required this.driverAssignedAt,
    required this.acceptedAt,
    required this.driverArrivedAt,
    required this.startedAt,
    required this.arrivedDestinationAt,
    required this.completedAt,
    required this.cancelledAt,
    required this.totalDuration,
    required this.waitDuration,
    required this.distanceKm,
    required this.hasMeteringData,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.pickupLatitude,
    required this.pickupLongitude,
    required this.destinationLatitude,
    required this.destinationLongitude,
  });

  final String tripId;
  final TripState status;
  final TripTransportType transportType;
  final DateTime? requestedAt;
  final DateTime? driverAssignedAt;
  final DateTime? acceptedAt;
  final DateTime? driverArrivedAt;
  final DateTime? startedAt;
  final DateTime? arrivedDestinationAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final Duration totalDuration;
  final Duration waitDuration;
  final double distanceKm;
  final bool hasMeteringData;
  final String pickupAddress;
  final String destinationAddress;
  final double pickupLatitude;
  final double pickupLongitude;
  final double destinationLatitude;
  final double destinationLongitude;
}

class TripExplorerFinancialBlock {
  const TripExplorerFinancialBlock({
    required this.estimatedTotal,
    required this.finalCost,
    required this.totalDebt,
    required this.baseFare,
    required this.distanceCharge,
    required this.waitCharge,
    required this.penalties,
    required this.surcharge,
    required this.subtotal,
    required this.discount,
    required this.multiplier,
    required this.multiplierCharge,
    required this.cancellationFee,
    required this.paymentStatus,
    required this.paymentPaidAt,
    required this.paymentFailedAt,
    required this.pricingSchemaVersion,
    required this.appliedMultiplierId,
    required this.tariffId,
    required this.tariffUpdatedAt,
    required this.pricingScheduleId,
    required this.specialDayId,
    required this.transportMultiplier,
    required this.timeRangeMultiplier,
    required this.holidayMultiplier,
    required this.evaluationTimestamp,
    required this.evaluationTimeZone,
  });

  final Money? estimatedTotal;
  final Money? finalCost;
  final Money? totalDebt;
  final Money? baseFare;
  final Money? distanceCharge;
  final Money? waitCharge;
  final Money? penalties;
  final Money? surcharge;
  final Money? subtotal;
  final Money? discount;
  final double? multiplier;
  final Money? multiplierCharge;
  final Money? cancellationFee;
  final TripPaymentStatus paymentStatus;
  final DateTime? paymentPaidAt;
  final DateTime? paymentFailedAt;
  final int? pricingSchemaVersion;
  final String? appliedMultiplierId;
  final String? tariffId;
  final DateTime? tariffUpdatedAt;
  final String? pricingScheduleId;
  final String? specialDayId;
  final double? transportMultiplier;
  final double? timeRangeMultiplier;
  final double? holidayMultiplier;
  final DateTime? evaluationTimestamp;
  final String? evaluationTimeZone;
}

class TripExplorerRelationalBlock {
  const TripExplorerRelationalBlock({
    required this.clientId,
    required this.clientName,
    required this.driverId,
    required this.driverName,
    required this.vehicleId,
    required this.vehicleName,
    required this.vehiclePlate,
    required this.hasPostChargeExtension,
    required this.postChargeExtensionCyclesCount,
    required this.postChargeExtensionChargedTotal,
  });

  final String clientId;
  final String clientName;
  final String? driverId;
  final String? driverName;
  final String? vehicleId;
  final String? vehicleName;
  final String? vehiclePlate;
  final bool hasPostChargeExtension;
  final int postChargeExtensionCyclesCount;
  final Money? postChargeExtensionChargedTotal;
}

class TripExplorerAuditBlock {
  const TripExplorerAuditBlock({
    required this.statusEnteredAt,
    required this.supportStatus,
    required this.supportNote,
    required this.supportUpdatedBy,
    required this.supportUpdatedAt,
    required this.unfulfilledReason,
    required this.hasManualSurchargeFlow,
    required this.manualSurchargeReason,
    required this.cancellationReason,
    required this.cancellationActor,
    required this.cancellationType,
    required this.hasClientRating,
  });

  final DateTime? statusEnteredAt;
  final String? supportStatus;
  final String? supportNote;
  final String? supportUpdatedBy;
  final DateTime? supportUpdatedAt;
  final String? unfulfilledReason;
  final bool hasManualSurchargeFlow;
  final String? manualSurchargeReason;
  final String? cancellationReason;
  final String? cancellationActor;
  final TripCancellationType? cancellationType;
  final bool hasClientRating;
}
