class DriverStatementSummary {
  const DriverStatementSummary({
    required this.assignedCount,
    required this.acceptedCount,
    required this.completedCount,
    required this.cancelledAfterAcceptanceCount,
    required this.acceptanceRate,
    required this.totalDistanceKm,
    required this.totalDuration,
    required this.grossTotalMinor,
    required this.totalDebtMinor,
    required this.averageAcceptDuration,
    required this.averageArrivalDuration,
  });

  final int assignedCount;
  final int acceptedCount;
  final int completedCount;
  final int cancelledAfterAcceptanceCount;
  final double acceptanceRate;
  final double totalDistanceKm;
  final Duration totalDuration;
  final int grossTotalMinor;
  final int totalDebtMinor;
  final Duration? averageAcceptDuration;
  final Duration? averageArrivalDuration;
}
