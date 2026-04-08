import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';
import 'trip_package_validation_helpers.dart';

class TripPackageBookingValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'tripPackageBookings';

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
    _validateCommonFields(builder, data, requireFields: true);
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
    _validateCommonFields(
      builder,
      data,
      requireFields: action == FirestoreWriteAction.create,
    );
    return builder.build();
  }

  void _validateCommonFields(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool requireFields,
  }) {
    if (requireFields) {
      builder.requireNonEmptyString(data, 'clientId');
      builder.requireNonEmptyString(data, 'packageId');
      builder.requireNonEmptyString(data, 'reservationId');
      builder.requireTimestamp(data, 'scheduledAt');
      builder.requireTimestamp(data, 'clientCancellationClosesAt');
      builder.requireNonEmptyString(data, 'status');
      builder.requireNonEmptyString(data, 'refundStatus');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    } else {
      builder.optionalNonEmptyString(data, 'clientId');
      builder.optionalNonEmptyString(data, 'packageId');
      builder.optionalNonEmptyString(data, 'reservationId');
      builder.optionalTimestamp(data, 'scheduledAt');
      builder.optionalTimestamp(data, 'clientCancellationClosesAt');
      builder.optionalNonEmptyString(data, 'status');
      builder.optionalNonEmptyString(data, 'refundStatus');
      builder.optionalTimestamp(data, 'createdAt');
      builder.optionalTimestamp(data, 'updatedAt');
    }

    builder.optionalNonEmptyString(data, 'tripId');
    validateTripPackageTemplateSnapshot(
      builder,
      data,
      'packageSnapshot',
      requireFields: requireFields,
    );
    validateTripPackageLocation(
      builder,
      data,
      'pickup',
      requireFields: requireFields,
    );
    validateTripPackageLocation(
      builder,
      data,
      'destinationSnapshot',
      requireFields: requireFields,
    );
    validateTripPackageTransportSnapshot(
      builder,
      data,
      'transportType',
      requireFields: requireFields,
    );
    validateTripPackageMoney(
      builder,
      data,
      'price',
      requireFields: requireFields,
    );
    if (requireFields) {
      builder.requireInt(data, 'priceAdjustmentMinor');
    } else {
      builder.optionalInt(data, 'priceAdjustmentMinor');
    }
    validateTripPackageMoney(
      builder,
      data,
      'chargedAmount',
      requireFields: requireFields,
    );
    validateTripPackageMoney(
      builder,
      data,
      'refundedAmount',
      requireFields: requireFields,
    );
    validateTripPackageCancellation(
      builder,
      data,
      'cancellation',
      requireFields: false,
    );
    validateTripPackageApproval(builder, data, 'approval');
    builder.optionalNonEmptyString(data, 'opsQueueBucket');
    builder.optionalTimestamp(data, 'opsNextActionAt');
    builder.optionalBool(data, 'opsIsActionable');
    builder.optionalNonEmptyString(data, 'opsLastIssueCode');

    final status = data['status'];
    if (status is String && !kTripPackageBookingStatuses.contains(status)) {
      _reportIssue(builder, 'status inválido: $status.', requireFields);
    }

    final refundStatus = data['refundStatus'];
    if (refundStatus is String &&
        !kTripPackageRefundStatuses.contains(refundStatus)) {
      _reportIssue(
        builder,
        'refundStatus inválido: $refundStatus.',
        requireFields,
      );
    }

    if (status == 'cancelled' && data['cancellation'] == null) {
      _reportIssue(
        builder,
        'cancellation é obrigatório quando status=cancelled.',
        requireFields,
      );
    }

    final opsQueueBucket = data['opsQueueBucket'];
    if (opsQueueBucket is String &&
        !kTripPackageOpsQueueBuckets.contains(opsQueueBucket)) {
      _reportIssue(
        builder,
        'opsQueueBucket inválido: $opsQueueBucket.',
        requireFields,
      );
    }

    final opsLastIssueCode = data['opsLastIssueCode'];
    if (opsLastIssueCode is String &&
        !kTripPackageOpsIssueCodes.contains(opsLastIssueCode)) {
      _reportIssue(
        builder,
        'opsLastIssueCode inválido: $opsLastIssueCode.',
        requireFields,
      );
    }
  }

  void _reportIssue(
    FirestoreValidationBuilder builder,
    String message,
    bool requireFields,
  ) {
    if (requireFields) {
      builder.critical(message);
      return;
    }
    builder.warn(message);
  }
}
