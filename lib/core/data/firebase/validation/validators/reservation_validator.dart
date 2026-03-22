import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class ReservationValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'reservations';

  static const _allowedSources = <String>{
    'internal_staff',
    'package',
  };

  static const _allowedStatuses = <String>{
    'scheduled',
    'pending',
    'confirmed',
    'cancelled',
    'failed',
    'completed',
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
    _validateCommonFields(builder, data, requireFields: true);
    _validateSourceSpecificFields(builder, data, isWrite: false);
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
    _validateSourceSpecificFields(builder, data, isWrite: true);
    return builder.build();
  }

  void _validateCommonFields(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool requireFields,
  }) {
    if (requireFields) {
      builder.requireString(data, 'source');
      builder.requireNonEmptyString(data, 'clientId');
      builder.requireNonEmptyString(data, 'assignedDriverId');
      builder.requireNonEmptyString(data, 'scheduledDayKey');
      builder.requireInt(data, 'scheduledMinutesLocal');
      builder.requireTimestamp(data, 'scheduledAt');
      builder.requireString(data, 'status');
    } else {
      builder.optionalString(data, 'source');
      builder.optionalString(data, 'clientId');
      builder.optionalString(data, 'assignedDriverId');
      builder.optionalString(data, 'scheduledDayKey');
      builder.optionalInt(data, 'scheduledMinutesLocal');
      builder.optionalTimestamp(data, 'scheduledAt');
      builder.optionalString(data, 'status');
    }

    final source = data['source'];
    final status = data['status'];

    if (source is String && !_allowedSources.contains(source)) {
      _reportIssue(
        builder,
        'source inválido: $source.',
        isWrite: requireFields,
      );
    }
    if (status is String) {
      if (requireFields && status != status.toLowerCase()) {
        builder.critical('status deve estar em minúsculas.');
      } else if (!_allowedStatuses.contains(status.toLowerCase())) {
        _reportIssue(
          builder,
          'status inválido: $status.',
          isWrite: requireFields,
        );
      }
    }

    builder.optionalString(data, 'tripId');
    builder.optionalString(data, 'createdByUserId');
    builder.optionalString(data, 'createdByRole');
    builder.optionalString(data, 'vehicleId');
    builder.optionalString(data, 'packageId');
    builder.optionalString(data, 'packageBookingId');
    builder.optionalString(data, 'packageLegType');
    builder.optionalTimestamp(data, 'activatedAt');
    builder.optionalTimestamp(data, 'failedAt');
    builder.optionalString(data, 'failureReason');

    final pickup = requireFields
        ? builder.requireMap(data, 'pickup')
        : builder.optionalMap(data, 'pickup');
    final destination = requireFields
        ? builder.requireMap(data, 'destination')
        : builder.optionalMap(data, 'destination');
    final transportType = requireFields
        ? builder.requireMap(data, 'transportType')
        : builder.optionalMap(data, 'transportType');

    if (requireFields) {
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    } else {
      builder.optionalTimestamp(data, 'createdAt');
      builder.optionalTimestamp(data, 'updatedAt');
    }

    if (pickup != null) {
      _validateLocation(
        builder,
        pickup,
        requireFields: requireFields,
      );
    }
    if (destination != null) {
      _validateLocation(
        builder,
        destination,
        requireFields: requireFields,
      );
    }
    if (transportType != null) {
      _validateTransportType(
        builder,
        transportType,
        requireFields: requireFields,
      );
    }
  }

  void _validateLocation(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> location, {
    required bool requireFields,
  }) {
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
    Map<String, dynamic> transportType, {
    required bool requireFields,
  }) {
    if (requireFields) {
      builder.requireNonEmptyString(transportType, 'id');
      builder.requireNonEmptyString(transportType, 'name');
      return;
    }
    builder.optionalString(transportType, 'id');
    builder.optionalString(transportType, 'name');
  }

  void _validateSourceSpecificFields(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool isWrite,
  }) {
    final source = data['source'];
    if (source is! String) {
      return;
    }
    switch (source) {
      case 'internal_staff':
        _requireStringField(
          builder,
          data,
          'createdByUserId',
          isWrite: isWrite,
          source: source,
        );
        _requireStringField(
          builder,
          data,
          'createdByRole',
          isWrite: isWrite,
          source: source,
        );
        return;
      case 'package':
        _requireStringField(
          builder,
          data,
          'vehicleId',
          isWrite: isWrite,
          source: source,
        );
        _requireStringField(
          builder,
          data,
          'packageId',
          isWrite: isWrite,
          source: source,
        );
        _requireStringField(
          builder,
          data,
          'packageBookingId',
          isWrite: isWrite,
          source: source,
        );
        _requireStringField(
          builder,
          data,
          'packageLegType',
          isWrite: isWrite,
          source: source,
        );
        return;
    }
  }

  void _requireStringField(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
    String key, {
    required bool isWrite,
    required String source,
  }) {
    final value = data[key];
    if (value is String && value.trim().isNotEmpty) {
      return;
    }
    _reportIssue(
      builder,
      '$key em falta para source=$source.',
      isWrite: isWrite,
    );
  }

  void _reportIssue(
    FirestoreValidationBuilder builder,
    String message, {
    required bool isWrite,
  }) {
    if (isWrite) {
      builder.critical(message);
      return;
    }
    builder.warn(message);
  }
}
