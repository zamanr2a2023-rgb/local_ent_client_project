import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class TariffValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'tariffs';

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
    builder.requireInt(data, 'baseCents');
    builder.requireInt(data, 'perKmCents');
    builder.requireInt(data, 'perMinCents');
    builder.requireInt(data, 'perWaitMinCents');
    builder.requireTimestamp(data, 'createdAt');
    builder.requireTimestamp(data, 'updatedAt');
    _validatePenaltyFees(builder, data);
    _validateMultiplierRules(builder, data);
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
      builder.requireInt(data, 'baseCents');
      builder.requireInt(data, 'perKmCents');
      builder.requireInt(data, 'perMinCents');
      builder.requireInt(data, 'perWaitMinCents');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
    builder.optionalInt(data, 'baseCents');
    builder.optionalInt(data, 'perKmCents');
    builder.optionalInt(data, 'perMinCents');
    builder.optionalInt(data, 'perWaitMinCents');
    _validatePenaltyFees(builder, data);
    _validateMultiplierRules(builder, data);
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }

  void _validatePenaltyFees(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    final penaltyFees = builder.optionalMap(data, 'penaltyFees');
    if (penaltyFees == null) {
      return;
    }
    builder.optionalInt(penaltyFees, 'lateCancellationCents');
    builder.optionalInt(penaltyFees, 'noShowCents');
  }

  void _validateMultiplierRules(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    final rules = builder.optionalList(data, 'multiplierRules');
    if (rules == null) {
      return;
    }
    for (final entry in rules) {
      if (entry is! Map) {
        builder.warn('multiplierRules contém entradas inválidas.');
        continue;
      }
      final rule = Map<String, dynamic>.from(entry);
      builder.optionalString(rule, 'id');
      builder.optionalString(rule, 'type');
      builder.optionalNum(rule, 'multiplier');
      builder.optionalList(rule, 'daysOfWeek');
      builder.optionalMap(rule, 'timeRange');
      builder.optionalList(rule, 'holidayDates');
    }
  }
}
