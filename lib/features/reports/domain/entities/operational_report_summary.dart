class OperationalReportSummary {
  const OperationalReportSummary({
    required this.requestedCount,
    required this.completedCount,
    required this.cancelledCount,
    required this.noShowCount,
    required this.completionRate,
    required this.cancellationRate,
    required this.totalDistanceKm,
    required this.totalDuration,
    required this.grossTotalMinor,
    required this.totalDebtMinor,
    required this.averageAcceptanceDuration,
    required this.averagePickupArrivalDuration,
  });

  final int requestedCount;
  final int completedCount;
  final int cancelledCount;
  final int noShowCount;
  final double completionRate;
  final double cancellationRate;
  final double totalDistanceKm;
  final Duration totalDuration;
  final int grossTotalMinor;
  final int totalDebtMinor;
  final Duration? averageAcceptanceDuration;
  final Duration? averagePickupArrivalDuration;
}
