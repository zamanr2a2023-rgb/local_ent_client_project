import '../../../../core/domain/value_objects/money.dart';

class ClientStatementReconciliation {
  const ClientStatementReconciliation({
    required this.openingBalance,
    required this.creditsTotal,
    required this.debitsTotal,
    required this.closingBalance,
    required this.debtAtPeriodEnd,
  });

  final Money openingBalance;
  final Money creditsTotal;
  final Money debitsTotal;
  final Money closingBalance;
  final Money debtAtPeriodEnd;
}
