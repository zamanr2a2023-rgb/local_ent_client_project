import '../entities/balance.dart';
import 'get_client_balance.dart';

enum TripEligibilityPrecheckStatus {
  eligible,
  insufficientFunds,
  blockedByDebtLimit,
  balanceUnavailable,
}

class TripEligibilityPrecheckResult {
  final TripEligibilityPrecheckStatus status;
  final Balance? balance;

  const TripEligibilityPrecheckResult({
    required this.status,
    this.balance,
  });

  bool get isEligible => status == TripEligibilityPrecheckStatus.eligible;
}

class PrecheckTripEligibility {
  final GetClientBalance _getClientBalance;

  const PrecheckTripEligibility(this._getClientBalance);

  Future<TripEligibilityPrecheckResult> call({
    required String clientId,
    required int estimatedTotalMinor,
  }) async {
    final balance = await _getClientBalance(clientId);
    if (balance == null) {
      return const TripEligibilityPrecheckResult(
        status: TripEligibilityPrecheckStatus.balanceUnavailable,
      );
    }
    if (balance.isBlockedByDebtLimit) {
      return TripEligibilityPrecheckResult(
        status: TripEligibilityPrecheckStatus.blockedByDebtLimit,
        balance: balance,
      );
    }
    if (balance.balanceMinor < estimatedTotalMinor) {
      return TripEligibilityPrecheckResult(
        status: TripEligibilityPrecheckStatus.insufficientFunds,
        balance: balance,
      );
    }
    return TripEligibilityPrecheckResult(
      status: TripEligibilityPrecheckStatus.eligible,
      balance: balance,
    );
  }
}
