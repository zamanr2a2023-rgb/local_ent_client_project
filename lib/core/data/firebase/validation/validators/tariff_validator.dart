import '../../../../domain/services/day_minute_overlap_detector.dart';
import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class TariffValidator implements FirestoreCollectionValidator {
  static const _maxTimeRangeRules = 5;
  static const _minMultiplier = 0.5;
  static const _maxMultiplier = 3.0;
  static const _legacyWeekdayRuleType =
      'day'
      '_of_'
      'week';
  static const _legacyWeekdaysField =
      'days'
      'Of'
      'Week';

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
    _validateBaseByTransportType(builder, data, requireFields: true);
    _validateMoney(builder, data, 'perKm', requireFields: true);
    _validateMoney(builder, data, 'perWaitMinute', requireFields: true);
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
      _validateBaseByTransportType(builder, data, requireFields: true);
      _validateMoney(builder, data, 'perKm', requireFields: true);
      _validateMoney(builder, data, 'perWaitMinute', requireFields: true);
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
    _validateBaseByTransportType(builder, data);
    _validateMoney(builder, data, 'perKm');
    _validateMoney(builder, data, 'perWaitMinute');
    _validateDistanceTiers(builder, data);
    _validatePenaltyFees(builder, data);
    _validateMultiplierRules(builder, data, strict: true);
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    if (data.containsKey('base')) {
      builder.critical('base legado não é suportado no contrato ativo.');
    }
    return builder.build();
  }

  void _validateBaseByTransportType(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    bool requireFields = false,
  }) {
    final baseByTransportType = requireFields
        ? builder.requireMap(data, 'baseByTransportType')
        : builder.optionalMap(data, 'baseByTransportType');
    if (baseByTransportType == null) {
      return;
    }
    if (baseByTransportType.isEmpty) {
      builder.critical('baseByTransportType não pode ser vazio.');
      return;
    }
    for (final key in baseByTransportType.keys) {
      final normalizedKey = key.trim();
      if (normalizedKey.isEmpty) {
        builder.critical(
          'baseByTransportType contém chave de tipo de transporte vazia.',
        );
        continue;
      }
      _validateMoney(
        builder,
        baseByTransportType,
        key,
        requireFields: true,
      );
    }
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
      builder.optionalMap(rule, 'timeRange');
      builder.optionalList(rule, 'holidayDates');

      if (rule.containsKey(_legacyWeekdaysField)) {
        _report(
          builder: builder,
          strict: strict,
          message:
              'multiplierRules[$index].campo semanal legado não é suportado no contrato ativo.',
        );
      }
      final type = rule['type'];
      if (type is! String) {
        _report(
          builder: builder,
          strict: strict,
          message: 'multiplierRules[$index].type deve ser string.',
        );
        continue;
      }
      if (type == _legacyWeekdayRuleType) {
        _report(
          builder: builder,
          strict: strict,
          message:
              'multiplierRules[$index].tipo semanal legado não é suportado no contrato ativo.',
        );
        continue;
      }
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
      switch (type) {
        case 'time_range':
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
          if (rule['holidayDates'] != null) {
            _report(
              builder: builder,
              strict: strict,
              message:
                  'multiplierRules[$index].holidayDates não é permitido em time_range.',
            );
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
          continue;
        case 'holiday':
          if (rule['timeRange'] != null) {
            _report(
              builder: builder,
              strict: strict,
              message:
                  'multiplierRules[$index].timeRange não é permitido em holiday.',
            );
          }
          final holidayDates = rule['holidayDates'];
          if (holidayDates is! List || holidayDates.isEmpty) {
            _report(
              builder: builder,
              strict: strict,
              message:
                  'multiplierRules[$index].holidayDates deve existir em holiday.',
            );
            continue;
          }
          for (
            var dateIndex = 0;
            dateIndex < holidayDates.length;
            dateIndex++
          ) {
            final rawDate = holidayDates[dateIndex];
            final parsed = rawDate is String
                ? DateTime.tryParse(rawDate)
                : null;
            if (parsed == null) {
              _report(
                builder: builder,
                strict: strict,
                message:
                    'multiplierRules[$index].holidayDates[$dateIndex] deve ser data ISO válida.',
              );
            }
          }
          continue;
        default:
          _report(
            builder: builder,
            strict: strict,
            message:
                'multiplierRules[$index].type suporta apenas time_range ou holiday.',
          );
          continue;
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
}
