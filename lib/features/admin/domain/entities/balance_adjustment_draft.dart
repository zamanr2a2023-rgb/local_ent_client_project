import '../../../../core/domain/value_objects/money.dart';

class BalanceAdjustmentDraft {
  const BalanceAdjustmentDraft({
    required this.clientId,
    required this.adminId,
    required this.delta,
    required this.reason,
  });

  final String clientId;
  final String adminId;
  final Money delta;

  int get deltaCents => delta.amountMinor;
  final String reason;
}
