class TripPackageSlotDefinition {
  const TripPackageSlotDefinition({
    required this.slotId,
    required this.label,
    required this.startMinutesLocal,
    required this.endMinutesLocal,
  });

  final String slotId;
  final String label;
  final int startMinutesLocal;
  final int endMinutesLocal;
}
