import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/services/post_charge_extension_duration_policy.dart';

String formatPostChargeExtensionDurationLabel(
  AppLocalizations l10n,
  int minutes,
) {
  if (minutes == PostChargeExtensionDurationPolicy.maxMinutes) {
    return l10n.clientPostChargeExtensionOneHourLabel;
  }
  return l10n.clientPostChargeExtensionPresetMinutes(minutes);
}
