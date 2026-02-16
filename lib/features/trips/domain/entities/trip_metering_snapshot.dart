class TripMeteringSnapshot {
  final int totalMinutes;
  final int totalWaitMinutes;
  final double totalDistanceKm;
  final int estimatedCostMinor;
  final String? activeMultiplierId;
  final DateTime? lastUpdatedAt;

  const TripMeteringSnapshot({
    required this.totalMinutes,
    required this.totalWaitMinutes,
    required this.totalDistanceKm,
    required this.estimatedCostMinor,
    this.activeMultiplierId,
    this.lastUpdatedAt,
  });
}
