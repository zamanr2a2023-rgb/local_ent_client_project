import '../../../tariffs/domain/entities/tariff_multipliers.dart';

enum TariffMultiplierType {
  holiday,
  timeBand,
  weekday,
}

class TariffMultiplierSelection {
  const TariffMultiplierSelection({
    required this.type,
    required this.multiplier,
  });

  final TariffMultiplierType type;
  final double multiplier;
}

class TariffMultiplierSelector {
  const TariffMultiplierSelector();

  /// MVP decision: select exactly one multiplier in priority order
  /// holiday > time-band > weekday, and never recalculate after trip start.
  TariffMultiplierSelection select(
    DateTime timestamp,
    TariffMultipliers multipliers,
  ) {
    if (_isHoliday(timestamp)) {
      return TariffMultiplierSelection(
        type: TariffMultiplierType.holiday,
        multiplier: multipliers.holidayMultiplier,
      );
    }
    if (_isTimeBand(timestamp)) {
      return TariffMultiplierSelection(
        type: TariffMultiplierType.timeBand,
        multiplier: multipliers.timeBandMultiplier,
      );
    }
    return TariffMultiplierSelection(
      type: TariffMultiplierType.weekday,
      multiplier: multipliers.weekdayMultiplier,
    );
  }

  bool _isHoliday(DateTime timestamp) {
    return _fixedHolidays.any(
      (holiday) => holiday.month == timestamp.month && holiday.day == timestamp.day,
    );
  }

  bool _isTimeBand(DateTime timestamp) {
    const startHour = 17;
    const endHour = 20;
    return timestamp.hour >= startHour && timestamp.hour <= endHour;
  }

  static const List<_Holiday> _fixedHolidays = [
    _Holiday(month: 1, day: 1),
    _Holiday(month: 12, day: 25),
  ];
}

class _Holiday {
  const _Holiday({required this.month, required this.day});

  final int month;
  final int day;
}
