class TripPackageCoverage {
  const TripPackageCoverage({
    required this.bookingId,
    required this.packageId,
    required this.snapshotVersion,
    required this.isIncludedFare,
  });

  final String bookingId;
  final String packageId;
  final int snapshotVersion;
  final bool isIncludedFare;
}
