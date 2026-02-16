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

  int get deltaMinor => delta.amountMinor;
  final String reason;
}
