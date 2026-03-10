import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/sort_order.dart';
import '../../../../core/services/preferences/list_filters_preferences_service.dart';
import '../../../../core/services/providers/list_filters_preferences_service_provider.dart';
import '../../domain/entities/audit_action_type.dart';
import 'admin_audit_filter_state.dart';

final adminAuditFilterProvider =
    StateNotifierProvider<AdminAuditFilterController, AdminAuditFilterState>(
      (ref) => AdminAuditFilterController(
        ref.watch(listFiltersPreferencesServiceProvider),
      )..initialize(),
    );

class AdminAuditFilterController extends StateNotifier<AdminAuditFilterState> {
  AdminAuditFilterController(this._preferencesService)
    : super(
        AdminAuditFilterState(
          dateRange: DateTimeRange(
            start: DateTime.now().subtract(const Duration(days: 30)),
            end: DateTime.now(),
          ),
          actionType: null,
          adminIdentityQuery: '',
          sortOrder: SortOrder.descending,
        ),
      );

  final ListFiltersPreferencesService _preferencesService;

  static const String _prefsScope = 'adminAudit';

  Future<void> initialize() async {
    final persisted = await _preferencesService.read(_prefsScope);
    if (persisted == null) {
      return;
    }

    final actionTypeName = persisted['actionType'] as String?;
    final adminIdentityQuery =
        persisted['adminIdentityQuery'] as String? ??
        persisted['adminUserId'] as String? ??
        '';
    final sortOrderName = persisted['sortOrder'] as String?;
    final startMs = persisted['dateStartMs'] as int?;
    final endMs = persisted['dateEndMs'] as int?;

    final actionType = AuditActionType.values
        .cast<AuditActionType?>()
        .firstWhere(
          (value) => value?.name == actionTypeName,
          orElse: () => null,
        );
    final sortOrder = SortOrder.values.cast<SortOrder?>().firstWhere(
      (value) => value?.name == sortOrderName,
      orElse: () => SortOrder.descending,
    );
    final dateRange = (startMs != null && endMs != null)
        ? DateTimeRange(
            start: DateTime.fromMillisecondsSinceEpoch(startMs),
            end: DateTime.fromMillisecondsSinceEpoch(endMs),
          )
        : state.dateRange;

    state = state.copyWith(
      dateRange: dateRange,
      actionType: actionType,
      adminIdentityQuery: adminIdentityQuery,
      sortOrder: sortOrder,
      clearActionType: actionType == null,
    );
  }

  void updateActionType(AuditActionType? actionType) {
    developer.log(
      'A atualizar filtro de tipo de ação para $actionType.',
      name: 'AdminAuditFilterController',
    );
    state = state.copyWith(
      actionType: actionType,
      clearActionType: actionType == null,
    );
    unawaited(_persist());
  }

  void updateDateRange(DateTimeRange dateRange) {
    developer.log(
      'A atualizar intervalo de datas para auditoria.',
      name: 'AdminAuditFilterController',
    );
    state = state.copyWith(dateRange: dateRange);
    unawaited(_persist());
  }

  void updateAdminIdentityQuery(String adminIdentityQuery) {
    developer.log(
      'A atualizar filtro de identidade do administrador para '
      '$adminIdentityQuery.',
      name: 'AdminAuditFilterController',
    );
    state = state.copyWith(adminIdentityQuery: adminIdentityQuery);
    unawaited(_persist());
  }

  void updateSortOrder(SortOrder sortOrder) {
    developer.log(
      'A atualizar ordenação de auditoria para $sortOrder.',
      name: 'AdminAuditFilterController',
    );
    state = state.copyWith(sortOrder: sortOrder);
    unawaited(_persist());
  }

  void clearFilters() {
    state = AdminAuditFilterState(
      dateRange: DateTimeRange(
        start: DateTime.now().subtract(const Duration(days: 30)),
        end: DateTime.now(),
      ),
      actionType: null,
      adminIdentityQuery: '',
      sortOrder: SortOrder.descending,
    );
    unawaited(_preferencesService.clear(_prefsScope));
  }

  Future<void> _persist() {
    return _preferencesService.write(_prefsScope, <String, dynamic>{
      'dateStartMs': state.dateRange.start.millisecondsSinceEpoch,
      'dateEndMs': state.dateRange.end.millisecondsSinceEpoch,
      'actionType': state.actionType?.name,
      'adminIdentityQuery': state.adminIdentityQuery,
      'sortOrder': state.sortOrder.name,
    });
  }
}
