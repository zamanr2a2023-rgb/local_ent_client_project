import 'client_profile.dart';

class ClientBalanceSummary {
  const ClientBalanceSummary({
    required this.profile,
    required this.balanceCents,
    required this.debtLimitCents,
  });

  final ClientProfile profile;
  final int balanceCents;
  final int debtLimitCents;

  double get balanceAmount => balanceCents / 100;

  double get debtLimitAmount => debtLimitCents / 100;

  bool get isOverDebtLimit => balanceCents <= debtLimitCents;
}
