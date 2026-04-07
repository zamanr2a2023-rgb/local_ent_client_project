class TripPackageTransportSnapshot {
  const TripPackageTransportSnapshot({
    required this.id,
    required this.name,
    required this.packagePriceMultiplierBasisPoints,
  });

  final String id;
  final String name;
  final int packagePriceMultiplierBasisPoints;
}
