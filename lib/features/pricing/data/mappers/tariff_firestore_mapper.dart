import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/domain/services/day_minute_overlap_detector.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../domain/entities/tariff.dart';
import '../../domain/entities/tariff_distance_tier.dart';
import '../../domain/entities/tariff_multiplier_rule.dart';
import '../../domain/entities/tariff_penalty_fees.dart';

class TariffFirestoreMapper {
  const TariffFirestoreMapper();

  Tariff fromJson(Map<String, dynamic> json, {required String id}) {
    final parsedDistanceTiers = _mapDistanceTiers(json['distanceTiers']);
    final distanceTiers = parsedDistanceTiers.isNotEmpty
        ? parsedDistanceTiers
        : [
            TariffDistanceTier(
              startMetersInclusive: 0,
              endMetersExclusive: null,
              perKm: Money.fromJson(json['perKm'], fieldName: 'perKm'),
            ),
          ];
    final perKm = json['perKm'] == null
        ? distanceTiers.first.perKm
        : Money.fromJson(json['perKm'], fieldName: 'perKm');
    final perMinute = Money.fromJson(json['perMinute'], fieldName: 'perMinute');
    return Tariff(
      id: id,
      base: Money.fromJson(json['base'], fieldName: 'base'),
      perKm: perKm,
      perMinute: perMinute,
      perWaitMinute: Money.fromJson(
        json['perWaitMinute'],
        fieldName: 'perWaitMinute',
      ),
      extensionPerMinute: _mapExtensionPerMinute(
        primaryValue: json['extensionPerMinute'],
        legacyMinorValue: json['extensionPerMinuteMinor'],
        fallback: perMinute,
      ),
      distanceTiers: distanceTiers,
      penaltyFees: _mapPenaltyFees(json['penaltyFees']),
      multiplierRules: _mapMultiplierRules(json['multiplierRules']),
      createdAt: _mapDate(json['createdAt']),
      updatedAt: _mapDate(json['updatedAt']),
    );
  }

  Money _mapExtensionPerMinute({
    required Object? primaryValue,
    required Object? legacyMinorValue,
    required Money fallback,
  }) {
    if (primaryValue is Map) {
      return Money.fromJson(
        primaryValue,
        fieldName: 'extensionPerMinute',
      );
    }
    final primaryLegacyAmountMinor = _parseLegacyMinorAmount(primaryValue);
    if (primaryLegacyAmountMinor != null) {
      developer.log(
        'extensionPerMinute em formato legado numérico. '
        'A converter usando moeda de perMinute (${fallback.currency.code}).',
        name: 'TariffFirestoreMapper',
      );
      return Money(
        amountMinor: primaryLegacyAmountMinor,
        currency: fallback.currency,
      );
    }
    final legacyFieldAmountMinor = _parseLegacyMinorAmount(legacyMinorValue);
    if (legacyFieldAmountMinor != null) {
      developer.log(
        'extensionPerMinuteMinor em formato legado. '
        'A converter para Money usando moeda de perMinute '
        '(${fallback.currency.code}).',
        name: 'TariffFirestoreMapper',
      );
      return Money(
        amountMinor: legacyFieldAmountMinor,
        currency: fallback.currency,
      );
    }
    if (primaryValue == null) {
      developer.log(
        'extensionPerMinute ausente/nulo. A aplicar fallback de perMinute.',
        name: 'TariffFirestoreMapper',
      );
      return fallback;
    }
    throw ArgumentError.value(
      primaryValue,
      'extensionPerMinute',
      'Valor monetário inválido.',
    );
  }

