import 'dart:developer' as developer;

import '../../../pricing/domain/entities/tariff.dart';
import '../../../pricing/domain/entities/tariff_distance_tier.dart';
import '../../../pricing/domain/entities/tariff_multiplier_rule.dart';
import '../../../pricing/domain/repositories/tariff_repository.dart';
import '../repositories/admin_tariff_repository.dart';

class SaveTariffWithAudit {
  SaveTariffWithAudit({
    required AdminTariffRepository adminTariffRepository,
    required TariffRepository tariffRepository,
  }) : _adminTariffRepository = adminTariffRepository,
       _tariffRepository = tariffRepository;

  final AdminTariffRepository _adminTariffRepository;
  final TariffRepository _tariffRepository;

  Future<void> call({
    required Tariff tariff,
    required String adminId,
    String? adminEmail,
    String? reason,
  }) async {
    final trimmedAdminId = adminId.trim();
    final trimmedAdminEmail = adminEmail?.trim();
    if (trimmedAdminId.isEmpty) {
      throw ArgumentError('adminId');
    }
    developer.log(
      'A guardar tarifário ${tariff.id} com auditoria.',
      name: 'SaveTariffWithAudit',
    );
    if (tariff.id != 'admin_default') {
      throw ArgumentError('tariff.id');
    }
    final existingTariff = await _tariffRepository.fetchTariff(tariff.id);
    await _adminTariffRepository.saveTariff(
      tariff: tariff,
      reason: _resolveReason(reason),
    );
    developer.log(
      'Tarifário ${tariff.id} submetido via callable. '
      'Admin=$trimmedAdminId email=${trimmedAdminEmail ?? 'n/a'} '
      'beforeKeys=${_mapTariff(existingTariff).keys.join(',')}.',
      name: 'SaveTariffWithAudit',
    );
  }

  String _resolveReason(String? reason) {
    final trimmed = reason?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Atualização de tarifário';
    }
    return trimmed;
  }

  Map<String, dynamic> _mapTariff(Tariff? tariff) {
    if (tariff == null) {
      return <String, dynamic>{};
    }
    return {
      'baseByTransportType': Map<String, dynamic>.fromEntries(
        tariff.normalizedBaseByTransportType.entries.map(
          (entry) => MapEntry(entry.key, entry.value.toJson()),
        ),
      ),
      'perKm': tariff.perKm.toJson(),
      'perWaitMinute': tariff.perWaitMinute.toJson(),
      'distanceTiers': _mapDistanceTiers(tariff.resolvedDistanceTiers),
      'lateCancellation': tariff.penaltyFees.lateCancellation.toJson(),
      'noShow': tariff.penaltyFees.noShow.toJson(),
      'multiplierRules': _mapRules(tariff.multiplierRules),
    };
  }

  List<Map<String, dynamic>> _mapDistanceTiers(List<TariffDistanceTier> tiers) {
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

  List<Map<String, dynamic>> _mapRules(List<TariffMultiplierRule> rules) {
    return rules.map((rule) {
      return {
        'id': rule.id,
        'type': _mapRuleType(rule.type),
        'multiplier': rule.multiplier,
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

  String _mapRuleType(TariffMultiplierType type) {
    switch (type) {
      case TariffMultiplierType.timeRange:
        return 'time_range';
      case TariffMultiplierType.holiday:
        return 'holiday';
    }
  }
}
