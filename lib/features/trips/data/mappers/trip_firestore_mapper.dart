import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../../pricing/domain/entities/tariff_distance_tier.dart';
import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_extension_request.dart';
import '../../domain/entities/trip_extension_status.dart';
import '../../domain/entities/trip_location.dart';
import '../../domain/entities/trip_metering_snapshot.dart';
import '../../domain/entities/trip_participants.dart';
import '../../domain/entities/trip_pricing_snapshot.dart';
import '../../domain/entities/trip_state.dart';
import '../../domain/entities/trip_timestamps.dart';
import '../../domain/entities/trip_transport_type.dart';
import '../../domain/entities/trip_user_summary.dart';
import '../../domain/entities/trip_vehicle_summary.dart';
import '../../domain/entities/trip_cancellation_info.dart';
import '../../domain/entities/trip_cancellation_actor.dart';
import '../../domain/entities/trip_cancellation_type.dart';
import '../../domain/entities/trip_payment.dart';
import '../../domain/entities/trip_payment_status.dart';
import '../../domain/entities/trip_receipt.dart';
import '../../domain/entities/trip_discount_breakdown.dart';
import '../../domain/entities/trip_surcharge_request.dart';
import '../../domain/entities/trip_surcharge_status.dart';
import '../../domain/entities/trip_rating.dart';
import '../../domain/entities/trip_client_support.dart';
import '../../domain/entities/trip_post_charge_extension_closed_reason.dart';
import '../../domain/entities/trip_post_charge_extension_cycle.dart';
import '../../domain/entities/trip_post_charge_extension_cycle_charge_status.dart';
import '../../domain/entities/trip_post_charge_extension_error_code.dart';
import '../../domain/entities/trip_post_charge_extension_flow.dart';
import '../../domain/entities/trip_post_charge_extension_status.dart';
import '../../domain/entities/trip_package_coverage.dart';

class TripFirestoreMapper {
  const TripFirestoreMapper();

  Trip fromJson(Map<String, dynamic> json, {required String id}) {
    final cancellationInfo = _mapCancellationInfo(json);
    final state = _mapState(json['status']);
    return Trip(
      id: id,
      state: state,
      statusEnteredAt: _mapStatusEnteredAt(json, state),
      participants: _mapParticipants(json),
      pickup: _mapLocation(json['pickup']),
      destination: _mapLocation(json['destination']),
      transportType: _mapTransportType(json['transportType']),
      pricingSnapshot: _mapPricingSnapshot(json['pricingSnapshot']),
      meteringSnapshot: _mapMeteringSnapshot(json['meteringSnapshot']),
      timestamps: _mapTimestamps(json),
      extensionRequest: _mapExtensionRequest(json),
      cancellationInfo: cancellationInfo,
      surchargeRequest: _mapSurchargeRequest(json['manualSurcharge']),
      payment: _mapPayment(json),
      receipt: _mapReceipt(json['receipt']),
      rating: _mapRating(json['rating']),
      unfulfilledReason: json['unfulfilledReason'] as String?,
      supportNote: json['supportNote'] as String?,
      supportStatus: json['supportStatus'] as String?,
      supportUpdatedBy: json['supportUpdatedBy'] as String?,
      supportUpdatedAt: _mapDate(json['supportUpdatedAt']),
      clientSupport: _mapClientSupport(json['clientSupport']),
      postChargeExtension: _mapPostChargeExtension(json['postChargeExtension']),
      packageCoverage: _mapPackageCoverage(json),
    );
  }

