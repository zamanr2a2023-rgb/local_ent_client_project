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
      builder.requireNonEmptyString(data, 'departureId');
      builder.requireInt(data, 'seatCount');
      builder.requireNonEmptyString(data, 'status');
      builder.requireNonEmptyString(data, 'refundStatus');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    } else {
      builder.optionalNonEmptyString(data, 'clientId');
      builder.optionalNonEmptyString(data, 'packageId');
      builder.optionalNonEmptyString(data, 'departureId');
      builder.optionalInt(data, 'seatCount');
      builder.optionalNonEmptyString(data, 'status');
      builder.optionalNonEmptyString(data, 'refundStatus');
      builder.optionalTimestamp(data, 'createdAt');
      builder.optionalTimestamp(data, 'updatedAt');
    }

    validateTripPackageMoney(
      builder,
      data,
      'pricePerSeat',
      requireFields: requireFields,
    );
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
    validateTripPackageTemplateSnapshot(
      builder,
      data,
      'packageSnapshot',
      requireFields: requireFields,
    );
    validateTripPackageDepartureSnapshot(
      builder,
      data,
      'departureSnapshot',
      requireFields: requireFields,
    );
    validateTripPackageCancellation(
      builder,
      data,
      'cancellation',
      requireFields: false,
    );

    final status = data['status'];
    if (status is String && !kTripPackageBookingStatuses.contains(status)) {
      _reportIssue(
        builder,
        'status inválido: $status.',
        isCritical: requireFields,
      );
    }

    final refundStatus = data['refundStatus'];
    if (refundStatus is String &&
        !kTripPackageRefundStatuses.contains(refundStatus)) {
      _reportIssue(
        builder,
        'refundStatus inválido: $refundStatus.',
        isCritical: requireFields,
      );
    }

    if (status == 'cancelled' && data['cancellation'] == null) {
      _reportIssue(
        builder,
        'cancellation é obrigatório quando status=cancelled.',
        isCritical: requireFields,
      );
    }
  }

  void _reportIssue(
    FirestoreValidationBuilder builder,
    String message, {
    required bool isCritical,
  }) {
    if (isCritical) {
      builder.critical(message);
      return;
    }
    builder.warn(message);
  }
}
