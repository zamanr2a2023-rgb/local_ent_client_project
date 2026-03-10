import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transport_type.dart';
import '../providers/transport_step_provider.dart';

class TransportTypeCopyPresenter {
  const TransportTypeCopyPresenter();

  String? errorMessage(
    AppLocalizations l10n,
    TransportStepFailure? failure,
  ) {
    switch (failure) {
      case TransportStepFailure.loadFailed:
        return l10n.transportTypeLoadFailed;
      case null:
        return null;
    }
  }

  String description(
    AppLocalizations l10n,
    TransportType type,
  ) {
    final description = type.description.trim();
    if (description.isNotEmpty) {
      return description;
    }
    switch (type.id) {
      case 'standard':
        return l10n.transportTypeStandardDescription;
      case 'xl_van':
        return l10n.transportTypeXlVanDescription;
      case 'premium':
        return l10n.transportTypePremiumDescription;
      default:
        return l10n.transportTypeFallbackDescription(type.name);
    }
  }

  String emptyDescription(
    AppLocalizations l10n,
    TransportType? fallbackType,
  ) {
    if (fallbackType == null) {
      return l10n.transportTypeEmptyDescription;
    }
    return l10n.transportTypeFallbackContinueWith(fallbackType.name);
  }
}
