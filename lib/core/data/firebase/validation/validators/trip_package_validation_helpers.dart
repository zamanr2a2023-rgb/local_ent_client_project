import '../firestore_validation_builder.dart';

const Set<String> kTripPackageBookingStatuses = <String>{
  'pending_approval',
  'approved',
  'awaiting_driver_acceptance',
  'driver_assigned',
  'activation_in_progress',
  'cancelled',
  'rejected',
  'completed',
};

const Set<String> kTripPackageApprovalDecisions = <String>{
  'pending',
  'approved',
  'rejected',
};

const Set<String> kTripPackageOpsQueueBuckets = <String>{
  'pending_approval',
  'approved_waiting_ops_window',
  'awaiting_driver_acceptance',
  'activation_issues',
  'finalized',
};

const Set<String> kTripPackageOpsIssueCodes = <String>{
  'none',
  'no_eligible_drivers_found',
  'driver_acceptance_timed_out',
  'driver_acceptance_declined_all',
  'activation_window_missed',
  'activation_creation_failed',
  'operational_pre_execution_failed',
};

const Set<String> kTripPackageRefundStatuses = <String>{
  'none',
  'full',
};

const Set<String> kTripPackageBookingOperationStatuses = <String>{
  'pending',
  'succeeded',
  'failed',
};

const Set<String> kTripPackageCancellationReasonCodes = <String>{
  'client_cancelled',
  'operational_pre_execution_failed',
  'admin_cancelled',
  'package_deleted',
};

const int kTripPackageMinMultiplierBasisPoints = 5000;
const int kTripPackageMaxMultiplierBasisPoints = 30000;

void validateTripPackageMoney(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  required bool requireFields,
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
  } else {
    builder.optionalInt(money, 'amountMinor');
    builder.optionalNonEmptyString(money, 'currency');
  }
}

void validateTripPackageLocation(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  required bool requireFields,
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
  } else {
    builder.optionalNum(location, 'latitude');
    builder.optionalNum(location, 'longitude');
    builder.optionalNonEmptyString(location, 'address');
  }
}

void validateTripPackageTransportSnapshots(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  required bool requireFields,
  bool requireNonEmptyList = false,
}) {
  final items = requireFields
      ? builder.requireList(data, key)
      : builder.optionalList(data, key);
  if (items == null) {
    return;
  }
  if (requireNonEmptyList && items.isEmpty) {
    builder.critical('$key não pode estar vazio.');
  }
  for (final item in items) {
    if (item is! Map) {
      builder.critical('$key deve conter apenas mapas.');
      continue;
    }
    final map = Map<String, dynamic>.from(item);
    if (requireFields) {
      builder.requireNonEmptyString(map, 'id');
      builder.requireNonEmptyString(map, 'name');
      if (builder.mode == FirestoreValidationMode.read) {
        builder.optionalInt(map, 'packagePriceMultiplierBasisPoints');
        if (!map.containsKey('packagePriceMultiplierBasisPoints')) {
          builder.warn(
            'packagePriceMultiplierBasisPoints em falta; leitura usa 10000.',
          );
        }
      } else {
        builder.requireInt(map, 'packagePriceMultiplierBasisPoints');
      }
    } else {
      builder.optionalNonEmptyString(map, 'id');
      builder.optionalNonEmptyString(map, 'name');
      builder.optionalInt(map, 'packagePriceMultiplierBasisPoints');
    }
    final multiplier = map['packagePriceMultiplierBasisPoints'];
    if (multiplier is int &&
        (multiplier < kTripPackageMinMultiplierBasisPoints ||
            multiplier > kTripPackageMaxMultiplierBasisPoints)) {
      builder.critical(
        'packagePriceMultiplierBasisPoints fora do intervalo válido.',
      );
    }
  }
}

