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
    _validateMoney(builder, data, 'base', requireFields: true);
    _validateMoney(builder, data, 'perKm', requireFields: true);
    _validateMoney(builder, data, 'perMinute', requireFields: true);
    _validateMoney(builder, data, 'perWaitMinute', requireFields: true);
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
      _validateMoney(builder, data, 'base', requireFields: true);
      _validateMoney(builder, data, 'perKm', requireFields: true);
      _validateMoney(builder, data, 'perMinute', requireFields: true);
      _validateMoney(builder, data, 'perWaitMinute', requireFields: true);
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
    _validateMoney(builder, data, 'base');
    _validateMoney(builder, data, 'perKm');
    _validateMoney(builder, data, 'perMinute');
    _validateMoney(builder, data, 'perWaitMinute');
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
    _validateMoney(builder, penaltyFees, 'lateCancellation');
    _validateMoney(builder, penaltyFees, 'noShow');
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
}
