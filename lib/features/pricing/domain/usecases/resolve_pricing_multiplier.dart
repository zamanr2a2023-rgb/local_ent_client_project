import 'dart:developer' as developer;

import '../entities/pricing_schedule.dart';
import '../repositories/pricing_schedule_repository.dart';
import '../repositories/special_day_repository.dart';

class PricingMultiplierResult {
  final String? pricingScheduleId;
  final String? specialDayId;
  final double scheduleCoefficient;
  final double transportMultiplier;
  final double effectiveMultiplier;

  const PricingMultiplierResult({
    required this.pricingScheduleId,
    required this.specialDayId,
    required this.scheduleCoefficient,
    required this.transportMultiplier,
    required this.effectiveMultiplier,
  });

  String? get appliedRuleId => specialDayId ?? pricingScheduleId;
}

class ResolvePricingMultiplier {
  ResolvePricingMultiplier(
    this._scheduleRepository,
    this._specialDayRepository,
  );

  final PricingScheduleRepository _scheduleRepository;
  final SpecialDayRepository _specialDayRepository;

  Future<PricingMultiplierResult> call({
    required DateTime tripStart,
    required double transportMultiplier,
  }) async {
    final schedules = await _scheduleRepository.fetchSchedulesFor(tripStart);
    final matchedSchedule = _selectSchedule(schedules, tripStart);
    final baseCoefficient = matchedSchedule?.coefficient ?? 1.0;
    final specialDay = await _specialDayRepository.fetchSpecialDay(tripStart);
    final appliedCoefficient =
        specialDay?.coefficientOverride ?? baseCoefficient;
    if (matchedSchedule == null) {
      developer.log(
        'Nenhum horário encontrado. A usar coeficiente base 1.0.',
        name: 'ResolvePricingMultiplier',
      );
    } else {
      developer.log(
        'Horário aplicado: ${matchedSchedule.label} (${matchedSchedule.id}).',
        name: 'ResolvePricingMultiplier',
      );
    }
    if (specialDay != null) {
      developer.log(
        'Dia especial aplicado: ${specialDay.label} (${specialDay.id}).',
        name: 'ResolvePricingMultiplier',
      );
    }
    final effectiveMultiplier = appliedCoefficient * transportMultiplier;
    return PricingMultiplierResult(
      pricingScheduleId: matchedSchedule?.id,
      specialDayId: specialDay?.id,
      scheduleCoefficient: baseCoefficient,
      transportMultiplier: transportMultiplier,
      effectiveMultiplier: effectiveMultiplier,
    );
  }

  PricingSchedule? _selectSchedule(
    List<PricingSchedule> schedules,
    DateTime tripStart,
  ) {
    final matches = schedules
        .where((schedule) => _matchesSchedule(schedule, tripStart))
        .toList();
    if (matches.isEmpty) {
      return null;
    }
    matches.sort((a, b) => b.coefficient.compareTo(a.coefficient));
    if (matches.length > 1) {
      developer.log(
        'Mais de um horário aplicável. A usar o coeficiente mais alto.',
        name: 'ResolvePricingMultiplier',
      );
    }
    return matches.first;
  }

  bool _matchesSchedule(PricingSchedule schedule, DateTime tripStart) {
    if (!schedule.isActive) {
      return false;
    }
    final day = DateTime(tripStart.year, tripStart.month, tripStart.day);
    final from = DateTime(
      schedule.dateFrom.year,
      schedule.dateFrom.month,
      schedule.dateFrom.day,
    );
    final to = DateTime(
      schedule.dateTo.year,
      schedule.dateTo.month,
      schedule.dateTo.day,
    );
    if (day.isBefore(from) || day.isAfter(to)) {
      return false;
    }
    final hour = tripStart.hour;
    final start = schedule.hourStart;
    final end = schedule.hourEnd;
    if (start == end) {
      return true;
    }
    if (start < end) {
      return hour >= start && hour < end;
    }
    return hour >= start || hour < end;
  }
}
