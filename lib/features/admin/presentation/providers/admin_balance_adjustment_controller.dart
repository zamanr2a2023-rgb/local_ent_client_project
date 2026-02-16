import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../domain/entities/balance_adjustment_draft.dart';
import '../../application/providers/admin_balances_domain_providers.dart';
import '../../domain/usecases/apply_balance_adjustment.dart';
import 'admin_balance_adjustment_state.dart';

final adminBalanceAdjustmentControllerProvider =
    StateNotifierProvider<
      AdminBalanceAdjustmentController,
      AdminBalanceAdjustmentState
    >((ref) {
      return AdminBalanceAdjustmentController(
        ref.watch(applyBalanceAdjustmentProvider),
        ref.watch(getCurrentUserIdProvider).call,
      );
    });

class AdminBalanceAdjustmentController
    extends StateNotifier<AdminBalanceAdjustmentState> {
  AdminBalanceAdjustmentController(
    this._applyAdjustment,
    this._getCurrentUserId,
  ) : super(const AdminBalanceAdjustmentState.idle());

  final ApplyBalanceAdjustment _applyAdjustment;
  final String? Function() _getCurrentUserId;

  Future<bool> submitAdjustment({
    required String clientId,
    required String amountText,
    required String reason,
    required bool isCredit,
  }) async {
    developer.log(
      'Pedido de ajuste de saldo para $clientId.',
      name: 'AdminBalanceAdjustmentController',
    );
    final trimmedReason = reason.trim();
    if (clientId.trim().isEmpty || trimmedReason.isEmpty) {
      developer.log(
        'Campos obrigatórios em falta no ajuste.',
        name: 'AdminBalanceAdjustmentController',
      );
      state = state.copyWith(
        status: AdminBalanceAdjustmentStatus.error,
        error: AdminBalanceAdjustmentError.missingFields,
      );
      return false;
    }

    final deltaCents = _parseAmountToCents(amountText);
    if (deltaCents == null || deltaCents <= 0) {
      developer.log(
        'Valor inválido para ajuste de saldo.',
        name: 'AdminBalanceAdjustmentController',
      );
      state = state.copyWith(
        status: AdminBalanceAdjustmentStatus.error,
        error: AdminBalanceAdjustmentError.invalidAmount,
      );
      return false;
    }

    final adminId = _getCurrentUserId();
    if (adminId == null || adminId.isEmpty) {
      developer.log(
        'Admin não autenticado para ajuste de saldo.',
        name: 'AdminBalanceAdjustmentController',
      );
      state = state.copyWith(
        status: AdminBalanceAdjustmentStatus.error,
        error: AdminBalanceAdjustmentError.missingAdmin,
      );
      return false;
    }

    state = state.copyWith(
      status: AdminBalanceAdjustmentStatus.loading,
      error: null,
    );

    try {
      final signedDelta = isCredit ? deltaCents : -deltaCents;
      await _applyAdjustment(
        BalanceAdjustmentDraft(
          clientId: clientId,
          adminId: adminId,
          delta: Money(amountMinor: signedDelta, currency: CurrencyCode.eur),
          reason: trimmedReason,
        ),
      );
      developer.log(
        'Ajuste de saldo registado com sucesso.',
        name: 'AdminBalanceAdjustmentController',
      );
      state = state.copyWith(
        status: AdminBalanceAdjustmentStatus.success,
        error: null,
      );
      return true;
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao aplicar ajuste de saldo.',
        name: 'AdminBalanceAdjustmentController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AdminBalanceAdjustmentStatus.error,
        error: AdminBalanceAdjustmentError.requestFailed,
      );
      return false;
    }
  }

  void reset() {
    if (state.status == AdminBalanceAdjustmentStatus.idle) {
      return;
    }
    developer.log(
      'A limpar estado de ajustes de saldo.',
      name: 'AdminBalanceAdjustmentController',
    );
    state = const AdminBalanceAdjustmentState.idle();
  }

  int? _parseAmountToCents(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final normalized = trimmed.replaceAll(' ', '').replaceAll(',', '.');
    final value = double.tryParse(normalized);
    if (value == null) {
      return null;
    }
    return (value * 100).round();
  }
}
