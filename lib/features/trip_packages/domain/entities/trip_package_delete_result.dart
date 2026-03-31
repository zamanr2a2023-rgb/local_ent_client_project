class TripPackageDeleteResult {
  const TripPackageDeleteResult({
    required this.cancelledDeparturesCount,
    required this.refundedBookingsCount,
  });

  const TripPackageDeleteResult.empty()
    : cancelledDeparturesCount = 0,
      refundedBookingsCount = 0;

  final int cancelledDeparturesCount;
  final int refundedBookingsCount;
}
