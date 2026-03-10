import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/audit_action_type.dart';
import '../../domain/entities/audit_entry.dart';

class AdminAuditValueFormatter {
  AdminAuditValueFormatter({
    required this.l10n,
    required String locale,
  }) : _locale = locale;

  final AppLocalizations l10n;
  final String _locale;

  List<AuditValueChange> buildChanges(AuditEntry entry) {
    final definitions = _definitionsFor(entry.actionType);
    final beforeKeys = entry.beforeValues.keys.toSet();
    final afterKeys = entry.afterValues.keys.toSet();
    final allKeys = {...beforeKeys, ...afterKeys};

    final orderedKeys = <String>[];
    orderedKeys.addAll(
      definitions.keys.where(allKeys.contains),
    );
    orderedKeys.addAll(
      allKeys.where((key) => !orderedKeys.contains(key)).toList()..sort(),
    );

    return orderedKeys
        .map((key) {
          final definition = definitions[key];
          final label = definition?.label ?? key;
          final beforeValue =
              definition?.formatter(entry.beforeValues[key]) ??
              _formatValue(entry.beforeValues[key]);
          final afterValue =
              definition?.formatter(entry.afterValues[key]) ??
              _formatValue(entry.afterValues[key]);
          return AuditValueChange(
            label: label,
            beforeValue: beforeValue,
            afterValue: afterValue,
          );
        })
        .where(
          (change) =>
              change.beforeValue.isNotEmpty || change.afterValue.isNotEmpty,
        )
        .toList();
  }

  Map<String, _AuditFieldDefinition> _definitionsFor(
    AuditActionType type,
  ) {
    switch (type) {
      case AuditActionType.balanceAdjustment:
        return {
          'balanceMinor': _AuditFieldDefinition(
            label: l10n.adminAuditFieldBalance,
            formatter: _formatCurrency,
          ),
          'debtLimitMinor': _AuditFieldDefinition(
            label: l10n.adminAuditFieldDebtLimit,
            formatter: _formatCurrency,
          ),
        };
      case AuditActionType.tariffEdit:
        return {
          'base': _AuditFieldDefinition(
            label: l10n.adminAuditFieldBaseFare,
            formatter: _formatMoneyPayload,
          ),
          'perKm': _AuditFieldDefinition(
            label: l10n.adminAuditFieldPerKm,
            formatter: _formatMoneyPayload,
          ),
          'perMinute': _AuditFieldDefinition(
            label: l10n.adminAuditFieldPerMinute,
            formatter: _formatMoneyPayload,
          ),
          'perWaitMinute': _AuditFieldDefinition(
            label: l10n.adminAuditFieldPerWaitMinute,
            formatter: _formatMoneyPayload,
          ),
          'distanceTiers': _AuditFieldDefinition(
            label: l10n.adminAuditFieldDistanceTiers,
            formatter: _formatDistanceTiers,
          ),
          'lateCancellation': _AuditFieldDefinition(
            label: l10n.adminAuditFieldLateCancellation,
            formatter: _formatMoneyPayload,
          ),
          'noShow': _AuditFieldDefinition(
            label: l10n.adminAuditFieldNoShow,
            formatter: _formatMoneyPayload,
          ),
          'multiplierRules': _AuditFieldDefinition(
            label: l10n.adminAuditFieldMultiplierRules,
            formatter: _formatValue,
          ),
        };
      case AuditActionType.tripSurcharge:
        return {
          'status': _AuditFieldDefinition(
            label: l10n.adminAuditFieldTripSurchargeStatus,
            formatter: _formatSurchargeStatus,
          ),
          'amountMinor': _AuditFieldDefinition(
            label: l10n.adminAuditFieldTripSurchargeAmount,
            formatter: _formatCurrency,
          ),
        };
    }
  }

  String _formatCurrency(Object? value) {
    final amountMinor = _toInt(value);
    if (amountMinor == null) {
      return '';
    }
    return euroCurrencyFormatter.formatMinor(
      amountMinor,
      locale: _locale,
      sourceCurrency: CurrencyCode.eur,
    );
  }

  String _formatMoneyPayload(Object? value) {
    if (value is! Map) {
      return _formatCurrency(value);
    }
    final map = Map<String, dynamic>.from(value);
    final amountMinor = map['amountMinor'];
    return _formatCurrency(amountMinor);
  }

  String _formatDistanceTiers(Object? value) {
    if (value is! List) {
      return '';
    }
    final labels = value
        .whereType<Map>()
        .map((entry) {
          final map = Map<String, dynamic>.from(entry);
          final start = map['startMetersInclusive'];
          if (start is! int) {
            return '';
          }
          final end = map['endMetersExclusive'];
          final price = _formatMoneyPayload(map['perKm']);
          if (price.isEmpty) {
            return '';
          }
          final startKm = (start / 1000).toStringAsFixed(3);
          final endLabel = end is int ? (end / 1000).toStringAsFixed(3) : '∞';
          return '$startKm-$endLabel km: $price';
        })
        .where((label) => label.isNotEmpty)
        .toList(growable: false);
    return labels.join(' | ');
  }

  String _formatValue(Object? value) {
    if (value == null) {
      return '';
    }
    return value.toString();
  }

  String _formatSurchargeStatus(Object? value) {
    final raw = value?.toString().toLowerCase();
    switch (raw) {
      case 'requested':
        return l10n.adminAuditTripSurchargeStatusRequested;
      case 'approved':
        return l10n.adminAuditTripSurchargeStatusApproved;
      case 'rejected':
        return l10n.adminAuditTripSurchargeStatusRejected;
      case 'none':
        return l10n.adminAuditTripSurchargeStatusNone;
    }
    return _formatValue(value);
  }

  int? _toInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num && value.isFinite) {
      return value.round();
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }
}

class AuditValueChange {
  const AuditValueChange({
    required this.label,
    required this.beforeValue,
    required this.afterValue,
  });

  final String label;
  final String beforeValue;
  final String afterValue;
}

class _AuditFieldDefinition {
  const _AuditFieldDefinition({
    required this.label,
    required this.formatter,
  });

  final String label;
  final String Function(Object? value) formatter;
}
