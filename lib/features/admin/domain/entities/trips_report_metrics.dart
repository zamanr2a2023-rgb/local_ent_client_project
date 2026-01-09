class TripsReportMetrics {
  const TripsReportMetrics({
    required this.tripsCount,
    required this.totalDurationSeconds,
    required this.totalDistanceMeters,
    required this.totalCostCents,
    required this.totalDebtCents,
  });

  final int tripsCount;
  final int totalDurationSeconds;
  final int totalDistanceMeters;
  final int totalCostCents;
  final int totalDebtCents;

  static const TripsReportMetrics zero = TripsReportMetrics(
    tripsCount: 0,
    totalDurationSeconds: 0,
    totalDistanceMeters: 0,
    totalCostCents: 0,
    totalDebtCents: 0,
  );

  TripsReportMetrics copyWith({
    int? tripsCount,
    int? totalDurationSeconds,
    int? totalDistanceMeters,
    int? totalCostCents,
    int? totalDebtCents,
  }) {
    return TripsReportMetrics(
      tripsCount: tripsCount ?? this.tripsCount,
      totalDurationSeconds: totalDurationSeconds ?? this.totalDurationSeconds,
      totalDistanceMeters: totalDistanceMeters ?? this.totalDistanceMeters,
      totalCostCents: totalCostCents ?? this.totalCostCents,
      totalDebtCents: totalDebtCents ?? this.totalDebtCents,
    );
  }
}
