enum RideOptionType {
  basic,
  premium,
  shared,
}

class RideOption {
  const RideOption({
    required this.type,
    required this.price,
    required this.eta,
  });

  final RideOptionType type;
  final double price;
  final Duration eta;
}
