import 'dart:developer' as developer;

import '../../../../core/domain/services/europe_lisbon_time.dart';
import '../../../../core/domain/value_objects/decimal_ratio.dart';
import '../entities/tariff_multiplier_rule.dart';

class TariffMultiplierSelection {
  const TariffMultiplierSelection({
    required this.id,
    required this.multiplier,
    required this.transportTypeId,
    required this.transportMultiplier,
    required this.timeRangeRuleId,
    required this.timeRangeMultiplier,
    required this.holidayRuleId,
    required this.holidayMultiplier,
    required this.evaluationTimestamp,
    required this.evaluationTimeZone,
  });

  final String id;
  final double multiplier;
  final String transportTypeId;
  final double transportMultiplier;
  final String? timeRangeRuleId;
  final double? timeRangeMultiplier;
  final String? holidayRuleId;
  final double? holidayMultiplier;
  final DateTime evaluationTimestamp;
  final String evaluationTimeZone;

  bool get hasDynamicComponents {
    return timeRangeRuleId != null || holidayRuleId != null;
  }

  String? get appliedRuleId => holidayRuleId ?? timeRangeRuleId;
}

class ResolveTariffMultiplier {
  const ResolveTariffMultiplier();

  TariffMultiplierSelection call({
    required List<TariffMultiplierRule> rules,
    required DateTime tripStart,
    required String transportTypeId,
    required double transportMultiplier,
  }) {
    final evaluation = projectInstantToEuropeLisbon(tripStart);
    final transportRatio = DecimalRatio.fromNum(
      transportMultiplier,
      fieldName: 'transportMultiplier',
    );
    if (rules.isEmpty) {
      developer.log(
        'Nenhuma regra de multiplicador encontrada. '
        'A usar apenas o multiplicador base do transporte '
        'para $transportTypeId em $europeLisbonTimeZone.',
        name: 'ResolveTariffMultiplier',
      );
      return TariffMultiplierSelection(
        id: _buildCombinedMultiplierId(transportTypeId: transportTypeId),
        multiplier: transportMultiplier,
        transportTypeId: transportTypeId,
        transportMultiplier: transportMultiplier,
        timeRangeRuleId: null,
        timeRangeMultiplier: null,
        holidayRuleId: null,
        holidayMultiplier: null,
        evaluationTimestamp: tripStart,
        evaluationTimeZone: europeLisbonTimeZone,
      );
    }
    final holidayRule = _matchHolidayRule(
      rules,
      evaluation,
    );
    final timeRule = _matchTimeRangeRule(
      rules,
      evaluation,
    );
    final timeRatio = timeRule == null
        ? null
        : DecimalRatio.fromNum(timeRule.multiplier, fieldName: 'timeRange');
    final holidayRatio = holidayRule == null
        ? null
        : DecimalRatio.fromNum(holidayRule.multiplier, fieldName: 'holiday');
    var combinedRatio = transportRatio;
    if (timeRatio != null) {
      combinedRatio = combinedRatio.multiply(timeRatio);
    }
    if (holidayRatio != null) {
      combinedRatio = combinedRatio.multiply(holidayRatio);
    }
    final combinedId = _buildCombinedMultiplierId(
      transportTypeId: transportTypeId,
      timeRangeRuleId: timeRule?.id,
      holidayRuleId: holidayRule?.id,
    );
    developer.log(
      'Multiplicadores resolvidos para $transportTypeId '
      '(timeRange=${timeRule?.id ?? 'none'}, '
      'holiday=${holidayRule?.id ?? 'none'}, '
      'combinedId=$combinedId, '
      'combinedMultiplier=${combinedRatio.toDouble().toStringAsFixed(6)}, '
      'evaluationDay=${evaluation.localDay.toIso8601String()}, '
      'minutes=${evaluation.minutesSinceMidnight}, '
      'timezone=$europeLisbonTimeZone/${evaluation.abbreviation}).',
      name: 'ResolveTariffMultiplier',
    );
    return TariffMultiplierSelection(
      id: combinedId,
      multiplier: combinedRatio.toDouble(),
      transportTypeId: transportTypeId,
      transportMultiplier: transportMultiplier,
      timeRangeRuleId: timeRule?.id,
      timeRangeMultiplier: timeRule?.multiplier,
      holidayRuleId: holidayRule?.id,
      holidayMultiplier: holidayRule?.multiplier,
      evaluationTimestamp: tripStart,
      evaluationTimeZone: europeLisbonTimeZone,
    );
  }

  TariffMultiplierRule? _matchTimeRangeRule(
    List<TariffMultiplierRule> rules,
    EuropeLisbonTime evaluation,
  ) {
    final candidates = rules
        .where((rule) => rule.type == TariffMultiplierType.timeRange)
        .where((rule) {
          final range = rule.timeRange;
          return range != null &&
              range.containsMinute(evaluation.minutesSinceMidnight);
        })
        .toList(growable: false);
    if (candidates.isEmpty) {
      return null;
    }
    if (candidates.length == 1) {
      return candidates.first;
    }
    candidates.sort((left, right) {
      return right.multiplier.compareTo(left.multiplier);
    });
    developer.log(
      'Foram encontradas ${candidates.length} regras time_range '
      'sobrepostas em legado. A usar o coeficiente mais alto '
      '(${candidates.first.id}).',
      name: 'ResolveTariffMultiplier',
      level: 1000,
    );
    return candidates.first;
  }

  TariffMultiplierRule? _matchHolidayRule(
    List<TariffMultiplierRule> rules,
    EuropeLisbonTime evaluation,
  ) {
    final candidates = rules
        .where((rule) => rule.type == TariffMultiplierType.holiday)
        .where((rule) {
          return rule.holidayDates.any(
            (date) => _isSameDay(date, evaluation.localDay),
          );
        })
        .toList(growable: false);
    if (candidates.isEmpty) {
      return null;
    }
    if (candidates.length > 1) {
      developer.log(
        'Foram encontradas ${candidates.length} regras holiday '
        'para a mesma data. A usar a primeira ordem persistida '
        '(${candidates.first.id}).',
        name: 'ResolveTariffMultiplier',
        level: 1000,
      );
    }
    return candidates.first;
  }

  String _buildCombinedMultiplierId({
    required String transportTypeId,
    String? timeRangeRuleId,
    String? holidayRuleId,
  }) {
    return 'transport:$transportTypeId|'
        'time:${timeRangeRuleId ?? 'none'}|'
        'holiday:${holidayRuleId ?? 'none'}';
  }

  bool _isSameDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}
