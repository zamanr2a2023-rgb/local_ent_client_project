class ReportMetrics {
  const ReportMetrics({
    required this.tripCount,
    required this.totalDuration,
    required this.totalDistanceKm,
    required this.totalCost,
    required this.totalDebt,
  });

  final int tripCount;
  final Duration totalDuration;
  final double totalDistanceKm;
  final double totalCost;
  final double totalDebt;
}
