import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class ReservationSeriesValidator implements FirestoreCollectionValidator {
  static const _minReminderOffsetMinutes = 1;
  static const _maxReminderOffsetWriteMinutes = 60;
  static const _maxReminderOffsetsPerSeries = 5;

  @override
  String get collectionKey => 'reservationSeries';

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

    _validateRequiredFields(builder, data);
    _validateOptionalFields(builder, data);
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
      _validateRequiredFields(builder, data);
    }
    _validateOptionalFields(builder, data);
    return builder.build();
  }

  void _validateRequiredFields(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    builder.requireString(data, 'clientId');
    builder.requireString(data, 'name');
    builder.requireString(data, 'timeZone');
    builder.requireString(data, 'localTime');
    _validateIntList(builder, data, 'daysOfWeek', required: true);
    builder.requireString(data, 'startDateLocal');
    builder.requireString(data, 'endDateLocal');
    _validateReminderOffsets(
      builder,
      data,
      required: true,
      shouldUseCriticalIssues: true,
      isWrite: builder.mode == FirestoreValidationMode.write,
    );
    builder.requireBool(data, 'notifyAtStart');
    builder.requireString(data, 'status');
    builder.requireTimestamp(data, 'createdAt');
    builder.requireTimestamp(data, 'updatedAt');
  }

  void _validateOptionalFields(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    builder.optionalString(data, 'clientId');
    builder.optionalString(data, 'name');
    builder.optionalString(data, 'timeZone');
    builder.optionalString(data, 'localTime');
    _validateIntList(builder, data, 'daysOfWeek', required: false);
    builder.optionalString(data, 'startDateLocal');
    builder.optionalString(data, 'endDateLocal');
    _validateReminderOffsets(
      builder,
      data,
      required: false,
      shouldUseCriticalIssues: builder.mode == FirestoreValidationMode.write,
      isWrite: builder.mode == FirestoreValidationMode.write,
    );
    builder.optionalBool(data, 'notifyAtStart');
    builder.optionalString(data, 'status');
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    builder.optionalTimestamp(data, 'cancelledAt');
  }

  void _validateIntList(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
    String key, {
    required bool required,
  }) {
    final list = required
        ? builder.requireList(data, key)
        : builder.optionalList(data, key);
    if (list == null) {
      return;
    }
    for (final item in list) {
      if (item is! int) {
        if (required) {
          builder.critical('$key deve conter apenas inteiros.');
        } else {
          builder.warn('$key deve conter apenas inteiros.');
        }
        return;
      }
    }
  }

  void _validateReminderOffsets(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool required,
    required bool shouldUseCriticalIssues,
    required bool isWrite,
  }) {
    final list = required
        ? builder.requireList(data, 'reminderOffsetsMinutes')
        : builder.optionalList(data, 'reminderOffsetsMinutes');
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
    if (list.length > _maxReminderOffsetsPerSeries) {
      _reportIssue(
        builder,
        'reminderOffsetsMinutes excede o máximo de $_maxReminderOffsetsPerSeries.',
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