void validateTripPackageTransportSnapshot(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  required bool requireFields,
}) {
  final snapshot = requireFields
      ? builder.requireMap(data, key)
      : builder.optionalMap(data, key);
  if (snapshot == null) {
    return;
  }
  if (requireFields) {
    builder.requireNonEmptyString(snapshot, 'id');
    builder.requireNonEmptyString(snapshot, 'name');
    builder.requireInt(snapshot, 'packagePriceMultiplierBasisPoints');
  } else {
    builder.optionalNonEmptyString(snapshot, 'id');
    builder.optionalNonEmptyString(snapshot, 'name');
    builder.optionalInt(snapshot, 'packagePriceMultiplierBasisPoints');
  }
  final multiplier = snapshot['packagePriceMultiplierBasisPoints'];
  if (multiplier is int &&
      (multiplier < kTripPackageMinMultiplierBasisPoints ||
          multiplier > kTripPackageMaxMultiplierBasisPoints)) {
    builder.critical('packagePriceMultiplierBasisPoints inválido.');
  }
}

void validateTripPackageCancellation(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  required bool requireFields,
}) {
  final cancellation = requireFields
      ? builder.requireMap(data, key)
      : builder.optionalMap(data, key);
  if (cancellation == null) {
    return;
  }
  if (requireFields) {
    builder.requireNonEmptyString(cancellation, 'reasonCode');
  } else {
    builder.optionalNonEmptyString(cancellation, 'reasonCode');
  }
  builder.optionalNonEmptyString(cancellation, 'reasonLabel');
  builder.optionalTimestamp(cancellation, 'cancelledAt');
  builder.optionalNonEmptyString(cancellation, 'cancelledBy');

  final reasonCode = cancellation['reasonCode'];
  if (reasonCode is String &&
      !kTripPackageCancellationReasonCodes.contains(reasonCode)) {
    builder.critical('reasonCode inválido: $reasonCode.');
  }
}

void validateTripPackageApproval(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key,
) {
  final approval = builder.optionalMap(data, key);
  if (approval == null) {
    return;
  }
  builder.optionalTimestamp(approval, 'requestedAt');
  builder.optionalTimestamp(approval, 'decidedAt');
  builder.optionalNonEmptyString(approval, 'decidedByUserId');
  builder.optionalNonEmptyString(approval, 'decidedByRole');
  builder.optionalNonEmptyString(approval, 'decision');
  builder.optionalNonEmptyString(approval, 'reason');

  final decision = approval['decision'];
  if (decision is String && !kTripPackageApprovalDecisions.contains(decision)) {
    builder.critical('approval.decision inválido: $decision.');
  }
}

void validateTripPackageTemplateSnapshot(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  required bool requireFields,
}) {
  final snapshot = requireFields
      ? builder.requireMap(data, key)
      : builder.optionalMap(data, key);
  if (snapshot == null) {
    return;
  }
  if (requireFields) {
    builder.requireNonEmptyString(snapshot, 'packageId');
    builder.requireInt(snapshot, 'snapshotVersion');
    builder.requireNonEmptyString(snapshot, 'name');
    builder.requireNonEmptyString(snapshot, 'photoUrl');
    builder.requireNonEmptyString(snapshot, 'description');
  } else {
    builder.optionalNonEmptyString(snapshot, 'packageId');
    builder.optionalInt(snapshot, 'snapshotVersion');
    builder.optionalNonEmptyString(snapshot, 'name');
    builder.optionalNonEmptyString(snapshot, 'photoUrl');
    builder.optionalNonEmptyString(snapshot, 'description');
  }
  validateTripPackageLocation(
    builder,
    snapshot,
    'destination',
    requireFields: requireFields,
  );
  validateTripPackageMoney(
    builder,
    snapshot,
    'price',
    requireFields: requireFields,
  );
  validateTripPackageTransportSnapshots(
    builder,
    snapshot,
    'allowedTransportTypes',
    requireFields: requireFields,
    requireNonEmptyList: requireFields,
  );
}
