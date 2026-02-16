import '../../../../core/domain/value_objects/money.dart';

class BalanceAdjustment {
  const BalanceAdjustment({
    required this.id,
    required this.clientId,
    required this.adminId,
    required this.delta,
    required this.reason,
    required this.createdAt,
  });

  final String id;
  final String clientId;
  final String adminId;
  final Money delta;
  final String reason;
  final DateTime? createdAt;

  int get deltaMinor => delta.amountMinor;

  double get deltaAmount => delta.amount;

  bool get isCredit => delta.amountMinor >= 0;
}
