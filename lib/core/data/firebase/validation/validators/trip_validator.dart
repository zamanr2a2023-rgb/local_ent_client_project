import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class TripValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'trips';

  static const _allowedStatuses = <String>{
    'REQUESTED',
    'DRIVER_ASSIGNED_WAITING_ACCEPTANCE',
    'DRIVER_ACCEPTED',
    'DRIVER_DECLINED',
    'NO_DRIVERS_AVAILABLE',
    'DRIVER_EN_ROUTE',
    'DRIVER_ARRIVED',
    'IN_TRIP',
    'ARRIVED_DESTINATION',
    'EXTENSION_WINDOW',
    'COMPLETED',
    'CHARGE_APPLIED',
    'CANCELLED_BY_CLIENT',
    'CANCELLED_BY_DRIVER',
    'NO_SHOW',
  };

  static const _allowedPaymentStatuses = <String>{
    'NONE',
    'PENDING',
    'PAID',
    'FAILED',
  };

  static const _allowedExtensionStatuses = <String>{
    'NONE',
    'REQUESTED',
    'ACCEPTED',
    'DECLINED',
  };

  static const _allowedSurchargeStatuses = <String>{
    'none',
    'requested',
    'approved',
    'rejected',
  };

  @override
  FirestoreValidationResult validateRead(
    String path,
    Map<String, dynamic> data,
  ) {
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.read,
    );
    builder.requireString(data, 'status');
    builder.requireBool(data, 'isActive');
    builder.requireString(data, 'clientId');
    builder.requireMap(data, 'pickup');
    builder.requireMap(data, 'destination');
    builder.requireMap(data, 'transportType');
    builder.requireMap(data, 'pricingSnapshot');
    builder.requireTimestamp(data, 'createdAt');
    builder.requireTimestamp(data, 'requestedAt');
    // `updatedAt` pode vir nulo em snapshots locais antes de resolver o
    // serverTimestamp. Validamos como opcional para evitar falhas críticas.
    _validateStatus(builder, data, isWrite: true);
    builder.optionalBool(data, 'isActive');
    builder.optionalString(data, 'clientId');
    builder.optionalString(data, 'assignedDriverId');
    builder.optionalString(data, 'vehicleId');
    builder.optionalString(data, 'acceptedDriverId');
    builder.optionalString(data, 'declinedByDriverId');
    builder.optionalString(data, 'driverDeclineReason');
    builder.optionalInt(data, 'assignmentAttempts');
    builder.optionalString(data, 'reservationId');
    builder.optionalInt(data, 'finalCostCents');
    builder.optionalString(data, 'supportNote');
    builder.optionalString(data, 'supportStatus');
    builder.optionalString(data, 'supportUpdatedBy');
    builder.optionalTimestamp(data, 'supportUpdatedAt');
    _validateLocation(builder, data, 'pickup', requireFields: true);
    _validateLocation(builder, data, 'destination', requireFields: true);
    _validateTransportType(builder, data, 'transportType', requireFields: true);
    _validateSummary(builder, data, 'clientSummary');
    _validateSummary(builder, data, 'driverSummary');
    _validateVehicleSummary(builder, data, 'vehicleSummary');
    _validateClientSupport(builder, data);
    _validatePricingSnapshot(builder, data, requireFields: true);
    _validateMeteringSnapshot(builder, data);
    _validateExtensionStatus(builder, data, isWrite: true);
    _validateCancellation(builder, data);
    _validateManualSurcharge(builder, data);
    _validatePaymentStatus(builder, data, isWrite: true);
    _validateReceipt(builder, data);
    _validateRating(builder, data);
    _validateTimestamps(builder, data);
    return builder.build();
  }

  @override
  FirestoreValidationResult validateWrite(
    String path,
    Map<String, dynamic> data,
    FirestoreWriteAction action,
  ) {
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.write,
    );
    if (action == FirestoreWriteAction.create) {
      builder.requireString(data, 'clientId');
      builder.requireMap(data, 'pickup');
      builder.requireMap(data, 'destination');
      builder.requireMap(data, 'transportType');
      builder.requireString(data, 'status');
      builder.requireMap(data, 'pricingSnapshot');
      builder.requireBool(data, 'isActive');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'requestedAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
    _validateStatus(builder, data, isWrite: true);
    builder.optionalBool(data, 'isActive');
    builder.optionalString(data, 'clientId');
    builder.optionalString(data, 'assignedDriverId');
    builder.optionalString(data, 'vehicleId');
    builder.optionalString(data, 'acceptedDriverId');
    builder.optionalString(data, 'declinedByDriverId');
    builder.optionalString(data, 'driverDeclineReason');
    builder.optionalInt(data, 'assignmentAttempts');
    builder.optionalString(data, 'reservationId');
    builder.optionalInt(data, 'finalCostCents');
    builder.optionalString(data, 'supportNote');
    builder.optionalString(data, 'supportStatus');
    builder.optionalString(data, 'supportUpdatedBy');
    builder.optionalTimestamp(data, 'supportUpdatedAt');
    final requireCoreFields = action == FirestoreWriteAction.create;
    _validateLocation(
      builder,
      data,
      'pickup',
      requireFields: requireCoreFields,
    );
    _validateLocation(
      builder,
      data,
      'destination',
      requireFields: requireCoreFields,
    );
    _validateTransportType(
      builder,
      data,
      'transportType',
      requireFields: requireCoreFields,
    );
    _validateSummary(builder, data, 'clientSummary');
    _validateSummary(builder, data, 'driverSummary');
    _validateVehicleSummary(builder, data, 'vehicleSummary');
    _validateClientSupport(builder, data);
    _validatePricingSnapshot(builder, data, requireFields: requireCoreFields);
    _validateMeteringSnapshot(builder, data);
    _validateExtensionStatus(builder, data, isWrite: true);
    _validateCancellation(builder, data);
    _validateManualSurcharge(builder, data);
    _validatePaymentStatus(builder, data, isWrite: true);
    _validateReceipt(builder, data);
    _validateRating(builder, data);
    _validateTimestamps(builder, data);
    return builder.build();
  }

  void _validateStatus(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool isWrite,
  }) {
    if (!data.containsKey('status')) {
      return;
    }
    final status = data['status'];
    if (status == null) {
      if (isWrite) {
        builder.critical('status em falta.');
      }
      return;
    }
    if (status is! String) {
      if (isWrite) {
        builder.critical('status deve ser string.');
      } else {
        builder.warn('status deve ser string.');
      }
      return;
    }
    final normalized = status.toUpperCase();
    if (!_allowedStatuses.contains(normalized)) {
      if (isWrite) {
        builder.critical('status inválido: $status.');
      } else {
        builder.warn('status inválido: $status.');
      }
    }
  }

  void _validateLocation(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
    String key, {
    bool requireFields = false,
  }) {
    final location = requireFields
        ? builder.requireMap(data, key)
        : builder.optionalMap(data, key);
    if (location == null) {
      return;
    }
    if (requireFields) {
      builder.requireNum(location, 'latitude');
      builder.requireNum(location, 'longitude');
      builder.requireNonEmptyString(location, 'address');
      return;
    }
    builder.optionalNum(location, 'latitude');
    builder.optionalNum(location, 'longitude');
    builder.optionalString(location, 'address');
  }

  void _validateTransportType(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
    String key, {
    bool requireFields = false,
  }) {
    final transportType = requireFields
        ? builder.requireMap(data, key)
        : builder.optionalMap(data, key);
    if (transportType == null) {
      return;
    }
    if (requireFields) {
      builder.requireNonEmptyString(transportType, 'id');
      builder.requireNonEmptyString(transportType, 'name');
      return;
    }
    builder.optionalString(transportType, 'id');
    builder.optionalString(transportType, 'name');
  }

  void _validateSummary(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
    String key,
  ) {
    final summary = builder.optionalMap(data, key);
    if (summary == null) {
      return;
    }
    builder.optionalString(summary, 'displayName');
    builder.optionalString(summary, 'photoUrl');
  }

  void _validateVehicleSummary(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
    String key,
  ) {
    final summary = builder.optionalMap(data, key);
    if (summary == null) {
      return;
    }
    builder.optionalString(summary, 'plate');
  }

  void _validateClientSupport(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    final clientSupport = builder.optionalMap(data, 'clientSupport');
    if (clientSupport == null) {
      return;
    }
    builder.optionalString(clientSupport, 'displayName');
    builder.optionalString(clientSupport, 'phone');
  }

  void _validatePricingSnapshot(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    bool requireFields = false,
  }) {
    final snapshot = requireFields
        ? builder.requireMap(data, 'pricingSnapshot')
        : builder.optionalMap(data, 'pricingSnapshot');
    if (snapshot == null) {
      return;
    }
    if (requireFields) {
      builder.requireInt(snapshot, 'baseCents');
      builder.requireInt(snapshot, 'perKmCents');
      builder.requireInt(snapshot, 'perMinCents');
      builder.requireInt(snapshot, 'perWaitMinCents');
      builder.requireInt(snapshot, 'lateCancellationFeeCents');
      builder.requireInt(snapshot, 'noShowFeeCents');
    } else {
      builder.optionalInt(snapshot, 'baseCents');
      builder.optionalInt(snapshot, 'perKmCents');
      builder.optionalInt(snapshot, 'perMinCents');
      builder.optionalInt(snapshot, 'perWaitMinCents');
      builder.optionalInt(snapshot, 'lateCancellationFeeCents');
      builder.optionalInt(snapshot, 'noShowFeeCents');
    }
    builder.optionalString(snapshot, 'appliedMultiplierId');
    builder.optionalNum(snapshot, 'appliedMultiplier');
    builder.optionalString(snapshot, 'pricingScheduleId');
    builder.optionalString(snapshot, 'specialDayId');
    builder.optionalMap(snapshot, 'multipliers');
    builder.optionalInt(snapshot, 'estimatedTotalCents');
  }

  void _validateMeteringSnapshot(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    final snapshot = builder.optionalMap(data, 'meteringSnapshot');
    if (snapshot == null) {
      return;
    }
    builder.requireInt(snapshot, 'totalMinutes');
    builder.requireInt(snapshot, 'totalWaitMinutes');
    builder.requireNum(snapshot, 'totalDistanceKm');
    builder.requireInt(snapshot, 'estimatedCostCents');
    builder.optionalString(snapshot, 'activeMultiplierId');
    builder.optionalTimestamp(snapshot, 'lastUpdatedAt');
  }

  void _validateCancellation(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    final cancellation = builder.optionalMap(data, 'cancellation');
    if (cancellation == null) {
      return;
    }
    builder.optionalString(cancellation, 'actor');
    builder.optionalString(cancellation, 'type');
    builder.optionalInt(cancellation, 'feeCents');
    builder.optionalString(cancellation, 'reason');
  }

  void _validateManualSurcharge(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    final surcharge = builder.optionalMap(data, 'manualSurcharge');
    if (surcharge == null) {
      return;
    }
    final status = surcharge['status'];
    if (status is String && !_allowedSurchargeStatuses.contains(status)) {
      builder.warn('manualSurcharge.status inválido: $status.');
    }
    builder.optionalInt(surcharge, 'amountCents');
    builder.optionalString(surcharge, 'reason');
    builder.optionalTimestamp(surcharge, 'requestedAt');
    builder.optionalTimestamp(surcharge, 'respondedAt');
    builder.optionalString(surcharge, 'requestedBy');
    builder.optionalString(surcharge, 'respondedBy', allowFieldValue: true);
  }

  void _validatePaymentStatus(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool isWrite,
  }) {
    final status = data['paymentStatus'];
    if (status == null) {
      return;
    }
    if (status is! String) {
      if (isWrite) {
        builder.critical('paymentStatus deve ser string.');
      } else {
        builder.warn('paymentStatus deve ser string.');
      }
      return;
    }
    if (!_allowedPaymentStatuses.contains(status.toUpperCase())) {
      if (isWrite) {
        builder.critical('paymentStatus inválido: $status.');
      } else {
        builder.warn('paymentStatus inválido: $status.');
      }
    }
    builder.optionalTimestamp(data, 'paymentPendingAt');
    builder.optionalTimestamp(data, 'paymentPaidAt');
    builder.optionalTimestamp(data, 'paymentFailedAt');
  }

  void _validateExtensionStatus(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool isWrite,
  }) {
    final status = data['extensionRequestStatus'];
    if (status == null) {
      return;
    }
    if (status is! String) {
      if (isWrite) {
        builder.critical('extensionRequestStatus deve ser string.');
      } else {
        builder.warn('extensionRequestStatus deve ser string.');
      }
      return;
    }
    if (!_allowedExtensionStatuses.contains(status.toUpperCase())) {
      if (isWrite) {
        builder.critical('extensionRequestStatus inválido: $status.');
      } else {
        builder.warn('extensionRequestStatus inválido: $status.');
      }
    }
  }

  void _validateReceipt(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    final receipt = builder.optionalMap(data, 'receipt');
    if (receipt == null) {
      return;
    }
    builder.optionalInt(receipt, 'baseCents');
    builder.optionalInt(receipt, 'distanceCents');
    builder.optionalInt(receipt, 'timeCents');
    builder.optionalInt(receipt, 'waitCents');
    builder.optionalInt(receipt, 'penaltiesCents');
    builder.optionalInt(receipt, 'surchargeCents');
    builder.optionalInt(receipt, 'subtotalCents');
    builder.optionalInt(receipt, 'discountCents');
    builder.optionalNum(receipt, 'multiplierValue');
    builder.optionalInt(receipt, 'multiplierChargeCents');
    builder.optionalInt(receipt, 'totalCents');
    builder.optionalNum(receipt, 'totalDistanceKm');
    builder.optionalInt(receipt, 'totalMinutes');
    builder.optionalInt(receipt, 'totalWaitMinutes');
    builder.optionalBool(receipt, 'hasMeteringData');
    builder.optionalString(receipt, 'calculatedFrom');
    builder.optionalMap(receipt, 'discountBreakdown');
  }

  void _validateRating(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    final rating = builder.optionalMap(data, 'rating');
    if (rating == null) {
      return;
    }
    builder.optionalInt(rating, 'stars');
    builder.optionalString(rating, 'feedback');
    builder.optionalString(rating, 'clientId');
    builder.optionalTimestamp(rating, 'createdAt');
  }

  void _validateTimestamps(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    const fields = [
      'createdAt',
      'requestedAt',
      'driverAssignedAt',
      'acceptedAt',
      'driverEnRouteAt',
      'arrivedAt',
      'startedAt',
      'arrivedDestinationAt',
      'extensionWindowAt',
      'completedAt',
      'cancelledAt',
      'chargeAppliedAt',
      'updatedAt',
      'extensionRequestedAt',
      'extensionRespondedAt',
      'paymentPendingAt',
      'paymentPaidAt',
      'paymentFailedAt',
    ];
    for (final field in fields) {
      builder.optionalTimestamp(data, field);
    }
  }
}
