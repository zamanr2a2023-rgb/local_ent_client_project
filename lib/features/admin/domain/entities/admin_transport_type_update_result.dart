class AdminTransportTypeUpdateResult {
  final int matchedVehicles;
  final int updatedVehicles;
  final int failedVehicles;
  final bool backfillCompleted;

  const AdminTransportTypeUpdateResult({
    required this.matchedVehicles,
    required this.updatedVehicles,
    required this.failedVehicles,
    required this.backfillCompleted,
  });
}
