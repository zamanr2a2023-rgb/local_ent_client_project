import '../../../../l10n/app_localizations.dart';
import '../providers/destination_step_provider.dart';
import '../providers/pickup_step_provider.dart';

class PlaceStepFailurePresenter {
  const PlaceStepFailurePresenter();

  String? pickupErrorMessage(
    AppLocalizations l10n,
    PickupStepFailure? failure,
  ) {
    switch (failure) {
      case PickupStepFailure.currentLocationFailed:
        return l10n.placeSelectionCurrentLocationError;
      case PickupStepFailure.suggestionsFailed:
        return l10n.placeSelectionPickupSuggestionsError;
      case PickupStepFailure.selectionFailed:
        return l10n.placeSelectionPickupSelectedPlaceError;
      case PickupStepFailure.reverseGeocodeFailed:
        return l10n.placeSelectionPickupMapUpdateError;
      case PickupStepFailure.locationPermissionDenied:
      case null:
        return null;
    }
  }

  String? pickupPermissionMessage(
    AppLocalizations l10n,
    PickupStepFailure? failure,
  ) {
    switch (failure) {
      case PickupStepFailure.locationPermissionDenied:
        return l10n.placeSelectionPickupPermissionRationale;
      case PickupStepFailure.currentLocationFailed:
      case PickupStepFailure.suggestionsFailed:
      case PickupStepFailure.selectionFailed:
      case PickupStepFailure.reverseGeocodeFailed:
      case null:
        return null;
    }
  }

  String? destinationErrorMessage(
    AppLocalizations l10n,
    DestinationStepFailure? failure,
  ) {
    switch (failure) {
      case DestinationStepFailure.suggestionsFailed:
        return l10n.placeSelectionDestinationSuggestionsError;
      case DestinationStepFailure.selectionFailed:
        return l10n.placeSelectionDestinationSelectedPlaceError;
      case DestinationStepFailure.reverseGeocodeFailed:
        return l10n.placeSelectionDestinationMapUpdateError;
      case null:
        return null;
    }
  }
}
