class OperationalIncidentTripReferencePresenter {
  const OperationalIncidentTripReferencePresenter();

  String present({
    required String? tripId,
    required String noTripLabel,
  }) {
    final normalizedTripId = tripId?.trim() ?? '';
    if (normalizedTripId.isEmpty) {
      return noTripLabel;
    }
    return normalizedTripId;
  }
}
