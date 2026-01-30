class TripTimestamps {
  final DateTime? createdAt;
  final DateTime? requestedAt;
  final DateTime? acceptedAt;
  final DateTime? driverAssignedAt;
  final DateTime? arrivedAt;
  final DateTime? startedAt;
  final DateTime? arrivedDestinationAt;
  final DateTime? extensionWindowAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final DateTime? updatedAt;

  const TripTimestamps({
    this.createdAt,
    this.requestedAt,
    this.acceptedAt,
    this.driverAssignedAt,
    this.arrivedAt,
    this.startedAt,
    this.arrivedDestinationAt,
    this.extensionWindowAt,
    this.completedAt,
    this.cancelledAt,
    this.updatedAt,
  });
}
