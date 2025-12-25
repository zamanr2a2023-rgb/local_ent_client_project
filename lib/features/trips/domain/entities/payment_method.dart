enum PaymentMethodType {
  card,
  cash,
  wallet,
}

class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.type,
    this.lastFour,
  });

  final String id;
  final PaymentMethodType type;
  final String? lastFour;
}
