import 'dart:developer' as developer;

import '../../../pricing/domain/entities/tariff.dart';
import '../../../pricing/domain/entities/tariff_distance_tier.dart';
import '../../../pricing/domain/entities/tariff_multiplier_rule.dart';
import '../../../pricing/domain/repositories/tariff_repository.dart';
import '../entities/audit_action_type.dart';
import '../entities/audit_entry_draft.dart';
import '../repositories/admin_audit_repository.dart';

class SaveTariffWithAudit {
  SaveTariffWithAudit({
    required TariffRepository tariffRepository,
    required AdminAuditRepository auditRepository,
  }) : _tariffRepository = tariffRepository,
       _auditRepository = auditRepository;

  final TariffRepository _tariffRepository;
  final AdminAuditRepository _auditRepository;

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
    if (existingTariff == null) {
      await _tariffRepository.createTariff(tariff);
    } else {
      await _tariffRepository.upsertTariff(tariff);
    }
    final entry = AuditEntryDraft(
      actionType: AuditActionType.tariffEdit,
      adminId: trimmedAdminId,
      adminEmail: trimmedAdminEmail == null || trimmedAdminEmail.isEmpty
          ? null
          : trimmedAdminEmail,
      reason: _resolveReason(reason),
      subject: tariff.id,
      beforeValues: _mapTariff(existingTariff),
      afterValues: _mapTariff(tariff),
    );
    await _auditRepository.createAuditEntry(entry);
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
      'base': tariff.base.toJson(),
      'perKm': tariff.perKm.toJson(),
      'perMinute': tariff.perMinute.toJson(),
      'perWaitMinute': tariff.perWaitMinute.toJson(),
      'extensionPerMinute': tariff.extensionPerMinute.toJson(),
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

  String _mapRuleType(TariffMultiplierType type) {
    switch (type) {
      case TariffMultiplierType.dayOfWeek:
        return 'day_of_week';
      case TariffMultiplierType.timeRange:
        return 'time_range';
      case TariffMultiplierType.holiday:
        return 'holiday';
    }
  }
}
