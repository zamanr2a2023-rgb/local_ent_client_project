class ReportMetrics {
  const ReportMetrics({
    required this.tripCount,
    required this.totalDuration,
    required this.totalDistanceKm,
    required this.totalCostMinor,
    required this.totalDebtMinor,
  });

  final int tripCount;
  final Duration totalDuration;
  final double totalDistanceKm;
  final int totalCostMinor;
  final int totalDebtMinor;
}
