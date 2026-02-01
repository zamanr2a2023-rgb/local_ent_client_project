import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/audit_action_type.dart';
import 'admin_audit_filter_state.dart';

final adminAuditFilterProvider =
    StateNotifierProvider<AdminAuditFilterController, AdminAuditFilterState>(
  (ref) => AdminAuditFilterController(),
);

class AdminAuditFilterController extends StateNotifier<AdminAuditFilterState> {
  AdminAuditFilterController()
      : super(
          AdminAuditFilterState(
            dateRange: DateTimeRange(
              start: DateTime.now().subtract(const Duration(days: 30)),
              end: DateTime.now(),
            ),
            actionType: null,
            adminUserId: '',
          ),
        );

  void updateActionType(AuditActionType? actionType) {
    developer.log(
      'A atualizar filtro de tipo de ação para $actionType.',
      name: 'AdminAuditFilterController',
    );
    state = state.copyWith(
      actionType: actionType,
      clearActionType: actionType == null,
    );
  }

  void updateDateRange(DateTimeRange dateRange) {
    developer.log(
      'A atualizar intervalo de datas para auditoria.',
      name: 'AdminAuditFilterController',
    );
    state = state.copyWith(dateRange: dateRange);
  }

  void updateAdminUser(String adminUserId) {
    developer.log(
      'A atualizar filtro de administrador para $adminUserId.',
      name: 'AdminAuditFilterController',
    );
    state = state.copyWith(adminUserId: adminUserId);
  }
}
