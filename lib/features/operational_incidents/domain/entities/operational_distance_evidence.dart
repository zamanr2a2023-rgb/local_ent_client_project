class OperationalDistanceEvidence {
  const OperationalDistanceEvidence({
    this.expectedKm,
    this.actualKm,
    this.varianceKm,
    this.variancePct,
  });

  final double? expectedKm;
  final double? actualKm;
  final double? varianceKm;
  final double? variancePct;

  bool get hasAnyValue =>
      expectedKm != null ||
      actualKm != null ||
      varianceKm != null ||
      variancePct != null;
}
