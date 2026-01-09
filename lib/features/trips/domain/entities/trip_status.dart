enum TripStatus {
  requested,
  assigned,
  accepted,
  declined,
  cancelledByClient,
  cancelledByDriver,
  enRoute,
  arrived,
  inTrip,
  atDestination,
  extensionWindow,
  finalized,
  charged,
}

extension TripStatusX on TripStatus {
  bool get isLocked =>
      this == TripStatus.charged ||
      this == TripStatus.declined ||
      this == TripStatus.cancelledByClient ||
      this == TripStatus.cancelledByDriver;
}
