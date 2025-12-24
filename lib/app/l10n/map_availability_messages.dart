import 'package:flutter/widgets.dart';

import '../../features/map/domain/entities/map_availability_reason.dart';
import 'app_localizations_ext.dart';

String mapAvailabilityMessage(
  BuildContext context,
  MapAvailabilityReason? reason,
) {
  final l10n = context.l10n;
  switch (reason ?? MapAvailabilityReason.unknown) {
    case MapAvailabilityReason.mapsDisabled:
      return l10n.mapDisabledMessage;
    case MapAvailabilityReason.mapsUnavailableWeb:
      return l10n.mapUnavailableWebMessage;
    case MapAvailabilityReason.missingApiKey:
      return l10n.mapMissingApiKeyMessage;
    case MapAvailabilityReason.platformUnavailable:
      return l10n.mapPlatformUnavailableMessage;
    case MapAvailabilityReason.platformError:
      return l10n.mapPlatformErrorMessage;
    case MapAvailabilityReason.unknown:
      return l10n.mapUnavailableMessage;
  }
}
