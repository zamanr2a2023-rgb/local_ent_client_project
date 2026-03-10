class ReportTripRecord {
  const ReportTripRecord({
    required this.id,
    required this.clientName,
    required this.driverName,
    required this.vehicleName,
    required this.startedAt,
    required this.duration,
    required this.distanceKm,
    required this.totalCostMinor,
    required this.totalDebtMinor,
  });

  final String id;
  final String clientName;
  final String driverName;
  final String vehicleName;
  final DateTime startedAt;
  final Duration duration;
  final double distanceKm;
  final int totalCostMinor;
  final int totalDebtMinor;
}
