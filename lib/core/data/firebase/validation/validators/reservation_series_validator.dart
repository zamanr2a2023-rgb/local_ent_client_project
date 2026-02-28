import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class ReservationSeriesValidator implements FirestoreCollectionValidator {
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
    _validateIntList(builder, data, 'reminderOffsetsMinutes', required: true);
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
    _validateIntList(
      builder,
      data,
      'reminderOffsetsMinutes',
      required: false,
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
}
