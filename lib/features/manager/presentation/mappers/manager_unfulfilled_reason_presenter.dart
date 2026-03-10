import '../../../../l10n/app_localizations.dart';

class ManagerUnfulfilledReasonPresentation {
  const ManagerUnfulfilledReasonPresentation({
    required this.label,
    required this.technicalCode,
  });

  final String label;
  final String? technicalCode;

  bool get hasTechnicalCode =>
      technicalCode != null && technicalCode!.trim().isNotEmpty;
}

class ManagerUnfulfilledReasonPresenter {
  const ManagerUnfulfilledReasonPresenter();

  static final RegExp _noLocationsWithinPattern = RegExp(
    r'^no_locations_within_(\d+)km$',
  );
  static final RegExp _noAvailableNearPickupWithinPattern = RegExp(
    r'^no_available_drivers_near_pickup_within_(\d+)km$',
  );

  ManagerUnfulfilledReasonPresentation present(
    AppLocalizations l10n,
    String? reasonCode,
  ) {
    final normalizedCode = reasonCode?.trim();
    if (normalizedCode == null || normalizedCode.isEmpty) {
      return ManagerUnfulfilledReasonPresentation(
        label: l10n.managerTripUnfulfilledReasonUnavailable,
        technicalCode: null,
      );
    }

    final noLocationsMatch = _noLocationsWithinPattern.firstMatch(
      normalizedCode,
    );
    if (noLocationsMatch != null) {
      final km = noLocationsMatch.group(1);
      return ManagerUnfulfilledReasonPresentation(
        label: l10n.managerTripUnfulfilledNoLocationsWithinKm(km!),
        technicalCode: normalizedCode,
      );
    }

    final noAvailableNearPickupMatch = _noAvailableNearPickupWithinPattern
        .firstMatch(normalizedCode);
    if (noAvailableNearPickupMatch != null) {
      final km = noAvailableNearPickupMatch.group(1);
      return ManagerUnfulfilledReasonPresentation(
        label: l10n.managerTripUnfulfilledNoAvailableNearPickupWithinKm(km!),
        technicalCode: normalizedCode,
      );
    }

    final mappedLabel = switch (normalizedCode) {
      'pickup_missing' => l10n.managerTripUnfulfilledPickupMissing,
      'destination_missing' => l10n.managerTripUnfulfilledDestinationMissing,
      'no_available_drivers_status' =>
        l10n.managerTripUnfulfilledNoAvailableDriversStatus,
      'no_vehicle_assignment_for_nearby_drivers' =>
        l10n.managerTripUnfulfilledNoVehicleAssignmentForNearbyDrivers,
      'nearby_drivers_busy' => l10n.managerTripUnfulfilledNearbyDriversBusy,
      'nearby_drivers_with_reservation_conflict' =>
        l10n.managerTripUnfulfilledNearbyDriversReservationConflict,
      'nearby_drivers_reserved_in_batch' =>
        l10n.managerTripUnfulfilledNearbyDriversReservedInBatch,
      'no_assignable_driver_vehicle_candidate' =>
        l10n.managerTripUnfulfilledNoAssignableCandidate,
      'no_eligible_driver_candidates' =>
        l10n.managerTripUnfulfilledNoEligibleCandidates,
      'driver_timeout' => l10n.managerTripUnfulfilledDriverTimeout,
      _ => l10n.managerTripUnfulfilledReasonUnknown,
    };

    return ManagerUnfulfilledReasonPresentation(
      label: mappedLabel,
      technicalCode: normalizedCode,
    );
  }
}
