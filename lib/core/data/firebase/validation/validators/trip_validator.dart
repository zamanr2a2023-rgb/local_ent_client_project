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
  static const _allowedSupportStatuses = <String>{
    'open',
    'in_analysis',
    'waiting_client',
    'resolved',
    'escalated',
  };
  static const _allowedPostChargeExtensionStatuses = <String>{
    'clientPrompt',
    'driverPending',
    'active',
    'chargeApplying',
    'closed',
  };
  static const _allowedPostChargeExtensionClosedReasons = <String>{
    'client_closed',
    'declined_by_driver',
    'driver_unavailable',
    'driver_no_response_timeout',
    'charge_failed',
    'max_cycles',
  };
  static const _allowedPostChargeExtensionErrorCodes = <String>{
    'credit_limit',
    'invalid_state',
    'not_owner',
    'role_mismatch',
    'already_processed',
    'duration_out_of_range',
    'driver_unavailable',
    'driver_no_response_timeout',
    'payment_internal',
    'validation_failed',
  };
  static const _allowedPostChargeExtensionChargeStatuses = <String>{
    'pending',
    'succeeded',
    'failed',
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
    _validateMoney(builder, data, 'finalCost');
    builder.optionalString(data, 'supportNote');
    _validateSupportStatus(builder, data, isWrite: false);
    builder.optionalString(data, 'supportUpdatedBy');
    builder.optionalTimestamp(data, 'supportUpdatedAt');
    _validateLocation(builder, data, 'pickup', requireFields: true);
    _validateLocation(builder, data, 'destination', requireFields: true);
    _validateTransportType(builder, data, 'transportType', requireFields: true);
    _validateSummary(builder, data, 'clientSummary');
    _validateSummary(builder, data, 'driverSummary');
    _validateVehicleSummary(builder, data, 'vehicleSummary');
    _validateClientSupport(builder, data);
    _validatePricingSnapshot(
      builder,
      data,
      requireFields: true,
      allowLegacyExtensionPerMinuteRead: true,
    );
    _validateMeteringSnapshot(builder, data);
    _validateExtensionStatus(builder, data, isWrite: true);
    _validateCancellation(builder, data);
    _validateManualSurcharge(builder, data);
    _validatePaymentStatus(builder, data, isWrite: true);
    _validateReceipt(builder, data);
    _validateRating(builder, data);
    _validatePostChargeExtension(builder, data);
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
    _validateMoney(builder, data, 'finalCost');
    builder.optionalString(data, 'supportNote');
    _validateSupportStatus(builder, data, isWrite: true);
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
    _validatePostChargeExtension(builder, data);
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

  void _validateSupportStatus(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool isWrite,
  }) {
    if (!data.containsKey('supportStatus')) {
      return;
    }
    final supportStatus = data['supportStatus'];
    if (supportStatus == null) {
      return;
    }
    if (supportStatus is! String) {
      if (isWrite) {
        builder.critical('supportStatus deve ser string.');
      } else {
        builder.warn('supportStatus deve ser string.');
      }
      return;
    }
    final normalized = supportStatus.trim().toLowerCase();
    if (normalized.isEmpty) {
      return;
    }
    if (_allowedSupportStatuses.contains(normalized)) {
      return;
    }
    if (isWrite) {
      builder.critical('supportStatus inválido: $supportStatus.');
    } else {
      builder.warn('supportStatus legacy fora da política: $supportStatus.');
    }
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
    bool allowLegacyExtensionPerMinuteRead = false,
  }) {
    final snapshot = requireFields
        ? builder.requireMap(data, 'pricingSnapshot')
        : builder.optionalMap(data, 'pricingSnapshot');
    if (snapshot == null) {
      return;
    }
    if (requireFields) {
      _validateMoney(builder, snapshot, 'base', requireFields: true);
      _validateMoney(builder, snapshot, 'perKm', requireFields: true);
      _validateMoney(builder, snapshot, 'perMinute', requireFields: true);
      _validateMoney(builder, snapshot, 'perWaitMinute', requireFields: true);
      if (allowLegacyExtensionPerMinuteRead) {
        _validatePricingSnapshotExtensionPerMinuteRead(builder, snapshot);
      } else {
        _validateMoney(
          builder,
          snapshot,
          'extensionPerMinute',
          requireFields: true,
        );
      }
      _validateMoney(
        builder,
        snapshot,
        'lateCancellationFee',
        requireFields: true,
      );
      _validateMoney(builder, snapshot, 'noShowFee', requireFields: true);
    } else {
      _validateMoney(builder, snapshot, 'base');
      _validateMoney(builder, snapshot, 'perKm');
      _validateMoney(builder, snapshot, 'perMinute');
      _validateMoney(builder, snapshot, 'perWaitMinute');
      _validateMoney(builder, snapshot, 'extensionPerMinute');
      _validateMoney(builder, snapshot, 'lateCancellationFee');
      _validateMoney(builder, snapshot, 'noShowFee');
    }
    builder.optionalString(snapshot, 'appliedMultiplierId');
    builder.optionalNum(snapshot, 'appliedMultiplier');
    _validateDistanceTiers(builder, snapshot, 'pricingSnapshot.distanceTiers');
    builder.optionalString(snapshot, 'tariffId');
    builder.optionalTimestamp(snapshot, 'tariffUpdatedAt');
    builder.optionalString(snapshot, 'pricingScheduleId');
    builder.optionalString(snapshot, 'specialDayId');
    builder.optionalMap(snapshot, 'multipliers');
    _validateMoney(builder, snapshot, 'estimatedTotal');
  }

  void _validateDistanceTiers(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
    String key,
  ) {
    final tiers = builder.optionalList(data, 'distanceTiers');
    if (tiers == null) {
      return;
    }
    if (tiers.isEmpty) {
      builder.critical('$key não pode ser vazio.');
      return;
    }
    var expectedStartMeters = 0;
    for (var index = 0; index < tiers.length; index++) {
      final entry = tiers[index];
      if (entry is! Map) {
        builder.critical('$key[$index] deve ser mapa.');
        continue;
      }
      final tier = Map<String, dynamic>.from(entry);
      final start = tier['startMetersInclusive'];
      if (start is! int || start < 0) {
        builder.critical('$key[$index].startMetersInclusive inválido.');
      } else if (start != expectedStartMeters) {
        builder.critical('$key[$index].startMetersInclusive não é contíguo.');
      }
      final end = tier['endMetersExclusive'];
      final isLast = index == tiers.length - 1;
      if (isLast) {
        if (end != null) {
          builder.critical('$key[$index].endMetersExclusive deve ser omitido.');
        }
      } else {
        if (end is! int) {
          builder.critical('$key[$index].endMetersExclusive inválido.');
        } else if (start is int && end <= start) {
          builder.critical(
            '$key[$index].endMetersExclusive deve ser maior que start.',
          );
        } else {
          expectedStartMeters = end;
        }
      }
      _validateMoney(builder, tier, 'perKm', requireFields: true);
    }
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
    builder.requireInt(snapshot, 'estimatedCostMinor');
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
    _validateMoney(builder, cancellation, 'fee');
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
    _validateMoney(builder, surcharge, 'amount');
    builder.optionalString(surcharge, 'reason');
    builder.optionalTimestamp(surcharge, 'requestedAt');
    builder.optionalTimestamp(surcharge, 'respondedAt');
    builder.optionalString(surcharge, 'requestedBy');
    builder.optionalString(surcharge, 'respondedBy', allowFieldValue: true);
  }

  void _validateMoney(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
    String key, {
    bool requireFields = false,
  }) {
    final money = requireFields
        ? builder.requireMap(data, key)
        : builder.optionalMap(data, key);
    if (money == null) {
      return;
    }
    if (requireFields) {
      builder.requireInt(money, 'amountMinor');
      builder.requireNonEmptyString(money, 'currency');
      return;
    }
    builder.optionalInt(money, 'amountMinor');
    builder.optionalNonEmptyString(money, 'currency');
  }

  void _validatePricingSnapshotExtensionPerMinuteRead(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> snapshot,
  ) {
    final value = snapshot['extensionPerMinute'];
    final legacyValue = snapshot['extensionPerMinuteMinor'];
    if (value is Map) {
      _validateMoney(
        builder,
        snapshot,
        'extensionPerMinute',
        requireFields: true,
      );
      return;
    }
    if (_isLegacyMinorAmount(value)) {
      builder.warn(
        'pricingSnapshot.extensionPerMinute em formato legado (inteiro) em leitura; '
        'migrar para Money {amountMinor, currency}.',
      );
      return;
    }
    if (value == null && _isLegacyMinorAmount(legacyValue)) {
      builder.warn(
        'pricingSnapshot.extensionPerMinuteMinor em formato legado (inteiro) em leitura; '
        'migrar para pricingSnapshot.extensionPerMinute Money {amountMinor, currency}.',
      );
      return;
    }
    if (value == null) {
      builder.warn(
        'pricingSnapshot.extensionPerMinute ausente/nulo em leitura; '
        'fallback para pricingSnapshot.perMinute será aplicado.',
      );
      return;
    }
    builder.critical('pricingSnapshot.extensionPerMinute deve ser mapa.');
  }

  bool _isLegacyMinorAmount(Object? value) {
    if (value is int) {
      return true;
    }
    if (value is num && value.isFinite) {
      return value == value.toInt().toDouble();
    }
    return false;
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
    builder.optionalInt(receipt, 'baseMinor');
    builder.optionalInt(receipt, 'distanceMinor');
    builder.optionalInt(receipt, 'timeMinor');
    builder.optionalInt(receipt, 'waitMinor');
    builder.optionalInt(receipt, 'penaltiesMinor');
    builder.optionalInt(receipt, 'surchargeMinor');
    builder.optionalInt(receipt, 'subtotalMinor');
    builder.optionalInt(receipt, 'discountMinor');
    builder.optionalNum(receipt, 'multiplierValue');
    builder.optionalInt(receipt, 'multiplierChargeMinor');
    builder.optionalInt(receipt, 'totalMinor');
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

  void _validatePostChargeExtension(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    final flow = builder.optionalMap(data, 'postChargeExtension');
    if (flow == null) {
      return;
    }
    builder.optionalInt(flow, 'schemaVersion');
    builder.optionalBool(flow, 'isActive');
    final status = flow['status'];
    if (status != null && status is String) {
      if (!_allowedPostChargeExtensionStatuses.contains(status)) {
        builder.warn('postChargeExtension.status inválido: $status.');
      }
    } else if (status != null) {
      builder.warn('postChargeExtension.status deve ser string.');
    }
    builder.optionalInt(flow, 'maxCycles');
    builder.optionalInt(flow, 'completedCyclesCount');
    builder.optionalTimestamp(flow, 'nextActionAt');
    builder.optionalTimestamp(flow, 'createdAt');
    builder.optionalTimestamp(flow, 'updatedAt');
    final closedReason = flow['closedReason'];
    if (closedReason != null && closedReason is String) {
      if (!_allowedPostChargeExtensionClosedReasons.contains(closedReason)) {
        builder.warn(
          'postChargeExtension.closedReason inválido: $closedReason.',
        );
      }
    } else if (closedReason != null) {
      builder.warn('postChargeExtension.closedReason deve ser string.');
    }
    final lastErrorCode = flow['lastErrorCode'];
    if (lastErrorCode != null && lastErrorCode is String) {
      if (!_allowedPostChargeExtensionErrorCodes.contains(lastErrorCode)) {
        builder.warn(
          'postChargeExtension.lastErrorCode inválido: $lastErrorCode.',
        );
      }
    } else if (lastErrorCode != null) {
      builder.warn('postChargeExtension.lastErrorCode deve ser string.');
    }
    _validatePostChargeExtensionCycle(builder, flow, 'currentCycle');
    final history = builder.optionalList(flow, 'history');
    if (history == null) {
      return;
    }
    for (var index = 0; index < history.length; index++) {
      final entry = history[index];
      if (entry is! Map) {
        builder.warn('postChargeExtension.history[$index] deve ser mapa.');
        continue;
      }
      _validatePostChargeExtensionCycle(
        builder,
        flow,
        'history[$index]',
        mapOverride: Map<String, dynamic>.from(entry),
      );
    }
  }

  void _validatePostChargeExtensionCycle(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> parent,
    String key, {
    Map<String, dynamic>? mapOverride,
  }) {
    final cycle = mapOverride ?? builder.optionalMap(parent, key);
    if (cycle == null) {
      return;
    }
    builder.optionalInt(cycle, 'cycleIndex');
    builder.optionalInt(cycle, 'requestedMinutes');
    builder.optionalTimestamp(cycle, 'requestedAt');
    builder.optionalTimestamp(cycle, 'acceptedAt');
    builder.optionalTimestamp(cycle, 'startedAt');
    builder.optionalTimestamp(cycle, 'endsAt');
    builder.optionalTimestamp(cycle, 'endedAt');
    builder.optionalString(cycle, 'endedBy');
    builder.optionalInt(cycle, 'actualSeconds');
    builder.optionalInt(cycle, 'billedMinutes');
    _validateMoney(builder, cycle, 'ratePerMinute');
    _validateMoney(builder, cycle, 'chargedAmount');
    final chargeStatus = cycle['chargeStatus'];
    if (chargeStatus != null && chargeStatus is String) {
      if (!_allowedPostChargeExtensionChargeStatuses.contains(chargeStatus)) {
        builder.warn('$key.chargeStatus inválido: $chargeStatus.');
      }
    } else if (chargeStatus != null) {
      builder.warn('$key.chargeStatus deve ser string.');
    }
    builder.optionalString(cycle, 'chargeFailedReason');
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
