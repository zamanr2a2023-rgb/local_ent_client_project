import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class ReservationValidator implements FirestoreCollectionValidator {
  static const _minReminderOffsetMinutes = 1;
  static const _maxReminderOffsetWriteMinutes = 60;
  static const _maxReminderOffsetsPerReservation = 5;

  @override
  String get collectionKey => 'reservations';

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
    builder.requireString(data, 'clientId');
    builder.requireTimestamp(data, 'scheduledAt');
    builder.requireString(data, 'status');
    builder.requireMap(data, 'pickup');
    builder.requireMap(data, 'destination');
    builder.requireMap(data, 'transportType');
    builder.requireTimestamp(data, 'createdAt');
    builder.requireTimestamp(data, 'updatedAt');
    _validateStatus(builder, data, isWrite: true);
    builder.optionalString(data, 'scheduledDayKey');
    builder.optionalInt(data, 'scheduledMinutesLocal');
    builder.optionalString(data, 'assignedDriverId');
    builder.optionalString(data, 'tripId');
    builder.optionalBool(data, 'isRecurring');
    builder.optionalString(data, 'recurrenceSeriesId');
    builder.optionalString(data, 'recurrenceName');
    builder.optionalString(data, 'occurrenceKey');
    builder.optionalString(data, 'recurrenceTimeZone');
    builder.optionalString(data, 'localDateKey');
    builder.optionalString(data, 'localTime');
    _validateIntList(builder, data, 'recurrenceDaysOfWeek');
    builder.optionalString(data, 'recurrenceStartDateLocal');
    builder.optionalString(data, 'recurrenceEndDateLocal');
    _validateReminderOffsets(
      builder,
      data,
      shouldUseCriticalIssues: false,
      isWrite: false,
    );
    builder.optionalBool(data, 'notifyAtStart');
    builder.optionalTimestamp(data, 'nextReminderAt');
    builder.optionalString(data, 'nextReminderStage');
    builder.optionalInt(data, 'nextReminderOffsetMinutes');
    builder.optionalMap(data, 'reminderSentAtByOffsetMinutes');
    builder.optionalTimestamp(data, 'startReminderSentAt');
    _validateReminderClaim(builder, data, 'reminderClaim');
    builder.optionalTimestamp(data, 'lastReminderFailureAt');
    builder.optionalString(data, 'lastReminderFailureCode');
    builder.optionalTimestamp(data, 'activatedAt');
    builder.optionalTimestamp(data, 'failedAt');
    builder.optionalString(data, 'failureReason');
    _validateLocation(builder, data, 'pickup', requireFields: true);
    _validateLocation(builder, data, 'destination', requireFields: true);
    _validateTransportType(builder, data, 'transportType', requireFields: true);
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
      builder.requireTimestamp(data, 'scheduledAt');
      builder.requireString(data, 'status');
      builder.requireMap(data, 'pickup');
      builder.requireMap(data, 'destination');
      builder.requireMap(data, 'transportType');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
    _validateStatus(builder, data, isWrite: true);
    builder.optionalString(data, 'scheduledDayKey');
    builder.optionalInt(data, 'scheduledMinutesLocal');
    builder.optionalString(data, 'assignedDriverId');
    builder.optionalString(data, 'tripId');
    builder.optionalBool(data, 'isRecurring');
    builder.optionalString(data, 'recurrenceSeriesId');
    builder.optionalString(data, 'recurrenceName');
    builder.optionalString(data, 'occurrenceKey');
    builder.optionalString(data, 'recurrenceTimeZone');
    builder.optionalString(data, 'localDateKey');
    builder.optionalString(data, 'localTime');
    _validateIntList(builder, data, 'recurrenceDaysOfWeek');
    builder.optionalString(data, 'recurrenceStartDateLocal');
    builder.optionalString(data, 'recurrenceEndDateLocal');
    _validateReminderOffsets(
      builder,
      data,
      shouldUseCriticalIssues: true,
      isWrite: true,
    );
    builder.optionalBool(data, 'notifyAtStart');
    builder.optionalTimestamp(data, 'nextReminderAt');
    builder.optionalString(data, 'nextReminderStage');
    builder.optionalInt(data, 'nextReminderOffsetMinutes');
    builder.optionalMap(data, 'reminderSentAtByOffsetMinutes');
    builder.optionalTimestamp(data, 'startReminderSentAt');
    _validateReminderClaim(builder, data, 'reminderClaim');
    builder.optionalTimestamp(data, 'lastReminderFailureAt');
    builder.optionalString(data, 'lastReminderFailureCode');
    builder.optionalTimestamp(data, 'activatedAt');
    builder.optionalTimestamp(data, 'failedAt');
    builder.optionalString(data, 'failureReason');
    final requireFields = action == FirestoreWriteAction.create;
    _validateLocation(builder, data, 'pickup', requireFields: requireFields);
    _validateLocation(
      builder,
      data,
      'destination',
      requireFields: requireFields,
    );
    _validateTransportType(
      builder,
      data,
      'transportType',
      requireFields: requireFields,
    );
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }

  void _validateStatus(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool isWrite,
  }) {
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
    if (isWrite && status != status.toLowerCase()) {
      builder.critical('status deve estar em minúsculas.');
      return;
    }
    if (!_allowedStatuses.contains(status.toLowerCase())) {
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

  void _validateIntList(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
    String key,
  ) {
    final list = builder.optionalList(data, key);
    if (list == null) {
      return;
    }
    for (final item in list) {
      if (item is! int) {
        builder.warn('$key deve conter apenas inteiros.');
        return;
      }
    }
  }

  void _validateReminderClaim(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
    String key,
  ) {
    final claim = builder.optionalMap(data, key);
    if (claim == null) {
      return;
    }
    builder.optionalString(claim, 'claimId');
    builder.optionalTimestamp(claim, 'claimedAt');
    builder.optionalTimestamp(claim, 'leaseExpiresAt');
  }

  void _validateReminderOffsets(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool shouldUseCriticalIssues,
    required bool isWrite,
  }) {
    final list = builder.optionalList(data, 'reminderOffsetsMinutes');
    if (list == null) {
      return;
    }
    if (list.isEmpty) {
      _reportIssue(
        builder,
        'reminderOffsetsMinutes não pode estar vazio.',
        shouldUseCriticalIssues: shouldUseCriticalIssues,
      );
      return;
    }
    if (list.length > _maxReminderOffsetsPerReservation) {
      _reportIssue(
        builder,
        'reminderOffsetsMinutes excede o máximo de $_maxReminderOffsetsPerReservation.',
        shouldUseCriticalIssues: shouldUseCriticalIssues,
      );
    }

    final uniqueOffsets = <int>{};
    for (final item in list) {
      if (item is! int) {
        _reportIssue(
          builder,
          'reminderOffsetsMinutes deve conter apenas inteiros.',
          shouldUseCriticalIssues: shouldUseCriticalIssues,
        );
        return;
      }
      if (item < _minReminderOffsetMinutes) {
        _reportIssue(
          builder,
          'reminderOffsetsMinutes deve conter valores >= $_minReminderOffsetMinutes.',
          shouldUseCriticalIssues: shouldUseCriticalIssues,
        );
      }
      if (isWrite && item > _maxReminderOffsetWriteMinutes) {
        _reportIssue(
          builder,
          'reminderOffsetsMinutes deve conter valores <= $_maxReminderOffsetWriteMinutes em escrita.',
          shouldUseCriticalIssues: shouldUseCriticalIssues,
        );
      }
      if (!isWrite && item > _maxReminderOffsetWriteMinutes) {
        _reportIssue(
          builder,
          'reminderOffsetsMinutes contém valor fora da política atual (> $_maxReminderOffsetWriteMinutes).',
          shouldUseCriticalIssues: shouldUseCriticalIssues,
        );
      }
      uniqueOffsets.add(item);
    }
    if (uniqueOffsets.length != list.length) {
      _reportIssue(
        builder,
        'reminderOffsetsMinutes não pode conter valores repetidos.',
        shouldUseCriticalIssues: shouldUseCriticalIssues,
      );
    }
  }

  void _reportIssue(
    FirestoreValidationBuilder builder,
    String message, {
    required bool shouldUseCriticalIssues,
  }) {
    if (shouldUseCriticalIssues) {
      builder.critical(message);
      return;
    }
    builder.warn(message);
  }
}
