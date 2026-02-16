import '../../../../core/domain/value_objects/money.dart';

class Balance {
  final String clientId;
  final Money balance;
  final Money debtLimit;
  final DateTime? updatedAt;

  Balance({
    required this.clientId,
    required this.balance,
    required this.debtLimit,
    this.updatedAt,
  }) : assert(
         balance.currency == debtLimit.currency,
         'Saldo e limite devem usar a mesma moeda.',
       );

  int get balanceMinor => balance.amountMinor;

  int get debtLimitMinor => debtLimit.amountMinor;

  double get balanceAmount => balance.amount;

  double get debtLimitAmount => debtLimit.amount;

  bool get isBlockedByDebtLimit => balance.compareTo(debtLimit) <= 0;
}
