import 'dart:developer';

import '../entities/audit_log_action_filter.dart';
import '../entities/audit_log_entry.dart';
import '../entities/audit_log_filter.dart';
import '../repositories/audit_repository.dart';

class FilterAuditLogUseCase {
  FilterAuditLogUseCase(this._repository);

  final AuditRepository _repository;

  Stream<List<AuditLogEntry>> execute(AuditLogFilter filter) {
    log(
      'Audit log filter applied. action=${filter.actionFilter.name}, '
      'start=${filter.period.start.toIso8601String()}, '
      'end=${filter.period.end.toIso8601String()}',
      name: 'FilterAuditLogUseCase',
    );
    return _repository.watchAuditLog().map(
          (entries) => _applyFilter(entries, filter),
        );
  }

  List<AuditLogEntry> _applyFilter(
    List<AuditLogEntry> entries,
    AuditLogFilter filter,
  ) {
    return entries.where((entry) {
      if (_isBefore(entry.timestamp, filter.period.start)) {
        return false;
      }
      if (_isAfter(entry.timestamp, filter.period.end)) {
        return false;
      }
      if (!_matchesAction(entry, filter.actionFilter)) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  bool _matchesAction(AuditLogEntry entry, AuditLogActionFilter filter) {
    switch (filter) {
      case AuditLogActionFilter.all:
        return true;
      case AuditLogActionFilter.balanceAdjustments:
        return entry.action == _balanceAdjustmentAction;
      case AuditLogActionFilter.tariffChanges:
        return entry.action == _tariffUpdateAction ||
            entry.action == _tariffMultiplierUpdateAction;
    }
  }

  bool _isBefore(DateTime value, DateTime boundary) {
    return value.isBefore(boundary);
  }

  bool _isAfter(DateTime value, DateTime boundary) {
    return value.isAfter(boundary);
  }
}

const String _balanceAdjustmentAction = 'balance_adjustment';
const String _tariffUpdateAction = 'tariff_update';
const String _tariffMultiplierUpdateAction = 'tariff_multiplier_update';
