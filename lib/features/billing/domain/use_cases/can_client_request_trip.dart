import 'dart:developer';

import '../repositories/balance_repository.dart';
import '../rules/debt_limit_rule.dart';

class CanClientRequestTripUseCase {
  CanClientRequestTripUseCase(
    this._repository,
    this._debtLimitRule,
  );

  final BalanceRepository _repository;
  final DebtLimitRule _debtLimitRule;

  Future<bool> execute(String clientId) async {
    log(
      'Checking trip eligibility for clientId=$clientId.',
      name: 'CanClientRequestTripUseCase',
    );
    try {
      final profile = await _repository.fetchClientProfile(
        clientId: clientId,
      );
      final canRequest = _debtLimitRule.canRequestTrip(
        balanceCents: profile.balanceCents,
        debtLimitCents: profile.debtLimitCents,
      );
      log(
        'Trip eligibility check completed for clientId=$clientId, canRequest=$canRequest.',
        name: 'CanClientRequestTripUseCase',
      );
      return canRequest;
    } catch (error, stackTrace) {
      log(
        'Trip eligibility check failed for clientId=$clientId.',
        name: 'CanClientRequestTripUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
