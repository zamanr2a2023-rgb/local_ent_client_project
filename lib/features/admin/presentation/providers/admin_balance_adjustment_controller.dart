import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/domain/value_objects/decimal_ratio.dart';
import '../../../../core/services/currency_conversion_engine.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../currency/application/providers/currency_fx_domain_providers.dart';
import '../../../currency/domain/entities/currency_fx_snapshot.dart';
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
        ref.watch(getCurrentUserEmailProvider).call,
        () => ref.read(currencyFxSnapshotProvider).valueOrNull,
      );
    });

class AdminBalanceAdjustmentController
    extends StateNotifier<AdminBalanceAdjustmentState> {
  AdminBalanceAdjustmentController(
    this._applyAdjustment,
    this._getCurrentUserId,
    this._getCurrentUserEmail,
    this._getCurrencyFxSnapshot,
  ) : super(const AdminBalanceAdjustmentState.idle());

  static const CurrencyConversionEngine _conversionEngine =
      CurrencyConversionEngine();

  final ApplyBalanceAdjustment _applyAdjustment;
  final String? Function() _getCurrentUserId;
  final String? Function() _getCurrentUserEmail;
  final CurrencyFxSnapshot? Function() _getCurrencyFxSnapshot;

  Future<bool> submitAdjustment({
    required String clientId,
    String? clientDisplayName,
    String? clientEmail,
    required String amountText,
    required String reason,
    required bool isCredit,
    required CurrencyCode inputCurrency,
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

    final deltaMinor = previewEurMinor(
      amountText: amountText,
      inputCurrency: inputCurrency,
      snapshot: _getCurrencyFxSnapshot(),
    );
    if (deltaMinor == null || deltaMinor <= 0) {
      final snapshot = _getCurrencyFxSnapshot();
      final missingFx =
          (inputCurrency == CurrencyCode.cve ||
              inputCurrency == CurrencyCode.usd) &&
          (snapshot == null || !snapshot.isValid || snapshot.rates == null);
      developer.log(
        'Valor inválido para ajuste de saldo.',
        name: 'AdminBalanceAdjustmentController',
      );
      state = state.copyWith(
        status: AdminBalanceAdjustmentStatus.error,
        error: missingFx
            ? AdminBalanceAdjustmentError.missingFx
            : AdminBalanceAdjustmentError.invalidAmount,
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
      final signedDelta = isCredit ? deltaMinor : -deltaMinor;
      await _applyAdjustment(
        BalanceAdjustmentDraft(
          clientId: clientId,
          adminId: adminId,
          adminEmail: _getCurrentUserEmail(),
          clientDisplayName: clientDisplayName,
          clientEmail: clientEmail,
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

  int? previewEurMinor({
    required String amountText,
    required CurrencyCode inputCurrency,
    required CurrencyFxSnapshot? snapshot,
  }) {
    final sourceMinor = _parseAmountToMinor(
      raw: amountText,
      currency: inputCurrency,
    );
    if (sourceMinor == null || sourceMinor <= 0) {
      return null;
    }
    if (inputCurrency == CurrencyCode.eur) {
      return sourceMinor;
    }
    if (inputCurrency != CurrencyCode.cve &&
        inputCurrency != CurrencyCode.usd) {
      return null;
    }
    final rates = snapshot?.rates;
    if (snapshot == null || !snapshot.isValid || rates == null) {
      return null;
    }
    return _conversionEngine.convertMinor(
      amountMinor: sourceMinor,
      fromCurrency: inputCurrency,
      toCurrency: CurrencyCode.eur,
      rates: rates,
    );
  }

  int? _parseAmountToMinor({
    required String raw,
    required CurrencyCode currency,
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final ratio = DecimalRatio.parse(trimmed, requirePositive: true);
    if (ratio == null) {
      return null;
    }
    final numerator = ratio.numerator * BigInt.from(currency.minorUnitFactor);
    final denominator = ratio.denominator;
    final isNegative = numerator.isNegative;
    final rounded =
        (numerator.abs() + (denominator ~/ BigInt.from(2))) ~/ denominator;
    final signed = isNegative ? -rounded : rounded;
    return signed.toInt();
  }
}