  int? _parseLegacyMinorAmount(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num && value.isFinite) {
      final asInt = value.toInt();
      if (value == asInt.toDouble()) {
        return asInt;
      }
    }
    return null;
  }

  Map<String, dynamic> toCreateJson(Tariff tariff) {
    final distanceTiers = tariff.resolvedDistanceTiers;
    return {
      'base': tariff.base.toJson(),
      'perKm': distanceTiers.first.perKm.toJson(),
      'perMinute': tariff.perMinute.toJson(),
      'perWaitMinute': tariff.perWaitMinute.toJson(),
      'extensionPerMinute': tariff.extensionPerMinute.toJson(),
      'distanceTiers': _distanceTiersToJson(distanceTiers),
      'penaltyFees': _penaltyFeesToJson(tariff.penaltyFees),
      'multiplierRules': _multiplierRulesToJson(tariff.multiplierRules),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toUpdateJson(Tariff tariff) {
    final distanceTiers = tariff.resolvedDistanceTiers;
    return {
      'base': tariff.base.toJson(),
      'perKm': distanceTiers.first.perKm.toJson(),
      'perMinute': tariff.perMinute.toJson(),
      'perWaitMinute': tariff.perWaitMinute.toJson(),
      'extensionPerMinute': tariff.extensionPerMinute.toJson(),
      'distanceTiers': _distanceTiersToJson(distanceTiers),
      'penaltyFees': _penaltyFeesToJson(tariff.penaltyFees),
      'multiplierRules': _multiplierRulesToJson(tariff.multiplierRules),
      if (tariff.createdAt != null)
        'createdAt': Timestamp.fromDate(tariff.createdAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  TariffPenaltyFees _mapPenaltyFees(Object? value) {
    if (value is Map) {
      return TariffPenaltyFees(
        lateCancellation: Money.fromJson(
          value['lateCancellation'],
          fieldName: 'penaltyFees.lateCancellation',
        ),
        noShow: Money.fromJson(
          value['noShow'],
          fieldName: 'penaltyFees.noShow',
        ),
      );
    }
    developer.log(
      'penaltyFees ausente ou inválido. A aplicar valores por omissão.',
      name: 'TariffFirestoreMapper',
    );
    return const TariffPenaltyFees.empty();
  }

  Map<String, dynamic> _penaltyFeesToJson(TariffPenaltyFees fees) {
    return {
      'lateCancellation': fees.lateCancellation.toJson(),
      'noShow': fees.noShow.toJson(),
    };
  }

  List<TariffDistanceTier> _mapDistanceTiers(Object? value) {
    if (value is! List) {
      return const [];
    }
    final parsed = <TariffDistanceTier>[];
    for (final entry in value) {
      if (entry is! Map) {
        continue;
      }
      final map = Map<String, dynamic>.from(entry);
      final start = map['startMetersInclusive'] as int?;
      if (start == null) {
        continue;
      }
      final end = map['endMetersExclusive'] as int?;
      if (end != null && end <= start) {
        continue;
      }
      try {
        parsed.add(
          TariffDistanceTier(
            startMetersInclusive: start,
            endMetersExclusive: end,
            perKm: Money.fromJson(
              map['perKm'],
              fieldName: 'distanceTiers.perKm',
            ),
          ),
        );
      } catch (_) {
        continue;
      }
    }
    if (parsed.isEmpty) {
      return const [];
    }
    parsed.sort(
      (a, b) => a.startMetersInclusive.compareTo(b.startMetersInclusive),
    );
    return parsed;
  }

  List<Map<String, dynamic>> _distanceTiersToJson(
    List<TariffDistanceTier> tiers,
  ) {
    return tiers
        .map((tier) {
          return {
            'startMetersInclusive': tier.startMetersInclusive,
            if (tier.endMetersExclusive != null)
              'endMetersExclusive': tier.endMetersExclusive,
            'perKm': tier.perKm.toJson(),
          };
        })
        .toList(growable: false);
  }

  List<TariffMultiplierRule> _mapMultiplierRules(Object? value) {
    if (value is List) {
      return value
          .whereType<Map<Object?, Object?>>()
          .map((rule) => _mapRule(rule))
          .whereType<TariffMultiplierRule>()
          .toList();
    }
    return const [];
  }

  TariffMultiplierRule? _mapRule(Map<Object?, Object?> value) {
    final type = _mapMultiplierType(value['type']);
    if (type == null) {
      return null;
    }
    return TariffMultiplierRule(
      id: value['id']?.toString() ?? type.name,
      type: type,
      multiplier: (value['multiplier'] as num?)?.toDouble() ?? 1,
      daysOfWeek: _mapDaysOfWeek(value['daysOfWeek']),
      timeRange: _mapTimeRange(value['timeRange']),
      holidayDates: _mapHolidayDates(value['holidayDates']),
    );
  }

  TariffMultiplierType? _mapMultiplierType(Object? value) {
    final raw = value?.toString();
    if (raw == null) {
      return null;
    }
    switch (raw) {
      case 'day_of_week':
        return TariffMultiplierType.dayOfWeek;
      case 'time_range':
        return TariffMultiplierType.timeRange;
      case 'holiday':
        return TariffMultiplierType.holiday;
    }
    return null;
  }

  List<int> _mapDaysOfWeek(Object? value) {
    if (value is List) {
      return value
          .whereType<num>()
          .map((entry) => entry.toInt())
          .where((entry) => entry >= 1 && entry <= 7)
          .toList();
    }
    return const [];
  }

  TariffTimeRange? _mapTimeRange(Object? value) {
    if (value is Map) {
      final start = value['startMinutes'];
      final end = value['endMinutes'];
      if (start is! int || end is! int) {
        return null;
      }
      if (start < 0 ||
          start >= DayMinuteOverlapDetector.minutesPerDay ||
          end < 0 ||
          end >= DayMinuteOverlapDetector.minutesPerDay) {
        return null;
      }
      if (start == end) {
        return null;
      }
      return TariffTimeRange(startMinutes: start, endMinutes: end);
    }
    return null;
  }

  List<DateTime> _mapHolidayDates(Object? value) {
    if (value is List) {
      return value
          .map((entry) => entry?.toString())
          .whereType<String>()
          .map(DateTime.tryParse)
          .whereType<DateTime>()
          .map((date) => DateTime(date.year, date.month, date.day))
          .toList();
    }
    return const [];
  }

  List<Map<String, dynamic>> _multiplierRulesToJson(
    List<TariffMultiplierRule> rules,
  ) {
    return rules.map((rule) {
      return {
        'id': rule.id,
        'type': _multiplierTypeToJson(rule.type),
        'multiplier': rule.multiplier,
        if (rule.daysOfWeek.isNotEmpty) 'daysOfWeek': rule.daysOfWeek,
        if (rule.timeRange != null)
          'timeRange': {
            'startMinutes': rule.timeRange!.startMinutes,
            'endMinutes': rule.timeRange!.endMinutes,
          },
        if (rule.holidayDates.isNotEmpty)
          'holidayDates': rule.holidayDates
              .map(
                (date) =>
                    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
              )
              .toList(),
      };
    }).toList();
  }

  String _multiplierTypeToJson(TariffMultiplierType type) {
    switch (type) {
      case TariffMultiplierType.dayOfWeek:
        return 'day_of_week';
      case TariffMultiplierType.timeRange:
        return 'time_range';
      case TariffMultiplierType.holiday:
        return 'holiday';
    }
  }

  DateTime? _mapDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }
}