  Map<String, dynamic> toCreateJson(Trip trip) {
    return {
      'clientId': trip.participants.clientId,
      'pickup': _locationToJson(trip.pickup),
      'destination': _locationToJson(trip.destination),
      'transportType': _transportTypeToJson(trip.transportType),
      'status': stateToValue(trip.state),
      'pricingSnapshot': _pricingSnapshotToJson(trip.pricingSnapshot),
      if (trip.meteringSnapshot != null)
        'meteringSnapshot': toMeteringSnapshotJson(trip.meteringSnapshot!),
      'assignedDriverId': trip.participants.driverId,
      if (trip.participants.vehicleId != null)
        'vehicleId': trip.participants.vehicleId,
      if (trip.participants.clientSummary != null)
        'clientSummary': _userSummaryToJson(trip.participants.clientSummary!),
      if (trip.participants.driverSummary != null)
        'driverSummary': _userSummaryToJson(trip.participants.driverSummary!),
      if (trip.participants.vehicleSummary != null)
        'vehicleSummary': _vehicleSummaryToJson(
          trip.participants.vehicleSummary!,
        ),
      if (trip.payment.status != TripPaymentStatus.none)
        ..._paymentToJson(trip.payment),
      'createdAt': FieldValue.serverTimestamp(),
      'requestedAt': FieldValue.serverTimestamp(),
      'statusEnteredAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toCallablePayload(Trip trip) {
    return {
      'clientId': trip.participants.clientId,
      'pickup': _locationToJson(trip.pickup),
      'destination': _locationToJson(trip.destination),
      'transportType': _transportTypeToJson(trip.transportType),
      'status': stateToValue(trip.state),
      'pricingSnapshot': _pricingSnapshotToCallableJson(trip.pricingSnapshot),
      if (trip.meteringSnapshot != null)
        'meteringSnapshot': _meteringSnapshotToCallableJson(
          trip.meteringSnapshot!,
        ),
      'assignedDriverId': trip.participants.driverId,
      if (trip.participants.vehicleId != null)
        'vehicleId': trip.participants.vehicleId,
      if (trip.participants.clientSummary != null)
        'clientSummary': _userSummaryToJson(trip.participants.clientSummary!),
      if (trip.participants.driverSummary != null)
        'driverSummary': _userSummaryToJson(trip.participants.driverSummary!),
      if (trip.participants.vehicleSummary != null)
        'vehicleSummary': _vehicleSummaryToJson(
          trip.participants.vehicleSummary!,
        ),
      if (trip.payment.status != TripPaymentStatus.none)
        ..._paymentToCallableJson(trip.payment),
    };
  }

  TripParticipants _mapParticipants(Map<String, dynamic> json) {
    final clientId = _requireNonEmptyString(json, 'clientId');
    return TripParticipants(
      clientId: clientId,
      driverId: json['assignedDriverId'] as String?,
      vehicleId: json['vehicleId'] as String?,
      clientSummary: _mapUserSummary(json['clientSummary']),
      driverSummary: _mapUserSummary(json['driverSummary']),
      vehicleSummary: _mapVehicleSummary(json['vehicleSummary']),
    );
  }

  TripUserSummary? _mapUserSummary(Object? value) {
    if (value is Map) {
      final displayName = value['displayName'] as String? ?? '';
      if (displayName.trim().isEmpty) {
        return null;
      }
      return TripUserSummary(
        displayName: displayName,
        photoUrl: value['photoUrl'] as String?,
      );
    }
    return null;
  }

  TripVehicleSummary? _mapVehicleSummary(Object? value) {
    if (value is Map) {
      final plate = value['plate'] as String? ?? '';
      if (plate.trim().isEmpty) {
        return null;
      }
      return TripVehicleSummary(plate: plate);
    }
    return null;
  }

  TripClientSupport? _mapClientSupport(Object? value) {
    if (value is! Map) {
      return null;
    }
    final map = Map<String, dynamic>.from(value);
    final displayName = (map['displayName'] as String?)?.trim() ?? '';
    final phone = (map['phone'] as String?)?.trim() ?? '';
    if (displayName.isEmpty && phone.isEmpty) {
      return null;
    }
    return TripClientSupport(displayName: displayName, phone: phone);
  }

  TripPackageCoverage? _mapPackageCoverage(Map<String, dynamic> json) {
    final bookingId = (json['packageBookingId'] as String?)?.trim();
    final packageId = (json['packageId'] as String?)?.trim();
    final packageLegType = (json['packageLegType'] as String?)?.trim();
    if (bookingId == null ||
        bookingId.isEmpty ||
        packageId == null ||
        packageId.isEmpty ||
        packageLegType == null ||
        packageLegType.isEmpty) {
      return null;
    }
    return TripPackageCoverage(
      bookingId: bookingId,
      packageId: packageId,
      packageLegType: packageLegType,
      snapshotVersion:
          _parseOptionalIntegerLike(json['packageSnapshotVersion']) ?? 1,
      isIncludedFare: (json['fareCoverage'] as String?)?.trim() == 'included',
    );
  }

  Map<String, dynamic> _userSummaryToJson(TripUserSummary summary) {
    return {
      'displayName': summary.displayName,
      if (summary.photoUrl != null) 'photoUrl': summary.photoUrl,
    };
  }

  Map<String, dynamic> _vehicleSummaryToJson(TripVehicleSummary summary) {
    return {'plate': summary.plate};
  }

  TripRating? _mapRating(Object? value) {
    if (value is Map) {
      final stars = _parseIntegerLikeOrZero(value['stars']);
      if (stars <= 0) {
        return null;
      }
      return TripRating(
        stars: stars,
        feedback: value['feedback'] as String?,
        createdAt: _mapDate(value['createdAt']),
        clientId: value['clientId'] as String?,
      );
    }
    return null;
  }

  TripPricingSnapshot _mapPricingSnapshot(Object? value) {
    final map = _requireMap(value, 'pricingSnapshot');
    final perKm = Money.fromJson(
      map['perKm'],
      fieldName: 'pricingSnapshot.perKm',
    );
    final distanceTiers = _mapDistanceTiers(
      map['distanceTiers'],
      fallbackPerKm: perKm,
    );
    return TripPricingSnapshot(
      base: Money.fromJson(map['base'], fieldName: 'pricingSnapshot.base'),
      perKm: perKm,
      perWaitMinute: Money.fromJson(
        map['perWaitMinute'],
        fieldName: 'pricingSnapshot.perWaitMinute',
      ),
      distanceTiers: distanceTiers,
      lateCancellationFee: Money.fromJson(
        map['lateCancellationFee'],
        fieldName: 'pricingSnapshot.lateCancellationFee',
      ),
      noShowFee: Money.fromJson(
        map['noShowFee'],
        fieldName: 'pricingSnapshot.noShowFee',
      ),
      pricingSchemaVersion: _parseOptionalIntegerLike(
        map['pricingSchemaVersion'],
      ),
      appliedMultiplierId: map['appliedMultiplierId'] as String?,
      appliedMultiplier: (map['appliedMultiplier'] as num?)?.toDouble() ?? 1,
      tariffId: map['tariffId'] as String?,
      tariffUpdatedAt: _mapDate(map['tariffUpdatedAt']),
      resolvedBaseTransportTypeId:
          map['resolvedBaseTransportTypeId'] as String?,
      resolvedBaseSource: map['resolvedBaseSource'] as String?,
      pricingScheduleId: map['pricingScheduleId'] as String?,
      specialDayId: map['specialDayId'] as String?,
      transportMultiplier: (map['transportMultiplier'] as num?)?.toDouble(),
      timeRangeMultiplier: (map['timeRangeMultiplier'] as num?)?.toDouble(),
      holidayMultiplier: (map['holidayMultiplier'] as num?)?.toDouble(),
      evaluationTimestamp: _mapDate(map['evaluationTimestamp']),
      evaluationTimeZone: map['evaluationTimeZone'] as String?,
      multipliers: _mapMultipliers(map['multipliers']),
      estimatedTotal: map['estimatedTotal'] == null
          ? null
          : Money.fromJson(
              map['estimatedTotal'],
              fieldName: 'pricingSnapshot.estimatedTotal',
            ),
    );
  }

  TripMeteringSnapshot? _mapMeteringSnapshot(Object? value) {
    if (value == null) {
      return null;
    }
    final map = _requireMap(value, 'meteringSnapshot');
    return TripMeteringSnapshot(
      totalMinutes: _requireInt(map, 'totalMinutes'),
      totalWaitMinutes: _requireInt(map, 'totalWaitMinutes'),
      totalDistanceKm: _requireDouble(map, 'totalDistanceKm'),
      estimatedCostMinor: _requireInt(map, 'estimatedCostMinor'),
      activeMultiplierId: map['activeMultiplierId'] as String?,
      lastUpdatedAt: _mapDate(map['lastUpdatedAt']),
    );
  }

  DateTime? _mapStatusEnteredAt(Map<String, dynamic> json, TripState state) {
    final statusEnteredAt = _mapDate(json['statusEnteredAt']);
    if (statusEnteredAt != null) {
      return statusEnteredAt;
    }
    switch (state) {
      case TripState.requested:
        return _mapDate(json['requestedAt']) ?? _mapDate(json['createdAt']);
      case TripState.driverAssignedWaitingAcceptance:
        return _mapDate(json['driverAssignedAt']);
      case TripState.driverAccepted:
        return _mapDate(json['acceptedAt']);
      case TripState.driverDeclined:
        return _mapDate(json['driverDeclinedAt']);
      case TripState.driverEnRoute:
        return _mapDate(json['driverEnRouteAt']);
      case TripState.driverArrived:
        return _mapDate(json['arrivedAt']);
      case TripState.inTrip:
        return _mapDate(json['startedAt']);
      case TripState.arrivedDestination:
        return _mapDate(json['arrivedDestinationAt']);
      case TripState.extensionWindow:
        return _mapDate(json['extensionWindowAt']);
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return _mapDate(json['cancelledAt']);
      case TripState.completed:
        return _mapDate(json['completedAt']);
      case TripState.chargeApplied:
        return _mapDate(json['chargeAppliedAt']) ??
            _mapDate(json['completedAt']);
      case TripState.noDriversAvailable:
        return _mapDate(json['unfulfilledAt']);
    }
  }

  TripTimestamps _mapTimestamps(Map<String, dynamic> json) {
    return TripTimestamps(
      createdAt: _mapDate(json['createdAt']),
      requestedAt: _mapDate(json['requestedAt']),
      acceptedAt: _mapDate(json['acceptedAt']),
      driverAssignedAt: _mapDate(json['driverAssignedAt']),
      arrivedAt: _mapDate(json['arrivedAt']),
      startedAt: _mapDate(json['startedAt']),
      arrivedDestinationAt: _mapDate(json['arrivedDestinationAt']),
      extensionWindowAt: _mapDate(json['extensionWindowAt']),
      completedAt: _mapDate(json['completedAt']),
      cancelledAt: _mapDate(json['cancelledAt']),
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  TripExtensionRequest _mapExtensionRequest(Map<String, dynamic> json) {
    return TripExtensionRequest(
      status: _mapExtensionStatus(json['extensionRequestStatus']),
      requestedAt: _mapDate(json['extensionRequestedAt']),
      respondedAt: _mapDate(json['extensionRespondedAt']),
    );
  }

  TripPostChargeExtensionFlow _mapPostChargeExtension(Object? value) {
    if (value is! Map) {
      return const TripPostChargeExtensionFlow.none();
    }
    final map = Map<String, dynamic>.from(value);
    final historyRaw = map['history'];
    final history = historyRaw is List
        ? historyRaw
              .whereType<Map>()
              .map(
                (entry) => _mapPostChargeExtensionCycle(
                  Map<String, dynamic>.from(entry),
                ),
              )
              .toList(growable: false)
        : const <TripPostChargeExtensionCycle>[];
    return TripPostChargeExtensionFlow(
      schemaVersion: _parseOptionalIntegerLike(map['schemaVersion']),
      isActive: map['isActive'] as bool? ?? false,
      status: _mapPostChargeExtensionStatus(map['status']),
      maxCycles: _parseOptionalIntegerLike(map['maxCycles']) ?? 6,
      completedCyclesCount:
          _parseOptionalIntegerLike(map['completedCyclesCount']) ?? 0,
      nextActionAt: _mapDate(map['nextActionAt']),
      currentCycle: map['currentCycle'] is Map
          ? _mapPostChargeExtensionCycle(
              Map<String, dynamic>.from(map['currentCycle'] as Map),
            )
          : null,
      history: history,
      closedReason: _mapPostChargeExtensionClosedReason(map['closedReason']),
      lastErrorCode: _mapPostChargeExtensionErrorCode(map['lastErrorCode']),
      createdAt: _mapDate(map['createdAt']),
      updatedAt: _mapDate(map['updatedAt']),
    );
  }

  TripPostChargeExtensionCycle _mapPostChargeExtensionCycle(
    Map<String, dynamic> map,
  ) {
    return TripPostChargeExtensionCycle(
      cycleIndex: _parseOptionalIntegerLike(map['cycleIndex']) ?? 0,
      requestedMinutes: _parseOptionalIntegerLike(map['requestedMinutes']) ?? 0,
      requestedAt: _mapDate(map['requestedAt']),
      acceptedAt: _mapDate(map['acceptedAt']),
      startedAt: _mapDate(map['startedAt']),
      endsAt: _mapDate(map['endsAt']),
      endedAt: _mapDate(map['endedAt']),
      endedBy: map['endedBy'] as String?,
      actualSeconds: _parseOptionalIntegerLike(map['actualSeconds']),
      billedMinutes: _parseOptionalIntegerLike(map['billedMinutes']),
      waitRateApplied: map['waitRateApplied'] == null
          ? null
          : Money.fromJson(
              map['waitRateApplied'],
              fieldName: 'postChargeExtension.currentCycle.waitRateApplied',
            ),
      chargedAmount: map['chargedAmount'] == null
          ? null
          : Money.fromJson(
              map['chargedAmount'],
              fieldName: 'postChargeExtension.currentCycle.chargedAmount',
            ),
      chargeStatus: _mapPostChargeExtensionCycleChargeStatus(
        map['chargeStatus'],
      ),
      chargeFailedReason: map['chargeFailedReason'] as String?,
    );
  }

  TripCancellationInfo? _mapCancellationInfo(Map<String, dynamic> json) {
    final raw = json['cancellation'];
    if (raw == null) {
      return null;
    }
    final map = _requireMap(raw, 'cancellation');
    return TripCancellationInfo(
      actor: _mapCancellationActor(map['actor']),
      type: _mapCancellationType(map['type']),
      fee: Money.fromJson(map['fee'], fieldName: 'cancellation.fee'),
      reason: map['reason'] as String?,
    );
  }

  Map<String, dynamic> _pricingSnapshotToJson(TripPricingSnapshot snapshot) {
    return {
      'base': snapshot.base.toJson(),
      'perKm': snapshot.perKm.toJson(),
      'perWaitMinute': snapshot.perWaitMinute.toJson(),
      'distanceTiers': _distanceTiersToJson(snapshot.resolvedDistanceTiers),
      'lateCancellationFee': snapshot.lateCancellationFee.toJson(),
      'noShowFee': snapshot.noShowFee.toJson(),
      if (snapshot.pricingSchemaVersion != null)
        'pricingSchemaVersion': snapshot.pricingSchemaVersion,
      if (snapshot.appliedMultiplierId != null)
        'appliedMultiplierId': snapshot.appliedMultiplierId,
      'appliedMultiplier': snapshot.appliedMultiplier,
      if (snapshot.tariffId != null) 'tariffId': snapshot.tariffId,
      if (snapshot.tariffUpdatedAt != null)
        'tariffUpdatedAt': snapshot.tariffUpdatedAt,
      if (snapshot.resolvedBaseTransportTypeId != null)
        'resolvedBaseTransportTypeId': snapshot.resolvedBaseTransportTypeId,
      if (snapshot.resolvedBaseSource != null)
        'resolvedBaseSource': snapshot.resolvedBaseSource,
      if (snapshot.pricingScheduleId != null)
        'pricingScheduleId': snapshot.pricingScheduleId,
      if (snapshot.specialDayId != null) 'specialDayId': snapshot.specialDayId,
      if (snapshot.transportMultiplier != null)
        'transportMultiplier': snapshot.transportMultiplier,
      if (snapshot.timeRangeMultiplier != null)
        'timeRangeMultiplier': snapshot.timeRangeMultiplier,
      if (snapshot.holidayMultiplier != null)
        'holidayMultiplier': snapshot.holidayMultiplier,
      if (snapshot.evaluationTimestamp != null)
        'evaluationTimestamp': snapshot.evaluationTimestamp,
      if (snapshot.evaluationTimeZone != null)
        'evaluationTimeZone': snapshot.evaluationTimeZone,
      'multipliers': snapshot.multipliers,
      if (snapshot.estimatedTotal != null)
        'estimatedTotal': snapshot.estimatedTotal!.toJson(),
    };
  }

  Map<String, dynamic> _pricingSnapshotToCallableJson(
    TripPricingSnapshot snapshot,
  ) {
    return {
      'base': snapshot.base.toJson(),
      'perKm': snapshot.perKm.toJson(),
      'perWaitMinute': snapshot.perWaitMinute.toJson(),
      'distanceTiers': _distanceTiersToJson(snapshot.resolvedDistanceTiers),
      'lateCancellationFee': snapshot.lateCancellationFee.toJson(),
      'noShowFee': snapshot.noShowFee.toJson(),
      if (snapshot.pricingSchemaVersion != null)
        'pricingSchemaVersion': snapshot.pricingSchemaVersion,
      if (snapshot.appliedMultiplierId != null)
        'appliedMultiplierId': snapshot.appliedMultiplierId,
      'appliedMultiplier': snapshot.appliedMultiplier,
      if (snapshot.tariffId != null) 'tariffId': snapshot.tariffId,
      if (snapshot.tariffUpdatedAt != null)
        'tariffUpdatedAt': snapshot.tariffUpdatedAt!.toIso8601String(),
      if (snapshot.resolvedBaseTransportTypeId != null)
        'resolvedBaseTransportTypeId': snapshot.resolvedBaseTransportTypeId,
      if (snapshot.resolvedBaseSource != null)
        'resolvedBaseSource': snapshot.resolvedBaseSource,
      if (snapshot.pricingScheduleId != null)
        'pricingScheduleId': snapshot.pricingScheduleId,
      if (snapshot.specialDayId != null) 'specialDayId': snapshot.specialDayId,
      if (snapshot.transportMultiplier != null)
        'transportMultiplier': snapshot.transportMultiplier,
      if (snapshot.timeRangeMultiplier != null)
        'timeRangeMultiplier': snapshot.timeRangeMultiplier,
      if (snapshot.holidayMultiplier != null)
        'holidayMultiplier': snapshot.holidayMultiplier,
      if (snapshot.evaluationTimestamp != null)
        'evaluationTimestamp': snapshot.evaluationTimestamp!.toIso8601String(),
      if (snapshot.evaluationTimeZone != null)
        'evaluationTimeZone': snapshot.evaluationTimeZone,
      'multipliers': snapshot.multipliers,
      if (snapshot.estimatedTotal != null)
        'estimatedTotal': snapshot.estimatedTotal!.toJson(),
    };
  }

  Map<String, dynamic> toMeteringSnapshotJson(TripMeteringSnapshot snapshot) {
    return {
      'totalMinutes': snapshot.totalMinutes,
      'totalWaitMinutes': snapshot.totalWaitMinutes,
      'totalDistanceKm': snapshot.totalDistanceKm,
      'estimatedCostMinor': snapshot.estimatedCostMinor,
      if (snapshot.activeMultiplierId != null)
        'activeMultiplierId': snapshot.activeMultiplierId,
      if (snapshot.lastUpdatedAt != null)
        'lastUpdatedAt': Timestamp.fromDate(snapshot.lastUpdatedAt!),
    };
  }

  Map<String, dynamic> _meteringSnapshotToCallableJson(
    TripMeteringSnapshot snapshot,
  ) {
    return {
      'totalMinutes': snapshot.totalMinutes,
      'totalWaitMinutes': snapshot.totalWaitMinutes,
      'totalDistanceKm': snapshot.totalDistanceKm,
      'estimatedCostMinor': snapshot.estimatedCostMinor,
      if (snapshot.activeMultiplierId != null)
        'activeMultiplierId': snapshot.activeMultiplierId,
    };
  }

  TripLocation _mapLocation(Object? value) {
    final map = _requireMap(value, 'location');
    return TripLocation(
      latitude: _requireDouble(map, 'latitude'),
      longitude: _requireDouble(map, 'longitude'),
      address: _requireNonEmptyString(map, 'address'),
    );
  }

  TripReceipt? _mapReceipt(Object? value) {
    if (value is! Map) {
      return null;
    }
    final baseMinor = _parseIntegerLikeOrZero(value['baseMinor']);
    final distanceMinor = _parseIntegerLikeOrZero(value['distanceMinor']);
    final waitMinor = _parseIntegerLikeOrZero(value['waitMinor']);
    final penaltiesMinor = _parseIntegerLikeOrZero(value['penaltiesMinor']);
    final surchargeMinor = _parseIntegerLikeOrZero(value['surchargeMinor']);
    final subtotalMinor = _parseIntegerLikeOrZero(value['subtotalMinor']);
    final discountMinor = _parseIntegerLikeOrZero(value['discountMinor']);
    final multiplierValue = (value['multiplierValue'] as num?)?.toDouble() ?? 1;
    final multiplierChargeMinor = _parseIntegerLikeOrZero(
      value['multiplierChargeMinor'],
    );
    final totalMinor = _parseIntegerLikeOrZero(value['totalMinor']);
    final totalDistanceKm = (value['totalDistanceKm'] as num?)?.toDouble() ?? 0;
    final totalMinutes = _parseIntegerLikeOrZero(value['totalMinutes']);
    final totalWaitMinutes = _parseIntegerLikeOrZero(value['totalWaitMinutes']);
    final hasMeteringData = value['hasMeteringData'] as bool? ?? false;
    final discountBreakdown = _mapDiscountBreakdown(value['discountBreakdown']);
    return TripReceipt(
      baseMinor: baseMinor,
      distanceChargeMinor: distanceMinor,
      waitChargeMinor: waitMinor,
      penaltiesMinor: penaltiesMinor,
      surchargeMinor: surchargeMinor,
      subtotalMinor: subtotalMinor,
      discountMinor: discountMinor,
      multiplier: multiplierValue,
      multiplierChargeMinor: multiplierChargeMinor,
      totalMinor: totalMinor,
      totalDistanceKm: totalDistanceKm,
      totalMinutes: totalMinutes,
      totalWaitMinutes: totalWaitMinutes,
      hasMeteringData: hasMeteringData,
      discountBreakdown: discountBreakdown,
    );
  }

  TripPayment _mapPayment(Map<String, dynamic> json) {
    final statusValue = json['paymentStatus'];
    final pendingAt = _mapDate(json['paymentPendingAt']);
    final paidAt = _mapDate(json['paymentPaidAt']);
    final failedAt = _mapDate(json['paymentFailedAt']);
    final status = _mapPaymentStatus(statusValue);
    return TripPayment(
      status: status,
      pendingAt: pendingAt,
      paidAt: paidAt,
      failedAt: failedAt,
    );
  }

  Map<String, dynamic> _paymentToJson(TripPayment payment) {
    return {
      'paymentStatus': paymentStatusToValue(payment.status),
      if (payment.pendingAt != null)
        'paymentPendingAt': Timestamp.fromDate(payment.pendingAt!),
      if (payment.paidAt != null)
        'paymentPaidAt': Timestamp.fromDate(payment.paidAt!),
      if (payment.failedAt != null)
        'paymentFailedAt': Timestamp.fromDate(payment.failedAt!),
    };
  }

  Map<String, dynamic> _paymentToCallableJson(TripPayment payment) {
    return {
      'paymentStatus': paymentStatusToValue(payment.status),
    };
  }

  List<TariffDistanceTier> _mapDistanceTiers(
    Object? value, {
    required Money fallbackPerKm,
  }) {
    if (value is! List) {
      return [
        TariffDistanceTier(
          startMetersInclusive: 0,
          endMetersExclusive: null,
          perKm: fallbackPerKm,
        ),
      ];
    }
    final tiers = <TariffDistanceTier>[];
    for (final entry in value) {
      if (entry is! Map) {
        continue;
      }
      final map = Map<String, dynamic>.from(entry);
      final start = map['startMetersInclusive'] as int?;
      if (start == null) {
        continue;
      }
      final end = map['endMetersExclusive'] as int?;
      if (end != null && end <= start) {
        continue;
      }
      try {
        tiers.add(
          TariffDistanceTier(
            startMetersInclusive: start,
            endMetersExclusive: end,
            perKm: Money.fromJson(
              map['perKm'],
              fieldName: 'pricingSnapshot.distanceTiers.perKm',
            ),
          ),
        );
      } catch (_) {
        continue;
      }
    }
    if (tiers.isEmpty) {
      return [
        TariffDistanceTier(
          startMetersInclusive: 0,
          endMetersExclusive: null,
          perKm: fallbackPerKm,
        ),
      ];
    }
    tiers.sort(
      (a, b) => a.startMetersInclusive.compareTo(b.startMetersInclusive),
    );
    return tiers;
  }

  List<Map<String, dynamic>> _distanceTiersToJson(
    List<TariffDistanceTier> tiers,
  ) {
    return tiers
        .map((tier) {
          return {
            'startMetersInclusive': tier.startMetersInclusive,
            if (tier.endMetersExclusive != null)
              'endMetersExclusive': tier.endMetersExclusive,
            'perKm': tier.perKm.toJson(),
          };
        })
        .toList(growable: false);
  }

  TripPaymentStatus _mapPaymentStatus(Object? value) {
    if (value == null) {
      return TripPaymentStatus.none;
    }
    final raw = value.toString().toUpperCase();
    switch (raw) {
      case 'PENDING':
        return TripPaymentStatus.pending;
      case 'PAID':
        return TripPaymentStatus.paid;
      case 'FAILED':
        return TripPaymentStatus.failed;
      case 'NONE':
        return TripPaymentStatus.none;
      default:
        throw StateError('paymentStatus inválido: $value');
    }
  }

  TripSurchargeRequest _mapSurchargeRequest(Object? value) {
    if (value is! Map) {
      return const TripSurchargeRequest.none();
    }
    final amount = value['amount'];
    if (amount == null) {
      throw StateError('manualSurcharge.amount inválido.');
    }
    return TripSurchargeRequest(
      status: _mapSurchargeStatus(value['status']),
      amount: Money.fromJson(amount, fieldName: 'manualSurcharge.amount'),
      reason: value['reason'] as String?,
      requestedAt: _mapDate(value['requestedAt']),
      respondedAt: _mapDate(value['respondedAt']),
      requestedBy: value['requestedBy'] as String?,
      respondedBy: value['respondedBy'] as String?,
    );
  }

  TripSurchargeStatus _mapSurchargeStatus(Object? value) {
    if (value == null) {
      return TripSurchargeStatus.none;
    }
    final raw = value.toString().toLowerCase();
    switch (raw) {
      case 'requested':
        return TripSurchargeStatus.requested;
      case 'approved':
        return TripSurchargeStatus.approved;
      case 'rejected':
        return TripSurchargeStatus.rejected;
      case 'none':
        return TripSurchargeStatus.none;
      default:
        throw StateError('manualSurcharge.status inválido: $value');
    }
  }

  TripDiscountBreakdown? _mapDiscountBreakdown(Object? value) {
    if (value is! Map) {
      return null;
    }
    return TripDiscountBreakdown(
      discountPercentGlobal: (value['discountPercentGlobal'] as num?)
          ?.toDouble(),
      discountPercentByDistance: (value['discountPercentByDistance'] as num?)
          ?.toDouble(),
      discountFixedMinor: _parseOptionalIntegerLike(
        value['discountFixedMinor'],
      ),
      discountGlobalMinor: _parseIntegerLikeOrZero(
        value['discountGlobalMinor'],
      ),
      discountDistanceMinor: _parseIntegerLikeOrZero(
        value['discountDistanceMinor'],
      ),
      discountFixedMinorApplied: _parseIntegerLikeOrZero(
        value['discountFixedMinorApplied'],
      ),
      discountTotalMinor: _parseIntegerLikeOrZero(value['discountTotalMinor']),
    );
  }

  int? _parseOptionalIntegerLike(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is num && value.isFinite) {
      final asInt = value.toInt();
      if (value == asInt.toDouble()) {
        return asInt;
      }
    }
    return null;
  }

  int _parseIntegerLikeOrZero(Object? value) {
    return _parseOptionalIntegerLike(value) ?? 0;
  }

  Map<String, dynamic> _locationToJson(TripLocation location) {
    return {
      'latitude': location.latitude,
      'longitude': location.longitude,
      'address': location.address,
    };
  }

  TripTransportType _mapTransportType(Object? value) {
    final map = _requireMap(value, 'transportType');
    return TripTransportType(
      id: _requireNonEmptyString(map, 'id'),
      name: _requireNonEmptyString(map, 'name'),
    );
  }

  Map<String, dynamic> _transportTypeToJson(TripTransportType transportType) {
    return {'id': transportType.id, 'name': transportType.name};
  }

  Map<String, double> _mapMultipliers(Object? value) {
    if (value is Map) {
      return value.map((key, rawValue) {
        final parsed = rawValue is num ? rawValue.toDouble() : 1.0;
        return MapEntry(key.toString(), parsed);
      });
    }
    return {};
  }

  TripState _mapState(Object? value) {
    final raw = value?.toString().toUpperCase();
    switch (raw) {
      case 'REQUESTED':
        return TripState.requested;
      case 'DRIVER_ASSIGNED_WAITING_ACCEPTANCE':
        return TripState.driverAssignedWaitingAcceptance;
      case 'DRIVER_ACCEPTED':
        return TripState.driverAccepted;
      case 'DRIVER_EN_ROUTE':
        return TripState.driverEnRoute;
      case 'DRIVER_DECLINED':
        return TripState.driverDeclined;
      case 'NO_DRIVERS_AVAILABLE':
        return TripState.noDriversAvailable;
      case 'DRIVER_ARRIVED':
        return TripState.driverArrived;
      case 'IN_TRIP':
        return TripState.inTrip;
      case 'ARRIVED_DESTINATION':
        return TripState.arrivedDestination;
      case 'EXTENSION_WINDOW':
        return TripState.extensionWindow;
      case 'COMPLETED':
        return TripState.completed;
      case 'CHARGE_APPLIED':
        return TripState.chargeApplied;
      case 'CANCELLED_BY_CLIENT':
        return TripState.cancelledByClient;
      case 'CANCELLED_BY_DRIVER':
        return TripState.cancelledByDriver;
      case 'NO_SHOW':
        return TripState.noShow;
    }
    throw StateError('Estado de viagem inválido: $value');
  }

  TripExtensionStatus _mapExtensionStatus(Object? value) {
    if (value == null) {
      return TripExtensionStatus.none;
    }
    final raw = value.toString().toUpperCase();
    switch (raw) {
      case 'REQUESTED':
        return TripExtensionStatus.requested;
      case 'ACCEPTED':
        return TripExtensionStatus.accepted;
      case 'DECLINED':
        return TripExtensionStatus.declined;
      case 'NONE':
        return TripExtensionStatus.none;
      default:
        throw StateError('extensionRequestStatus inválido: $value');
    }
  }

  TripPostChargeExtensionStatus _mapPostChargeExtensionStatus(Object? value) {
    final raw = value?.toString();
    switch (raw) {
      case 'clientPrompt':
        return TripPostChargeExtensionStatus.clientPrompt;
      case 'driverPending':
        return TripPostChargeExtensionStatus.driverPending;
      case 'active':
        return TripPostChargeExtensionStatus.active;
      case 'chargeApplying':
        return TripPostChargeExtensionStatus.chargeApplying;
      case 'closed':
      case null:
        return TripPostChargeExtensionStatus.closed;
      default:
        throw StateError('postChargeExtension.status inválido: $value');
    }
  }

  TripPostChargeExtensionClosedReason? _mapPostChargeExtensionClosedReason(
    Object? value,
  ) {
    switch (value?.toString()) {
      case 'client_closed':
        return TripPostChargeExtensionClosedReason.clientClosed;
      case 'declined_by_driver':
        return TripPostChargeExtensionClosedReason.declinedByDriver;
      case 'driver_unavailable':
        return TripPostChargeExtensionClosedReason.driverUnavailable;
      case 'driver_no_response_timeout':
        return TripPostChargeExtensionClosedReason.driverNoResponseTimeout;
      case 'charge_failed':
        return TripPostChargeExtensionClosedReason.chargeFailed;
      case 'max_cycles':
        return TripPostChargeExtensionClosedReason.maxCycles;
      case null:
        return null;
      default:
        developer.log(
          'postChargeExtension.closedReason desconhecido ao ler viagem: $value',
          name: 'TripFirestoreMapper',
        );
        return null;
    }
  }

  TripPostChargeExtensionErrorCode? _mapPostChargeExtensionErrorCode(
    Object? value,
  ) {
    switch (value?.toString()) {
      case 'credit_limit':
        return TripPostChargeExtensionErrorCode.creditLimit;
      case 'invalid_state':
        return TripPostChargeExtensionErrorCode.invalidState;
      case 'not_owner':
        return TripPostChargeExtensionErrorCode.notOwner;
      case 'role_mismatch':
        return TripPostChargeExtensionErrorCode.roleMismatch;
      case 'already_processed':
        return TripPostChargeExtensionErrorCode.alreadyProcessed;
      case 'duration_out_of_range':
        return TripPostChargeExtensionErrorCode.durationOutOfRange;
      case 'driver_unavailable':
        return TripPostChargeExtensionErrorCode.driverUnavailable;
      case 'driver_no_response_timeout':
        return TripPostChargeExtensionErrorCode.driverNoResponseTimeout;
      case 'payment_internal':
        return TripPostChargeExtensionErrorCode.paymentInternal;
      case 'validation_failed':
        return TripPostChargeExtensionErrorCode.validationFailed;
      case null:
        return null;
      default:
        developer.log(
          'postChargeExtension.lastErrorCode desconhecido ao ler viagem: $value',
          name: 'TripFirestoreMapper',
        );
        return null;
    }
  }

  TripPostChargeExtensionCycleChargeStatus
  _mapPostChargeExtensionCycleChargeStatus(Object? value) {
    switch (value?.toString()) {
      case 'succeeded':
        return TripPostChargeExtensionCycleChargeStatus.succeeded;
      case 'failed':
        return TripPostChargeExtensionCycleChargeStatus.failed;
      case 'pending':
      case null:
        return TripPostChargeExtensionCycleChargeStatus.pending;
      default:
        throw StateError('postChargeExtension.chargeStatus inválido: $value');
    }
  }

  TripCancellationActor _mapCancellationActor(Object? value) {
    final raw = value?.toString().toUpperCase();
    switch (raw) {
      case 'DRIVER':
        return TripCancellationActor.driver;
      case 'SUPPORT':
        return TripCancellationActor.support;
      case 'SYSTEM':
        return TripCancellationActor.system;
      case 'CLIENT':
        return TripCancellationActor.client;
    }
    throw StateError('cancellation.actor inválido: $value');
  }

  TripCancellationType _mapCancellationType(Object? value) {
    final raw = value?.toString().toUpperCase();
    switch (raw) {
      case 'PRE_ARRIVAL':
        return TripCancellationType.preArrival;
      case 'POST_ARRIVAL':
        return TripCancellationType.postArrival;
      case 'NO_SHOW':
        return TripCancellationType.noShow;
      case 'DRIVER':
        return TripCancellationType.driver;
      case 'SUPPORT_CANCEL':
        return TripCancellationType.supportCancel;
    }
    throw StateError('cancellation.type inválido: $value');
  }

  String cancellationActorToValue(TripCancellationActor actor) {
    switch (actor) {
      case TripCancellationActor.client:
        return 'CLIENT';
      case TripCancellationActor.driver:
        return 'DRIVER';
      case TripCancellationActor.support:
        return 'SUPPORT';
      case TripCancellationActor.system:
        return 'SYSTEM';
    }
  }

  String cancellationTypeToValue(TripCancellationType type) {
    switch (type) {
      case TripCancellationType.preArrival:
        return 'PRE_ARRIVAL';
      case TripCancellationType.postArrival:
        return 'POST_ARRIVAL';
      case TripCancellationType.noShow:
        return 'NO_SHOW';
      case TripCancellationType.driver:
        return 'DRIVER';
      case TripCancellationType.supportCancel:
        return 'SUPPORT_CANCEL';
    }
  }

  String extensionStatusToValue(TripExtensionStatus status) {
    switch (status) {
      case TripExtensionStatus.none:
        return 'NONE';
      case TripExtensionStatus.requested:
        return 'REQUESTED';
      case TripExtensionStatus.accepted:
        return 'ACCEPTED';
      case TripExtensionStatus.declined:
        return 'DECLINED';
    }
  }

  String paymentStatusToValue(TripPaymentStatus status) {
    switch (status) {
      case TripPaymentStatus.none:
        return 'NONE';
      case TripPaymentStatus.pending:
        return 'PENDING';
      case TripPaymentStatus.paid:
        return 'PAID';
      case TripPaymentStatus.failed:
        return 'FAILED';
    }
  }

  String stateToValue(TripState state) {
    switch (state) {
      case TripState.requested:
        return 'REQUESTED';
      case TripState.driverAssignedWaitingAcceptance:
        return 'DRIVER_ASSIGNED_WAITING_ACCEPTANCE';
      case TripState.driverAccepted:
        return 'DRIVER_ACCEPTED';
      case TripState.driverDeclined:
        return 'DRIVER_DECLINED';
      case TripState.noDriversAvailable:
        return 'NO_DRIVERS_AVAILABLE';
      case TripState.driverEnRoute:
        return 'DRIVER_EN_ROUTE';
      case TripState.driverArrived:
        return 'DRIVER_ARRIVED';
      case TripState.inTrip:
        return 'IN_TRIP';
      case TripState.arrivedDestination:
        return 'ARRIVED_DESTINATION';
      case TripState.extensionWindow:
        return 'EXTENSION_WINDOW';
      case TripState.completed:
        return 'COMPLETED';
      case TripState.chargeApplied:
        return 'CHARGE_APPLIED';
      case TripState.cancelledByClient:
        return 'CANCELLED_BY_CLIENT';
      case TripState.cancelledByDriver:
        return 'CANCELLED_BY_DRIVER';
      case TripState.noShow:
        return 'NO_SHOW';
    }
  }

  DateTime? _mapDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }

  Map<String, dynamic> _requireMap(Object? value, String field) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    throw StateError('$field inválido.');
  }

  String _requireNonEmptyString(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    throw StateError('$key inválido.');
  }

  int _requireInt(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    throw StateError('$key inválido.');
  }

  double _requireDouble(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is num) {
      return value.toDouble();
    }
    throw StateError('$key inválido.');
  }
}
