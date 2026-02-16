import '../entities/balance.dart';
import 'get_client_balance.dart';

enum TripEligibilityStatus {
  eligible,
  insufficientFunds,
  blockedByDebtLimit,
  balanceUnavailable,
}

class TripEligibilityResult {
  final TripEligibilityStatus status;
  final Balance? balance;

  const TripEligibilityResult({
    required this.status,
    this.balance,
  });

  bool get isEligible => status == TripEligibilityStatus.eligible;
}

class ValidateTripEligibility {
  final GetClientBalance _getClientBalance;

  const ValidateTripEligibility(this._getClientBalance);

  Future<TripEligibilityResult> call({
    required String clientId,
    required int estimatedTotalCents,
  }) async {
    final balance = await _getClientBalance(clientId);
    if (balance == null) {
      return const TripEligibilityResult(
        status: TripEligibilityStatus.balanceUnavailable,
      );
    }
    if (balance.isBlockedByDebtLimit) {
      return TripEligibilityResult(
        status: TripEligibilityStatus.blockedByDebtLimit,
        balance: balance,
      );
    }
    if (balance.balanceMinor < estimatedTotalCents) {
      return TripEligibilityResult(
        status: TripEligibilityStatus.insufficientFunds,
        balance: balance,
      );
    }
    return TripEligibilityResult(
      status: TripEligibilityStatus.eligible,
      balance: balance,
    );
  }
}
