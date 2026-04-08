class TransportType {
  const TransportType({
    required this.id,
    required this.name,
    required this.description,
    required this.packagePriceMultiplierBasisPoints,
  });

  final String id;
  final String name;
  final String description;
  final int packagePriceMultiplierBasisPoints;
}
