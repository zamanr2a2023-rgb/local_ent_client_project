import '../../../../domain/services/day_minute_overlap_detector.dart';
import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class TariffValidator implements FirestoreCollectionValidator {
  static const _maxTimeRangeRules = 5;
  static const _minMultiplier = 0.5;
  static const _maxMultiplier = 3.0;

  final DayMinuteOverlapDetector _dayMinuteOverlapDetector =
      const DayMinuteOverlapDetector();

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
    _validateExtensionPerMinuteRead(builder, data);
    builder.requireTimestamp(data, 'createdAt');
    builder.requireTimestamp(data, 'updatedAt');
    _validateDistanceTiers(builder, data);
    _validatePenaltyFees(builder, data);
    _validateMultiplierRules(builder, data, strict: false);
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
      _validateMoney(builder, data, 'extensionPerMinute', requireFields: true);
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
    _validateMoney(builder, data, 'base');
    _validateMoney(builder, data, 'perKm');
    _validateMoney(builder, data, 'perMinute');
    _validateMoney(builder, data, 'perWaitMinute');
    _validateMoney(builder, data, 'extensionPerMinute');
    _validateDistanceTiers(builder, data);
    _validatePenaltyFees(builder, data);
    _validateMultiplierRules(builder, data, strict: true);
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
    Map<String, dynamic> data, {
    required bool strict,
  }) {
    final rules = builder.optionalList(data, 'multiplierRules');
    if (rules == null) {
      return;
    }
    final timeRanges = <DayMinuteRange>[];
    var timeRangeRuleCount = 0;
    for (var index = 0; index < rules.length; index++) {
      final entry = rules[index];
      if (entry is! Map) {
        _report(
          builder: builder,
          strict: strict,
          message: 'multiplierRules[$index] deve ser mapa.',
        );
        continue;
      }
      final rule = Map<String, dynamic>.from(entry);
      builder.optionalString(rule, 'id');
      builder.optionalString(rule, 'type');
      builder.optionalNum(rule, 'multiplier');
      builder.optionalList(rule, 'daysOfWeek');
      builder.optionalMap(rule, 'timeRange');
      builder.optionalList(rule, 'holidayDates');

      final type = rule['type'];
      if (type != 'time_range') {
        continue;
      }
      timeRangeRuleCount++;
      final timeRangeRaw = rule['timeRange'];
      if (timeRangeRaw is! Map) {
        _report(
          builder: builder,
          strict: strict,
          message:
              'multiplierRules[$index].timeRange deve existir em time_range.',
        );
        continue;
      }
      final timeRange = Map<String, dynamic>.from(timeRangeRaw);
      final startMinutes = timeRange['startMinutes'];
      final endMinutes = timeRange['endMinutes'];
      if (startMinutes is! int || endMinutes is! int) {
        _report(
          builder: builder,
          strict: strict,
          message:
              'multiplierRules[$index].timeRange.startMinutes/endMinutes '
              'devem ser inteiros.',
        );
        continue;
      }
      timeRanges.add(
        DayMinuteRange(
          startMinutes: startMinutes,
          endMinutes: endMinutes,
        ),
      );
      final multiplier = rule['multiplier'];
      if (multiplier is! num) {
        _report(
          builder: builder,
          strict: strict,
          message: 'multiplierRules[$index].multiplier deve ser numérico.',
        );
        continue;
      }
      final multiplierValue = multiplier.toDouble();
      if (!multiplierValue.isFinite || multiplierValue.isNaN) {
        _report(
          builder: builder,
          strict: strict,
          message: 'multiplierRules[$index].multiplier deve ser número finito.',
        );
        continue;
      }
      if (multiplierValue < _minMultiplier ||
          multiplierValue > _maxMultiplier) {
        _report(
          builder: builder,
          strict: strict,
          message:
              'multiplierRules[$index].multiplier deve estar entre '
              '$_minMultiplier e $_maxMultiplier.',
        );
      }
    }
    if (timeRangeRuleCount > _maxTimeRangeRules) {
      _report(
        builder: builder,
        strict: strict,
        message:
            'multiplierRules.time_range excede o máximo de '
            '$_maxTimeRangeRules.',
      );
    }
    if (timeRanges.isEmpty) {
      return;
    }
    final overlapValidation = _dayMinuteOverlapDetector.validate(timeRanges);
    if (overlapValidation.hasOutOfBounds) {
      _report(
        builder: builder,
        strict: strict,
        message: 'multiplierRules.time_range contém minutos fora de 0..1439.',
      );
    }
    if (overlapValidation.hasZeroLengthRange) {
      _report(
        builder: builder,
        strict: strict,
        message:
            'multiplierRules.time_range contém período inválido com '
            'startMinutes == endMinutes.',
      );
    }
    if (overlapValidation.hasOverlap) {
      _report(
        builder: builder,
        strict: strict,
        message: 'multiplierRules.time_range contém períodos sobrepostos.',
      );
    }
  }

  void _report({
    required FirestoreValidationBuilder builder,
    required bool strict,
    required String message,
  }) {
    if (strict) {
      builder.critical(message);
      return;
    }
    builder.warn(message);
  }

  void _validateDistanceTiers(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    final tiers = builder.optionalList(data, 'distanceTiers');
    if (tiers == null) {
      return;
    }
    if (tiers.isEmpty) {
      builder.critical('distanceTiers não pode ser vazio.');
      return;
    }
    var expectedStartMeters = 0;
    for (var index = 0; index < tiers.length; index++) {
      final entry = tiers[index];
      if (entry is! Map) {
        builder.critical('distanceTiers[$index] deve ser mapa.');
        continue;
      }
      final tier = Map<String, dynamic>.from(entry);
      final start = tier['startMetersInclusive'];
      if (start is! int || start < 0) {
        builder.critical(
          'distanceTiers[$index].startMetersInclusive deve ser inteiro >= 0.',
        );
      } else if (start != expectedStartMeters) {
        builder.critical(
          'distanceTiers[$index].startMetersInclusive deve ser contíguo.',
        );
      }
      final end = tier['endMetersExclusive'];
      final isLast = index == tiers.length - 1;
      if (isLast) {
        if (end != null) {
          builder.critical(
            'distanceTiers[$index].endMetersExclusive deve ser omitido na última faixa.',
          );
        }
      } else {
        if (end is! int) {
          builder.critical(
            'distanceTiers[$index].endMetersExclusive deve ser inteiro.',
          );
        } else if (start is int && end <= start) {
          builder.critical(
            'distanceTiers[$index].endMetersExclusive deve ser > startMetersInclusive.',
          );
        } else {
          expectedStartMeters = end;
        }
      }
      _validateMoney(builder, tier, 'perKm', requireFields: true);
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

  void _validateExtensionPerMinuteRead(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    final value = data['extensionPerMinute'];
    final legacyValue = data['extensionPerMinuteMinor'];
    if (value is Map) {
      _validateMoney(builder, data, 'extensionPerMinute', requireFields: true);
      return;
    }
    if (_isLegacyMinorAmount(value)) {
      builder.warn(
        'extensionPerMinute em formato legado (inteiro) em leitura; '
        'migrar para Money {amountMinor, currency}.',
      );
      return;
    }
    if (value == null && _isLegacyMinorAmount(legacyValue)) {
      builder.warn(
        'extensionPerMinuteMinor em formato legado (inteiro) em leitura; '
        'migrar para extensionPerMinute Money {amountMinor, currency}.',
      );
      return;
    }
    if (value == null) {
      builder.warn(
        'extensionPerMinute ausente/nulo em leitura; '
        'fallback para perMinute será aplicado.',
      );
      return;
    }
    builder.critical('extensionPerMinute deve ser mapa.');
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
}
