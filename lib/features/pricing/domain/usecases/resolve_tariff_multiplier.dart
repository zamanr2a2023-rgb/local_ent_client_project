import 'dart:developer' as developer;

import '../entities/tariff_multiplier_rule.dart';

class TariffMultiplierSelection {
  final String? id;
  final double multiplier;

  const TariffMultiplierSelection({
    required this.id,
    required this.multiplier,
  });
}

class ResolveTariffMultiplier {
  const ResolveTariffMultiplier();

  TariffMultiplierSelection call({
    required List<TariffMultiplierRule> rules,
    required DateTime tripStart,
    required double transportMultiplier,
  }) {
    if (rules.isEmpty) {
      developer.log(
        'Nenhuma regra de multiplicador encontrada. '
        'A usar multiplicador base do transporte.',
        name: 'ResolveTariffMultiplier',
      );
      return TariffMultiplierSelection(
        id: null,
        multiplier: transportMultiplier,
      );
    }
    final holidayRule = _matchRule(
      rules,
      tripStart,
      TariffMultiplierType.holiday,
    );
    if (holidayRule != null) {
      developer.log(
        'Multiplicador de feriado aplicado.',
        name: 'ResolveTariffMultiplier',
      );
      return TariffMultiplierSelection(
        id: holidayRule.id,
        multiplier: holidayRule.multiplier * transportMultiplier,
      );
    }
    final timeRule = _matchRule(
      rules,
      tripStart,
      TariffMultiplierType.timeRange,
    );
    if (timeRule != null) {
      developer.log(
        'Multiplicador por faixa horária aplicado.',
        name: 'ResolveTariffMultiplier',
      );
      return TariffMultiplierSelection(
        id: timeRule.id,
        multiplier: timeRule.multiplier * transportMultiplier,
      );
    }
    final dayRule = _matchRule(
      rules,
      tripStart,
      TariffMultiplierType.dayOfWeek,
    );
    if (dayRule != null) {
      developer.log(
        'Multiplicador por dia da semana aplicado.',
        name: 'ResolveTariffMultiplier',
      );
      return TariffMultiplierSelection(
        id: dayRule.id,
        multiplier: dayRule.multiplier * transportMultiplier,
      );
    }
    developer.log(
      'Nenhuma regra de multiplicador aplicável. '
      'A usar multiplicador base do transporte.',
      name: 'ResolveTariffMultiplier',
    );
    return TariffMultiplierSelection(
      id: null,
      multiplier: transportMultiplier,
    );
  }

  TariffMultiplierRule? _matchRule(
    List<TariffMultiplierRule> rules,
    DateTime tripStart,
    TariffMultiplierType type,
  ) {
    final candidates = rules.where((rule) => rule.type == type).toList();
    if (candidates.isEmpty) {
      return null;
    }
    switch (type) {
      case TariffMultiplierType.dayOfWeek:
        for (final rule in candidates) {
          if (rule.daysOfWeek.contains(tripStart.weekday)) {
            return rule;
          }
        }
        break;
      case TariffMultiplierType.timeRange:
        final minutes = tripStart.hour * 60 + tripStart.minute;
        for (final rule in candidates) {
          final range = rule.timeRange;
          if (range != null && range.containsMinute(minutes)) {
            return rule;
          }
        }
        break;
      case TariffMultiplierType.holiday:
        final day = DateTime(
          tripStart.year,
          tripStart.month,
          tripStart.day,
        );
        for (final rule in candidates) {
          if (rule.holidayDates.any((date) => _isSameDay(date, day))) {
            return rule;
          }
        }
        break;
    }
    return null;
  }

  bool _isSameDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}
