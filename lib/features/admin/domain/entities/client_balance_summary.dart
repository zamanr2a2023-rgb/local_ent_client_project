import '../../../../core/domain/value_objects/money.dart';
import 'client_profile.dart';

class ClientBalanceSummary {
  const ClientBalanceSummary({
    required this.profile,
    required this.balance,
    required this.debtLimit,
  });

  final ClientProfile profile;
  final Money balance;
  final Money debtLimit;

  int get balanceCents => balance.amountMinor;

  int get debtLimitCents => debtLimit.amountMinor;

  double get balanceAmount => balance.amount;

  double get debtLimitAmount => debtLimit.amount;

  bool get isOverDebtLimit => balance.amountMinor <= debtLimit.amountMinor;
}
