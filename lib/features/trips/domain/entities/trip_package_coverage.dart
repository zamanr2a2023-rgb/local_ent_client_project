class TripPackageCoverage {
  const TripPackageCoverage({
    required this.bookingId,
    required this.packageId,
    required this.packageLegType,
    required this.snapshotVersion,
    required this.isIncludedFare,
  });

  final String bookingId;
  final String packageId;
  final String packageLegType;
  final int snapshotVersion;
  final bool isIncludedFare;
}
