enum TripStatus {
  requested,
  assigned,
  accepted,
  declined,
  cancelledByClient,
  cancelledByDriver,
  noShow,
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
      this == TripStatus.noShow ||
      this == TripStatus.cancelledByClient ||
      this == TripStatus.cancelledByDriver;
}
